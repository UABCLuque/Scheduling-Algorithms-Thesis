% Caracterizacion extendida de los despachadores: analisis de sensibilidad
%
% Amplia la evaluacion del paper CITCA (Caracterizacion.m, escenario A) con
% las mismas metricas (throughput, eficiencia espectral y equidad de Jain)
% en el mismo escenario: 5G NR en el enlace descendente, banda n78
% (3.5 GHz), 30 kHz entre subportadoras, canal de 10 MHz (480 RB por trama
% de 10 ms), modelo UMa NLOS de TR 38.901 y buffer lleno.
%
% Se hace un barrido de un parametro a la vez alrededor del escenario base
% (N = 40 UE, r = 1000 m, fi = 0.1):
%   1. Numero de UE activos (N)
%   2. Radio de la celda (r)
%   3. Factor de interferencia (fi). Ojo: en el modelo FN = N*fi, asi que
%      al variar N tambien cambia la interferencia que ve cada UE
% Dos modos de corrida, que se eligen con rdg (ver Parametros):
%   rdg = 2  Sin Monte Carlo. UE equiespaciados de 0 a r, como en el paper.
%            Solo hay una celda posible, asi que se hace una sola corrida
%            por condicion (semilla seedBase+1) y no hay IC. Rapido. La
%            condicion base reproduce la corrida de 1 s del paper.
%   rdg = 1  Monte Carlo. Distancias aleatorias uniformes en [0, r]. Se
%            corren R_MC simulaciones independientes por condicion
%            (semillas seedBase+1 ... seedBase+R_MC), cada una con una
%            distribucion distinta de los UE, y se reporta la media con su
%            intervalo de confianza (t de Student, nivel ICnivel).
%
% Numeros aleatorios comunes (Monte Carlo): en una misma repeticion los
% cuatro despachadores usan la misma semilla, asi que ven las mismas
% posiciones de UE. Esto permite comparar PF contra RR con diferencias
% pareadas (PF - RR en cada repeticion) y su intervalo de confianza.
%
% Salidas en results/caracterizacion_extendida/: figuras (PDF vectorial + PNG), un CSV
% por barrido con cada metrica (media e IC en Monte Carlo), un CSV con la
% comparacion PF - RR y un .mat con todas las corridas. El sufijo del
% nombre indica el modo: _equi_1s (sin Monte Carlo) o _MC_R30_1s.
%
% Tiempo de corrida: PF domina (evalua el CQI de cada UE en cada RB). Sin
% Monte Carlo son unos minutos; con R_MC = 30 y Tsim = 1 s se estima del
% orden de 1 h. Para una prueba rapida bajar R_MC y Tsim.
clc;
close all;
clear;
tTotal = tic;   % Con handle: RR_function usa tic/toc sin handle

% -------------------------------------------------------------------------
% Parametros
% -------------------------------------------------------------------------
% Escenario base (igual que Caracterizacion.m)
base.N = 40;        % UE activos (Capozzi 2013, Fig. 11)
base.r = 1000;      % Radio de la celda en m
base.fi = 0.1;      % Factor de interferencia (FN = N*fi, en dB)
freq = 3.5e9;       % Banda n78 de 5G NR (FR1)
Pout = 43;          % Potencia de transmision de la gNB en dBm (Capozzi 2013)
BW = 10e6;          % 10 MHz (24 RB por slot con 30 kHz)
TTI = 10e-3;        % Duracion de una trama de NR (10 ms)
plm = '38901_UMa_NLOS';
buffer = 0;         % Buffer lleno (escenario A del paper)
Pkg = 50e3;         % No se usa con buffer lleno, pero la funcion lo pide
% Modo de corrida (cambiar solo esta variable):
%   rdg = 2 -> sin Monte Carlo: UE equiespaciados, una corrida por condicion
%   rdg = 1 -> Monte Carlo: distancias aleatorias uniformes, R_MC corridas
rdg = 2;

% Monte Carlo (solo se usa con rdg = 1)
R_MC = 30;          % Simulaciones independientes por condicion
ICnivel = 0.95;     % Nivel de confianza
seedBase = 0;       % Corrida k usa rng(seedBase + k). Con 0, la corrida
                    % unica de rdg = 2 usa rng(1), igual que el paper

% true: no simula; carga las corridas ya guardadas en sensibilidad<sufijo>.mat
% (mismos parametros) y solo recalcula estadisticas, CSV y figuras
reusarMat = false;

if ~ismember(rdg, [1 2])
    error('rdg debe ser 2 (sin Monte Carlo) o 1 (Monte Carlo)');
end
montecarlo = (rdg == 1);
if montecarlo
    R = R_MC;
else
    R = 1;          % Posiciones fijas: repetir solo cambiaria la interferencia
end
% Tiempo simulado por repeticion. En el paper, 1 s y 60 s dieron metricas
% con diferencias menores a 1.5 % (results/citca/metricas_1s.csv y _60s.csv)
Tsim = 1;
frames = round(Tsim/TTI);

% Barridos (un parametro a la vez, los demas en el valor base).
% Limites: con UMa NLOS y sin interferencia la SNR en el borde es de
% +5.3 dB a 1000 m, -1.5 dB a 1500 m y -6.4 dB a 2000 m. Por debajo de
% -6.7 dB (CQI 0) el UE no recibe bits, y BET le seguiria asignando RB
% porque su metrica 1/R_i es infinita. Por eso r llega a 1500 m y fi a 0.3
% (con N = 40, FN = 12 dB). El porcentaje de RB asignados sin bits se
% guarda como diagnostico.
sweeps = struct( ...
    'campo',    {'N', 'r', 'fi'}, ...
    'simbolo',  {'N', 'r', 'f_i'}, ...
    'titulo',   {'el número de UE activos', 'el radio de la celda', ...
                 'el factor de interferencia'}, ...
    'etiqueta', {'Número de UE activos', 'Radio de la celda (m)', ...
                 'Factor de interferencia f_i'}, ...
    'valores',  {[10 20 40 60 80 100], [250 500 750 1000 1250 1500], ...
                 [0 0.05 0.1 0.15 0.2 0.3]});
nSw = numel(sweeps);

algNames = {'RR', 'BCQI', 'BET', 'PF'};
algoCalls = {@RR_function, @BCQI_function, @BET_FAST_function, @PF_FAST_function};
nAlg = numel(algoCalls);
markers = {'o', 's', '^', 'd'};
colores = lines(nAlg);

% Par de despachadores que se compara con diferencias pareadas
iA = find(strcmp(algNames, 'PF'));
iB = find(strcmp(algNames, 'RR'));

outDir = fullfile('..', 'results', 'caracterizacion_extendida');
if ~exist(outDir, 'dir')
    mkdir(outDir);
end
if montecarlo
    sufijo = sprintf('_MC_R%d_%gs', R, Tsim);
else
    sufijo = sprintf('_equi_%gs', Tsim);
end

param = struct('base', base, 'freq', freq, 'Pout', Pout, 'BW', BW, ...
    'TTI', TTI, 'plm', plm, 'buffer', buffer, 'Pkg', Pkg, 'rdg', rdg, ...
    'montecarlo', montecarlo, 'R', R, 'seedBase', seedBase, ...
    'ICnivel', ICnivel, 'Tsim', Tsim, 'frames', frames);
fprintf('Modo: %s\n', textoIC(ICnivel, R));

% -------------------------------------------------------------------------
% Simulaciones
% -------------------------------------------------------------------------
% res(s).X(v, k, a): metrica X en el valor v del barrido s, repeticion k,
% despachador a
%   T      throughput de la celda (bps)
%   J      equidad de Jain sobre el throughput por UE
%   Ef     eficiencia espectral (bps/Hz)
%   RB0    % de RB asignados que no llevaron bits (CQI 0), diagnostico
%   UE0    % de UE que no recibieron ningun bit, diagnostico
%   tEjec  tiempo de ejecucion (s)
nCorridas = R*nAlg*sum(arrayfun(@(s) numel(s.valores), sweeps));
fprintf('Barridos: %d condiciones x %d repeticiones x %d despachadores = %d corridas de %g s\n', ...
    nCorridas/(R*nAlg), R, nAlg, nCorridas, Tsim);
cont = 0;
res = struct([]);
archMat = fullfile(outDir, ['sensibilidad' sufijo '.mat']);
if reusarMat
    S = load(archMat, 'param', 'sweeps', 'res');
    if ~isequal(S.param, param) || ~isequal(S.sweeps, sweeps) || numel(S.res) ~= nSw
        error('%s no corresponde a los parametros actuales', archMat);
    end
    res = rmfield(S.res, setdiff(fieldnames(S.res), ...
        {'T', 'J', 'Ef', 'RB0', 'UE0', 'tEjec'}));
    fprintf('Corridas cargadas de %s (no se simula)\n', archMat);
    barridosSim = [];
else
    barridosSim = 1:nSw;
end
for s = barridosSim
    vals = sweeps(s).valores;
    nV = numel(vals);
    [T, J, Ef, RB0, UE0, tEjec] = deal(NaN(nV, R, nAlg));
    for v = 1:nV
        p = base;
        p.(sweeps(s).campo) = vals(v);
        for k = 1:R
            for a = 1:nAlg
                tA = tic;
                rng(seedBase + k);
                [T(v,k,a), J(v,k,a), Ef(v,k,a), ~, ~, info] = algoCalls{a}( ...
                    p.N, p.r, freq, Pout, BW, TTI, buffer, Pkg, p.fi, frames, rdg, plm);
                asig = info.alloc > 0;
                RB0(v,k,a) = 100*mean(info.bits(asig) == 0);
                UE0(v,k,a) = 100*mean(info.tp_UE == 0);
                tEjec(v,k,a) = toc(tA);
                cont = cont + 1;
            end
        end
        tTransc = toc(tTotal);
        fprintf('%s = %g listo (%d/%d corridas, %.1f min, faltan ~%.1f min)\n', ...
            sweeps(s).campo, vals(v), cont, nCorridas, tTransc/60, ...
            tTransc/60*(nCorridas - cont)/cont);
    end
    res(s).T = T; res(s).J = J; res(s).Ef = Ef;
    res(s).RB0 = RB0; res(s).UE0 = UE0; res(s).tEjec = tEjec;
    % Respaldo por si se interrumpe la corrida
    save(archMat, 'param', 'sweeps', 'algNames', 'res');
end

% -------------------------------------------------------------------------
% Estadisticas: media e IC de cada metrica, diferencias pareadas PF - RR
% -------------------------------------------------------------------------
for s = 1:nSw
    [res(s).Tm, res(s).Th] = mediaIC(res(s).T/1e6, ICnivel);    % Mbps
    [res(s).Jm, res(s).Jh] = mediaIC(res(s).J, ICnivel);
    [res(s).Efm, res(s).Efh] = mediaIC(res(s).Ef, ICnivel);
    res(s).RB0m = squeeze(mean(res(s).RB0, 2));
    res(s).UE0m = squeeze(mean(res(s).UE0, 2));
    [res(s).dTm, res(s).dTh] = mediaIC(res(s).T(:,:,iA)/1e6 - res(s).T(:,:,iB)/1e6, ICnivel);
    [res(s).dJm, res(s).dJh] = mediaIC(res(s).J(:,:,iA) - res(s).J(:,:,iB), ICnivel);
    res(s).dTrel = 100*res(s).dTm ./ res(s).Tm(:,iB);   % % sobre la media de RR
    res(s).clase = arrayfun(@(v) clasificar(res(s).dTm(v), res(s).dTh(v), ...
        res(s).dJm(v), res(s).dJh(v), algNames{iA}, algNames{iB}), ...
        (1:numel(sweeps(s).valores))', 'UniformOutput', false);
end

% CSV por barrido (formato largo: una fila por valor y despachador)
for s = 1:nSw
    vals = sweeps(s).valores(:);
    nV = numel(vals);
    [vv, aa] = ndgrid(1:nV, 1:nAlg);
    vv = vv(:); aa = aa(:);
    idx = sub2ind([nV nAlg], vv, aa);
    Tb = table(repmat({sweeps(s).campo}, numel(vv), 1), vals(vv), algNames(aa)', ...
        res(s).Tm(idx), res(s).Th(idx), res(s).Efm(idx), res(s).Efh(idx), ...
        res(s).Jm(idx), res(s).Jh(idx), res(s).RB0m(idx), res(s).UE0m(idx), ...
        'VariableNames', {'Parametro', 'Valor', 'Despachador', ...
        'Throughput_Mbps', 'Throughput_IC', 'Ef_bpsHz', 'Ef_IC', ...
        'Jain', 'Jain_IC', 'RB_sin_bits_pct', 'UE_sin_bits_pct'});
    writetable(Tb, fullfile(outDir, ['metricas_' sweeps(s).campo sufijo '.csv']));
end

% CSV y resumen en consola de la comparacion PF - RR
Tc = table();
for s = 1:nSw
    vals = sweeps(s).valores(:);
    Tc = [Tc; table(repmat({sweeps(s).campo}, numel(vals), 1), vals, ...
        res(s).dTm, res(s).dTh, res(s).dTrel, res(s).dJm, res(s).dJh, res(s).clase, ...
        'VariableNames', {'Parametro', 'Valor', 'dThroughput_Mbps', ...
        'dThroughput_IC', 'dThroughput_rel_pct', 'dJain', 'dJain_IC', ...
        'Clasificacion'})]; %#ok<AGROW>
end
fprintf('\nComparacion %s - %s (%s)\n', algNames{iA}, algNames{iB}, ...
    strrep(textoIC(ICnivel, R), '\pm', '+-'));
disp(Tc);
writetable(Tc, fullfile(outDir, ['comparacion_' algNames{iA} '_' algNames{iB} sufijo '.csv']));

% -------------------------------------------------------------------------
% Fig. 1-3: metricas contra cada parametro (una figura por barrido)
% -------------------------------------------------------------------------
for s = 1:nSw
    x = sweeps(s).valores;
    fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 8]);
    tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

    % (a) Throughput, con la eficiencia espectral en el eje derecho
    ax = nexttile(tl);
    yyaxis(ax, 'left');
    for a = 1:nAlg
        errorbar(ax, x, res(s).Tm(:,a), res(s).Th(:,a), ['-' markers{a}], ...
            'Color', colores(a,:), 'MarkerFaceColor', colores(a,:), ...
            'MarkerSize', 3, 'LineWidth', 1, 'CapSize', 3); hold(ax, 'on');
    end
    ylabel(ax, 'Throughput de la celda (Mbps)');
    yl = [0 1.05*max(res(s).Tm(:) + sinNaN(res(s).Th(:)))];
    ylim(ax, yl);
    yyaxis(ax, 'right');
    ylim(ax, yl*1e6/BW);
    ylabel(ax, 'Eficiencia espectral (bps/Hz)');
    ax.YAxis(1).Color = 'k';
    ax.YAxis(2).Color = 'k';
    yyaxis(ax, 'left');
    xlabel(ax, sweeps(s).etiqueta);
    title(ax, '(a) Throughput y eficiencia espectral', 'FontWeight', 'normal');
    xlim(ax, margenX(x));
    grid(ax, 'on');

    % (b) Equidad de Jain
    ax = nexttile(tl);
    for a = 1:nAlg
        errorbar(ax, x, res(s).Jm(:,a), res(s).Jh(:,a), ['-' markers{a}], ...
            'Color', colores(a,:), 'MarkerFaceColor', colores(a,:), ...
            'MarkerSize', 3, 'LineWidth', 1, 'CapSize', 3); hold(ax, 'on');
    end
    xlabel(ax, sweeps(s).etiqueta);
    ylabel(ax, 'Índice de Jain');
    title(ax, '(b) Equidad de Jain', 'FontWeight', 'normal');
    xlim(ax, margenX(x));
    ylim(ax, [0 1.05]);
    grid(ax, 'on');

    title(tl, ['Métricas contra ' sweeps(s).titulo]);
    subtitle(tl, sprintf('%s; %s', textoFijos(base, sweeps(s).campo), textoIC(ICnivel, R)));
    lg = legend(ax, algNames, 'Orientation', 'horizontal');
    lg.Layout.Tile = 'south';
    estiloFig(fig);
    exportar(fig, outDir, ['fig_metricas_' sweeps(s).campo sufijo]);
end

% -------------------------------------------------------------------------
% Fig. 4: compromiso throughput-equidad. Cada curva recorre los valores
% del parametro; barras de error = IC en ambos ejes. El marcador grande
% con borde negro es el primer valor del barrido (indica el sentido)
% -------------------------------------------------------------------------
fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 8]);
tl = tiledlayout(fig, 1, nSw, 'TileSpacing', 'compact', 'Padding', 'compact');
yMax = max(arrayfun(@(q) max(q.Tm(:) + sinNaN(q.Th(:))), res));
for s = 1:nSw
    ax = nexttile(tl);
    x = sweeps(s).valores;
    hLeg = gobjects(1, nAlg);
    for a = 1:nAlg
        errorbar(ax, res(s).Jm(:,a), res(s).Tm(:,a), res(s).Th(:,a), res(s).Th(:,a), ...
            res(s).Jh(:,a), res(s).Jh(:,a), ['-' markers{a}], ...
            'Color', colores(a,:), 'MarkerFaceColor', colores(a,:), ...
            'MarkerSize', 3, 'LineWidth', 1, 'CapSize', 2); hold(ax, 'on');
        plot(ax, res(s).Jm(1,a), res(s).Tm(1,a), markers{a}, ...
            'MarkerFaceColor', colores(a,:), 'MarkerEdgeColor', 'k', 'MarkerSize', 6);
        hLeg(a) = plot(ax, NaN, NaN, ['-' markers{a}], 'Color', colores(a,:), ...
            'MarkerFaceColor', colores(a,:), 'MarkerSize', 3, 'LineWidth', 1);
    end
    xlabel(ax, 'Índice de Jain');
    if s == 1
        ylabel(ax, 'Throughput de la celda (Mbps)');
    end
    title(ax, sprintf('(%c) Variando %s', 'a' + s - 1, sweeps(s).titulo), ...
        'FontWeight', 'normal');
    subtitle(ax, sprintf('%s = %g \\rightarrow %g (%s)', sweeps(s).simbolo, ...
        x(1), x(end), textoFijos(base, sweeps(s).campo)));
    xlim(ax, [0 1.05]);
    ylim(ax, [0 1.05*yMax]);
    grid(ax, 'on');
end
title(tl, 'Compromiso entre throughput y equidad');
subtitle(tl, ['Marcador grande = primer valor del barrido; ' textoIC(ICnivel, R)]);
lg = legend(hLeg, algNames, 'Orientation', 'horizontal');
lg.Layout.Tile = 'south';
estiloFig(fig);
exportar(fig, outDir, ['fig_compromiso' sufijo]);

% -------------------------------------------------------------------------
% Fig. 5: diferencias pareadas PF - RR en throughput y equidad
% -------------------------------------------------------------------------
fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 11]);
tl = tiledlayout(fig, 2, nSw, 'TileSpacing', 'compact', 'Padding', 'compact');
difs = {'dTm', 'dTh', sprintf('\\Delta throughput %s-%s (Mbps)', algNames{iA}, algNames{iB}), 'Throughput'; ...
        'dJm', 'dJh', sprintf('\\Delta Jain %s-%s', algNames{iA}, algNames{iB}), 'Equidad'};
for fila = 1:2
    for s = 1:nSw
        ax = nexttile(tl);
        title(ax, sprintf('(%c) %s contra %s', 'a' + (fila-1)*nSw + s - 1, ...
            difs{fila,4}, sweeps(s).simbolo), 'FontWeight', 'normal');
        hold(ax, 'on');
        x = sweeps(s).valores;
        errorbar(ax, x, res(s).(difs{fila,1}), res(s).(difs{fila,2}), '-o', ...
            'Color', colores(iA,:), 'MarkerFaceColor', colores(iA,:), ...
            'MarkerSize', 3, 'LineWidth', 1, 'CapSize', 3);
        yline(ax, 0, 'k--', 'LineWidth', 0.8);
        xlim(ax, margenX(x));
        grid(ax, 'on');
        if s == 1
            ylabel(ax, difs{fila,3});
        end
        if fila == 2
            xlabel(ax, sweeps(s).etiqueta);
        end
    end
end
title(tl, sprintf('Diferencia pareada %s - %s', algNames{iA}, algNames{iB}));
if montecarlo
    lineaDif = sprintf(['Arriba de la línea en 0, %s supera a %s; si el IC cruza ' ...
        'el 0 la diferencia no es significativa'], algNames{iA}, algNames{iB});
else
    lineaDif = sprintf('Arriba de la línea en 0, %s supera a %s', algNames{iA}, algNames{iB});
end
subtitle(tl, {lineaDif, textoIC(ICnivel, R)});
estiloFig(fig);
exportar(fig, outDir, ['fig_dif_' algNames{iA} '_' algNames{iB} sufijo]);

% -------------------------------------------------------------------------
tiempoTotal = toc(tTotal);
tiempoSim = sum(arrayfun(@(q) sum(q.tEjec(:)), res));  % Solo simulaciones
fprintf('Tiempo total: %.1f min (simulaciones: %.1f min)\n', tiempoTotal/60, tiempoSim/60);
save(archMat, 'param', 'sweeps', 'algNames', 'res', 'Tc', 'tiempoTotal', 'tiempoSim');

% -------------------------------------------------------------------------
function [m, h] = mediaIC(X, nivel)
% Media e semiancho del IC (t de Student) a lo largo de la dimension 2
% (repeticiones). Sin Statistics Toolbox: el cuantil t se obtiene de la
% inversa de la beta incompleta, t = sqrt(gl*(1/I^-1(alfa; gl/2, 1/2) - 1))
n = size(X, 2);
gl = n - 1;
m = squeeze(mean(X, 2));
if gl < 1
    h = NaN(size(m));
    return;
end
tq = sqrt(gl*(1/betaincinv(1 - nivel, gl/2, 0.5) - 1));
h = tq*squeeze(std(X, 0, 2))/sqrt(n);
end

function c = clasificar(dT, hT, dJ, hJ, nomA, nomB)
% Clasifica la condicion segun el signo significativo de las diferencias
% A - B en throughput y equidad (IC que no contiene al 0). Sin Monte Carlo
% (IC = NaN) solo se usa el signo de la diferencia y se marca "(sin IC)"
sT = signoIC(dT, hT);
sJ = signoIC(dJ, hJ);
c = clase(sT, sJ, nomA, nomB);
if isnan(hT) || isnan(hJ)
    c = [strrep(c, ' significativa', '') ' (sin IC)'];
end
end

function c = clase(sT, sJ, nomA, nomB)
if sT >= 0 && sJ >= 0 && (sT + sJ) > 0
    c = sprintf('%s favorable', nomA);
elseif sT <= 0 && sJ <= 0 && (sT + sJ) < 0
    c = sprintf('%s favorable', nomB);
elseif sT == 0 && sJ == 0
    c = 'Sin diferencia significativa';
elseif sT > 0
    c = sprintf('Compromiso: %s mas throughput, menos equidad', nomA);
else
    c = sprintf('Compromiso: %s menos throughput, mas equidad', nomA);
end
end

function s = signoIC(m, h)
h = sinNaN(h);      % Sin IC: solo el signo de m
if m - h > 0
    s = 1;
elseif m + h < 0
    s = -1;
else
    s = 0;
end
end

function lim = margenX(x)
dx = 0.05*(max(x) - min(x));
lim = [min(x) - dx, max(x) + dx];
end

function txt = textoFijos(base, campo)
% Valores base de los parametros que no se barren (p. ej. 'r = 1000 m, f_i = 0.1')
partes = {};
if ~strcmp(campo, 'N')
    partes{end+1} = sprintf('N = %g UE', base.N);
end
if ~strcmp(campo, 'r')
    partes{end+1} = sprintf('r = %g m', base.r);
end
if ~strcmp(campo, 'fi')
    partes{end+1} = sprintf('f_i = %g', base.fi);
end
txt = strjoin(partes, ', ');
end

function txt = textoIC(nivel, R)
if R > 1
    txt = sprintf('Monte Carlo: media \\pm IC %g %%, %d corridas', 100*nivel, R);
else
    txt = 'UE equiespaciados, corrida única (sin IC)';
end
end

function x = sinNaN(x)
% IC = NaN (sin Monte Carlo) cuenta como 0 en limites de ejes y signos
x(isnan(x)) = 0;
end

function estiloFig(fig)
% Fuente Times de 8 pt, como en Caracterizacion.m. Titulo general en 9 pt
set(findall(fig, '-property', 'FontName'), 'FontName', 'Times New Roman');
set(findall(fig, '-property', 'FontSize'), 'FontSize', 8);
tls = findall(fig, 'Type', 'tiledlayout');
for i = 1:numel(tls)
    tls(i).Title.FontName = 'Times New Roman';
    tls(i).Title.FontSize = 9;
    tls(i).Title.FontWeight = 'bold';
    tls(i).Subtitle.FontName = 'Times New Roman';
    tls(i).Subtitle.FontSize = 8;
end
end

function exportar(fig, outDir, nombre)
exportgraphics(fig, fullfile(outDir, [nombre '.pdf']), 'ContentType', 'vector');
exportgraphics(fig, fullfile(outDir, [nombre '.png']), 'Resolution', 300);
end
