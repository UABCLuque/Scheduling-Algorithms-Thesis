# Origen de los datos de la Metodología (7mo borrador)

Este documento indica de dónde sale cada número que aparece en la sección de Metodología del `7mo_Borrador.docx`, en particular en "Caracterización de los despachadores". Para cada afirmación se da el archivo, la variable, el cálculo y el valor exacto antes de redondear.

Todos los valores se obtuvieron leyendo directamente los dos archivos `.mat` de esta carpeta. No se volvió a correr ninguna simulación.

## 1. Archivos de esta carpeta

La carpeta tiene dos subcarpetas: `caracterizacion_base` (escenario de referencia, corrida de 60 s) y `analisis_sensibilidad` (caracterización extendida). Para usar los comandos de MATLAB de este documento, primero hay que entrar con `cd` a la subcarpeta correspondiente.

| Archivo | Copia de | Script que lo genera | Qué respalda en la tesis |
|---|---|---|---|
| `caracterizacion_base\caracterizacion_60s.mat` | `results\citca\caracterizacion_60s.mat` | `matlab\Caracterizacion.m` con `Tsim = 60`, `seed = 1` | Escenario de referencia: Tabla M.2, Figura M.2, Tabla M.3 y todos los porcentajes de RB y de ventaja de PF (es la corrida publicada en CITCA) |
| `analisis_sensibilidad\sensibilidad_equi_1s.mat` | `results\caracterizacion_extendida\sensibilidad_equi_1s.mat` | `matlab\Caracterizacion_extendida.m` con UE equiespaciados, `Tsim = 1` s, `rng(1)` en cada corrida | Análisis de sensibilidad: Tabla M.4, Tabla M.5, Figura M.3 y los párrafos de análisis |

Los mismos números también están en archivos CSV, que se abren en Excel. Se copiaron a las subcarpetas:

| Archivo CSV | Equivale a | Columnas |
|---|---|---|
| `caracterizacion_base\metricas_60s.csv` | `metA` de `caracterizacion_60s.mat` | Despachador, throughput (Mbps), eficiencia espectral, Jain, tiempo de ejecución (s) |
| `analisis_sensibilidad\metricas_N_equi_1s.csv` | `res(1)` de `sensibilidad_equi_1s.mat` (barrido de N) | Parámetro, valor, despachador, throughput (Mbps), eficiencia espectral, Jain, % de RB sin bits (CQI 0), % de UE sin bits |
| `analisis_sensibilidad\metricas_r_equi_1s.csv` | `res(2)` (barrido de r) | Igual que el anterior |
| `analisis_sensibilidad\metricas_fi_equi_1s.csv` | `res(3)` (barrido de f_I) | Igual que el anterior |
| `analisis_sensibilidad\comparacion_PF_RR_equi_1s.csv` | Diferencias PF − RR de las 18 condiciones | Diferencia de throughput (Mbps y %) y de Jain |

Las figuras de la Metodología también están en las subcarpetas, en PNG y en PDF. Son las mismas imágenes que tiene el Word:

| Figura | Archivo | Copia de |
|---|---|---|
| Figura M.2 | `caracterizacion_base\fig_tp_distancia_60s.png` / `.pdf` | `results\citca\` |
| Figura M.3 | `analisis_sensibilidad\fig_compromiso_equi_1s.png` / `.pdf` | `results\caracterizacion_extendida\` |

La Figura M.1 (diagrama de flujo) no está aquí porque no sale de una simulación.

Las columnas de los CSV que terminan en `_IC` están vacías (`NaN`) en esta corrida y no se usan en la tesis.

Los CSV no incluyen los datos por UE (distancia, RB y tasa de cada UE). Esos datos solo están en `infoA` de `caracterizacion_60s.mat`, así que los porcentajes de RB del escenario de referencia y el 57% del UE del borde solo se pueden verificar con el `.mat`.

> **Importante:** para la tesis se deben usar solo estos dos `.mat`. Los demás archivos de `results\citca` son corridas anteriores, hechas con versiones intermedias del código, y algunos valores de PF no coinciden. Esos archivos son `caracterizacion.mat`, `caracterizacion_1s.mat`, `metricas.csv` y `metricas_1s.csv`. Por ejemplo, `metricas_1s.csv` da 30.12 Mbps para PF.

### 1.1 Contenido de `caracterizacion_60s.mat`

```matlab
load caracterizacion_60s.mat
param     % seed=1, N=40, r=1000, freq=3.5e9, Pout=43, BW=10e6, TTI=0.01,
          % fi=0.1, rdg=2, plm='38901_UMa_NLOS', Tsim=60, framesA=6000
algNames  % {'RR','BCQI','BET','PF'}  -> el índice a = 1..4 sigue este orden
metA      % 4x5: [throughput (bps), Jain, Ef (bits/s/Hz), retardo, outage]
infoA(a)  % por despachador:
          %   .d       distancia de cada UE a la gNB (m), 40 valores
          %   .sumData bits recibidos por cada UE en los 60 s
          %   .RB_UE   RB asignados a cada UE en los 60 s
          %   .tp_UE   tasa individual R_i = sumData/60 (bps), ecuación (14)
```

El total de RB de la simulación es K × F = 480 × 6000 = **2,880,000 RB**. Por eso el porcentaje de RB de un UE es `100*infoA(a).RB_UE/2880000`.

### 1.2 Contenido de `sensibilidad_equi_1s.mat`

```matlab
load sensibilidad_equi_1s.mat
param.base       % N=40, r=1000, fi=0.1 (condición base)
param.Tsim       % 1 s  -> param.frames = 100 tramas
sweeps(s)        % s=1: N, s=2: r, s=3: fi ; sweeps(s).valores = valores del barrido
res(s).T         % 6x4, throughput de la celda (bps); fila = valor del barrido, columna = algNames
res(s).J         % 6x4, índice de Jain
res(s).Ef        % 6x4, eficiencia espectral (bits/s/Hz)
res(s).RB0       % 6x4, % de RB asignados con CQI 0 (no se mencionan en la tesis)
tiempoTotal      % 135.3 s de ejecución de todo el script
```

La condición base aparece tres veces, una en cada barrido: `res(1)` fila 3 (N = 40), `res(2)` fila 4 (r = 1000) y `res(3)` fila 3 (fi = 0.1). Los valores son idénticos en las tres.

---

## 2. Escenario de referencia (`caracterizacion_60s.mat`)

### 2.1 Tabla M.3

| Despachador | Texto (Mbps / bits/s/Hz / J) | Valor exacto | Comando |
|---|---|---|---|
| RR | 26.4 / 2.64 / 0.77 | 26.4300 Mbps / 2.6430 / 0.76574 | `metA(1,[1 3 2])` |
| BCQI | 44.8 / 4.48 / 0.03 | 44.7930 Mbps / 4.4793 / 0.02832 | `metA(2,[1 3 2])` |
| BET | 17.2 / 1.72 / 1.00 | 17.2385 Mbps / 1.7239 / 0.99999997 | `metA(3,[1 3 2])` |
| PF | 30.3 / 3.03 / 0.83 | 30.2692 Mbps / 3.0269 / 0.83426 | `metA(4,[1 3 2])` |

La tasa total también se obtiene como `sum(infoA(a).tp_UE)`, ecuación (16). Jain se obtiene con la ecuación (17) sobre `infoA(a).tp_UE`, y da los mismos valores.

### 2.2 Afirmaciones del texto

| # | Afirmación en el texto | Cálculo | Valor exacto |
|---|---|---|---|
| 1 | RR: "cada UE recibe el 2.5% de los RB disponibles" | `infoA(1).RB_UE` vale 72,000 en los 40 UE → 72,000 / 2,880,000 | 2.500% en todos |
| 2 | BCQI: "únicamente tres de los cuarenta UE reciben recursos" | `nnz(infoA(2).sumData > 0)` | 3 |
| 3 | "El UE ubicado junto a la gNB recibe el 93.75% de los RB… 42.0 Mbps" | UE 1 (d = 0 m): `RB_UE(1)` = 2,699,935 → /2,880,000; `tp_UE(1)` | 93.748%; 41.992 Mbps |
| 4 | "el usuario situado a 25.6 metros recibe el 6.25% y obtiene 2.8 Mbps" | UE 2 (d = 25.64 m): `RB_UE(2)` = 180,055; `tp_UE(2)` | 6.252%; 2.800 Mbps |
| 5 | "el usuario situado a 51.3 metros solo recibe 10 RB" | UE 3 (d = 51.28 m): `RB_UE(3)` | 10 RB (155.5 bps) |
| 6 | "sumando… 44.8 Mbps" | `sum(infoA(2).tp_UE)` | 44.793 Mbps |
| 7 | "los 37 UE restantes no reciben RB" | `nnz(infoA(2).RB_UE == 0)` | 37 |
| 8 | BET: "desde el 0.96% para el UE más cercano… hasta el 7.07% para el UE en el borde" | `RB_UE(1)` = 27,715 y `RB_UE(40)` = 203,581 de `infoA(3)` | 0.962% y 7.069% |
| 9 | PF: "proporciones que varían entre el 2.12% y el 2.52% por UE" | `min/max(infoA(4).RB_UE)` = 61,084 (UE 34, a 846.2 m) y 72,502 | 2.121% y 2.517% |
| 10 | "PF obtiene… 30.3 Mbps, lo que representa un incremento del 15% respecto a RR" | `sum(tp_UE)` PF / RR − 1 = 30.2692 / 26.4300 − 1 | +14.53% (redondeado a 15%) |
| 11 | PF "alcanza un índice de equidad de 0.83, superior al de RR (0.77)" | `metA(4,2)` y `metA(1,2)` | 0.8343 y 0.7657 |
| 12 | PF "proporciona una tasa de transmisión de datos 57% mayor que la de RR al UE ubicado en el borde de la celda" | `infoA(4).tp_UE(40) / infoA(1).tp_UE(40) − 1` = 238,678 / 152,481 − 1 | +56.53% (redondeado a 57%) |
| 13 | Distancias 25.6 m y 51.3 m | Ecuación (4) con r = 1000, N = 40, d_min = 0: r/(N−1) = 25.64 m | `infoA(a).d(2:3)` |

**Figura M.2** (`results\citca\fig_tp_distancia_60s.png`) se grafica en `Caracterizacion.m`, línea 94, con `plot(infoA(a).d, infoA(a).tp_UE/1e3)`, es decir, R_i en kbps contra la distancia.

---

## 3. Análisis de sensibilidad (`sensibilidad_equi_1s.mat`)

### 3.1 Tabla M.4 y descripción del barrido

| Afirmación | Origen |
|---|---|
| Condición base N = 40, r = 1000 m, f_I = 0.1 | `param.base` |
| Valores de cada barrido | `sweeps(1).valores` = 10…100; `sweeps(2).valores` = 250…1500; `sweeps(3).valores` = 0…0.3 |
| "una simulación de 1 s (100 tramas) por condición y por despachador" | `param.Tsim = 1`, `param.frames = 100` |
| Número de simulaciones (ya no aparece en el texto) | 3 barridos × 6 valores × 4 despachadores = 72 |
| Tiempo de ejecución (ya no aparece en el texto) | `tiempoTotal` = 135.3 s ≈ 2.3 min |

### 3.2 Tabla M.5

Los valores salen de `res(s).T/1e6` (Mbps) y de `res(s).J`. Las columnas son RR = 1, BET = 3 y PF = 4.

| Fila de la tabla | Índice | RR Mbps / J | BET Mbps / J | PF Mbps / J |
|---|---|---|---|---|
| Base | `res(1)`, fila 3 | 26.4003 / 0.76548 | 17.2011 / 1.0000 | 30.2544 / 0.83421 |
| N = 10 | `res(1)`, fila 1 | 29.2421 / 0.8112 | 20.9838 / 1.0000 | 30.1277 / 0.8230 |
| N = 100 | `res(1)`, fila 6 | 21.4070 / 0.6723 | 11.2058 / 1.0000 | 30.1612 / 0.8375 |
| r = 250 m | `res(2)`, fila 1 | 44.7188 / 0.99999 | 44.7151 / 1.0000 | 44.7927 / 1.0000 |
| r = 1500 m | `res(2)`, fila 6 | 18.8142 / 0.5712 | 6.1488 / 1.0000 | 22.2413 / 0.6465 |
| f_I = 0 | `res(3)`, fila 1 | 30.2483 / 0.8401 | 23.2566 / 1.0000 | 30.2483 / 0.8401 |
| f_I = 0.3 | `res(3)`, fila 6 | 20.0903 / 0.6453 | 9.7573 / 1.0000 | 30.1427 / 0.8292 |

### 3.3 Afirmaciones del texto

| # | Afirmación en el texto | Cálculo / origen | Valor exacto |
|---|---|---|---|
| 1 | "Los valores de la condición base coinciden con los de la Tabla M.3" | Base de 1 s (`res(1)`, fila 3) contra la corrida de 60 s (`metA`) | RR 26.400 vs 26.430; BCQI 44.793 vs 44.793; BET 17.201 vs 17.239; PF 30.254 vs 30.269 Mbps. Jain 0.7655/0.7657, 0.0283/0.0283, 1.000/1.000, 0.8342/0.8343. Son iguales al redondear como en la Tabla M.3. |
| 2 | "BCQI… da 44.79 Mbps (todos los RB con CQI 15) en todas las condiciones" | `res(s).T(:,2)` vale 44,793,000 bps en las 18 filas. Es el máximo posible: 480 RB × 100 tramas × 168 RE × 5.5547 bits/RE (CQI 15) / 1 s | 44.793 Mbps en todas |
| 3 | BCQI "con un valor de equidad… entre 0.025 y 0.100" | `min/max` de `res(s).J(:,2)`: el mínimo es f_I = 0 y el máximo es N = 10 (= 1/N, un solo UE atendido) | 0.0250 y 0.1000 |
| 4 | "PF nunca queda por debajo de RR… igual o mejor en las 18 condiciones y en ambas métricas" | `res(s).T(:,4) - res(s).T(:,1) >= 0` y lo mismo con `J`. Están en las columnas `dThroughput_Mbps` y `dJain` de `comparacion_PF_RR_equi_1s.csv` | Ninguna diferencia es negativa. Son 18 filas (3 × 6), pero la condición base se repite tres veces, así que hay 16 condiciones distintas. |
| 5 | "Solo empatan sin interferencia (f_I = 0)… PF reparte igual que RR" | `res(3)`, fila 1: RR y PF | Empate exacto: 30.2483 Mbps y J = 0.8401 en ambos |
| 6 | "…donde cada UE ve el mismo SINR en todos los RB" | Del modelo, no de la simulación: con f_I = 0, σ_I = 0, así que I_{i,k} = 0 y el SINR (6) solo depende de d_i | (código: `RR_function.m`, líneas 108 y 144) |
| 7 | "…y con r = 250 m, donde todos los UE tienen CQI 15" | `res(2)`, fila 1 | PF 44.7927 contra RR 44.7188 Mbps (+0.074 Mbps, +0.17%). Ver la observación 1. |
| 8 | PF "se mantiene en alrededor de 30.2 Mbps y J ≈ 0.83 (su valor sin interferencia)" | Rango de `res(1).T(:,4)` y `res(3).T(:,4)`, y de sus `J` | 30.13 a 30.28 Mbps; J de 0.823 a 0.840; con f_I = 0, J = 0.8401 |
| 9 | "RR pierde 34% y BET 58% de su tasa… al pasar de f_I = 0 a 0.3" | `1 - res(3).T(6,a)/res(3).T(1,a)` | RR: 1 − 20.0903/30.2483 = 33.58%; BET: 1 − 9.7573/23.2566 = 58.04% |
| 10 | "Su ventaja sobre RR crece hasta +10 Mbps (+50%) y +0.18 en equidad" | Con f_I = 0.3: PF − RR. Fila `fi, 0.3` del CSV de comparación | +10.052 Mbps; +50.04%; +0.1839 en J |
| 11 | "la interferencia se asigna de forma independiente en cada RB" | Del modelo: `RR_function.m`, líneas 141–147. Se genera un `I = abs(FN*randn(1,Qty_UE))` nuevo para cada RB `w`; los otros despachadores hacen lo mismo | — |
| 12 | "la desviación estándar de la interferencia crece como σ_I = N f_I" | Del modelo: `RR_function.m`, línea 108: `FN = Qty_UE * fi` | — |
| 13 | "Al mismo nivel de interferencia (σ_I = 6)…" | 60 × 0.1 = 6 y 40 × 0.15 = 6 | — |
| 14 | "…RR entrega prácticamente los mismos resultados (24.66 Mbps con N = 60… contra 24.61 Mbps con N = 40 y f_I = 0.15)" | `res(1).T(4,1)` y `res(3).T(4,1)` | 24.6611 y 24.6067 Mbps. También coinciden BET (14.92 vs 14.80) y PF (30.22 vs 30.19). |
| 15 | "El radio afecta a todos los despachadores, excepto a BCQI" | `res(2).T(:,2)` es constante (44.793); las otras columnas cambian | — |
| 16 | "En celdas pequeñas RR, BET y PF otorgan resultados prácticamente iguales" | `res(2)`, fila 1 | 44.72 / 44.72 / 44.79 Mbps; J = 1.000 en los tres |
| 17 | "BET pasa de 44.7 a 6.2 Mbps para mantener J = 1" | `res(2).T([1 6],3)` y `res(2).J(:,3)` | 44.715 → 6.149 Mbps; J ≥ 0.999997 en todo el barrido |
| 18 | "PF conserva una ventaja estable sobre RR (+18% con r = 1500 m)" | `res(2).T(:,4)./res(2).T(:,1) - 1` | Con r = 1500: 22.2413/18.8142 − 1 = +18.22%. Ver la observación 2. |
| 19 | Conclusión: PF "deja de tener ventaja solo cuando no hay variación del canal entre RB o cuando todos los UE tienen el canal saturado" | Resume las afirmaciones 5 y 7 | — |
| 20 | "La magnitud de esa ventaja depende del modelo de interferencia…" | Es una interpretación. Se apoya en las afirmaciones 8–11, pero no es un número de la simulación | — |

**Figura M.3** (`results\caracterizacion_extendida\fig_compromiso_equi_1s.png`) se genera en `Caracterizacion_extendida.m`, línea 330. Grafica `res(s).T` contra `res(s).J` para cada barrido.

---

## 4. Valores del modelo que vienen del código (no son resultados)

| Valor en la tesis | Origen en el código |
|---|---|
| N_RB = 24, K = 480 RB por trama | `NR_parametros.m`: tabla `NRBtab`, línea 51 (24 RB con 10 MHz y 30 kHz) × 20 ranuras |
| 168 RE por RB | `NR_parametros.m`, línea 39: `REperRB = SC*Nsimb` = 12 × 14 |
| Umbrales y eficiencias de la Tabla M.1 | `CQI.m`, líneas 14–84 (la fuente de los umbrales sigue como [CITA REQUERIDA]) |
| Distancia mínima de 10 m en UMa NLOS | `Modelo_de_canal.m`, líneas 137 y 143: `dmin = 10`, `d2D = max(dist, dmin)` |
| β = 0.99999, ventana de 10^5 RB ≈ 2 s | `PF_FAST_function.m`, línea 119; `BET_FAST_function.m`, línea 122. 10^5 RB / 480 RB por trama = 208 tramas = 2.08 s |
| σ_I = N f_I e I_{i,k} nueva en cada RB | `RR_function.m`, líneas 108 y 144 |

---
