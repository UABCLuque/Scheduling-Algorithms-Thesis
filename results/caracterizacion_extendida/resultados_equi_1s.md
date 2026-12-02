# Resultados de la caracterización extendida: UE equiespaciados, sin Monte Carlo

Resultados del análisis de sensibilidad de `matlab/Caracterizacion_extendida.m` en el modo **sin Monte Carlo** (`rdg = 2`): UE equiespaciados de 0 a r y **una sola corrida por condición**. El escenario, las métricas y la forma de leer las figuras se explican en [`matlab/README.md`](../../matlab/README.md) (§1 y §3).

## 1. Cómo se generaron

| Parámetro | Valor |
|---|---|
| Script | `matlab/Caracterizacion_extendida.m` con `rdg = 2` |
| Posición de los UE | Equiespaciados: `d = r·linspace(0, 1, N)` |
| Corridas por condición | 1, con `rng(1)` (la misma semilla que el artículo de CITCA) |
| Tiempo simulado por corrida | `Tsim = 1` s (100 tramas, 48,000 RB) |
| Escenario base | N = 40 UE, r = 1000 m, f_i = 0.1 (3.5 GHz, 10 MHz, UMa NLOS, buffer lleno) |
| Barridos | N ∈ {10, 20, 40, 60, 80, 100}; r ∈ {250, …, 1500} m; f_i ∈ {0, 0.05, 0.1, 0.15, 0.2, 0.3} |
| Fecha de la corrida | 25 de noviembre de 2026 |
| Tiempo de ejecución | 2.3 min (18 condiciones × 4 despachadores = 72 simulaciones) |

**Archivos de esta carpeta (sufijo `_equi_1s`):**

| Archivo | Contenido |
|---|---|
| `metricas_N_equi_1s.csv`, `metricas_r_equi_1s.csv`, `metricas_fi_equi_1s.csv` | Throughput, eficiencia espectral, Jain y diagnósticos por (valor, despachador). Las columnas `*_IC` quedan en `NaN` porque no hay Monte Carlo. |
| `comparacion_PF_RR_equi_1s.csv` | Diferencia PF − RR en throughput y en Jain por condición, con su clasificación. |
| `fig_metricas_N_equi_1s`, `fig_metricas_r_equi_1s`, `fig_metricas_fi_equi_1s` (`.pdf`/`.png`) | Métricas contra cada parámetro. |
| `fig_compromiso_equi_1s` (`.pdf`/`.png`) | Plano throughput–equidad. |
| `fig_dif_PF_RR_equi_1s` (`.pdf`/`.png`) | Diferencia PF − RR contra cada parámetro. |
| `sensibilidad_equi_1s.mat` | Todos los datos y parámetros de la corrida. |

### Verificación contra el artículo
La condición base (N = 40, r = 1000 m, f_i = 0.1) es la misma llamada con la misma semilla que la corrida de 1 s del artículo. RR (26.400 Mbps, J = 0.7655), BCQI (44.793 Mbps, J = 0.0283) y BET (17.201 Mbps, J = 1.000) coinciden **exactamente** con `results/citca/metricas_1s.csv`.

PF da 30.254 Mbps y J = 0.8342, contra 30.117 Mbps y J = 0.8245 en ese archivo. La diferencia se debe a que `metricas_1s.csv` se generó (18 nov, 20:58) **antes** del último cambio a `PF_FAST_function.m` (18 nov, 22:13). La corrida de 60 s del artículo (22:19) ya usa la versión actual de PF y da 30.269 Mbps y J = 0.8343, consistente con este resultado. Hay que tener en cuenta que el valor de PF en `metricas_1s.csv` está desactualizado.

---

## 2. Resultados por barrido

Throughput de la celda en Mbps (la eficiencia espectral es el mismo número dividido entre 10, en bps/Hz) e índice de Jain. "RB sin bits" es el % de RB asignados a un UE con CQI 0 (desperdiciados).

### 2.1 Número de UE activos (r = 1000 m, f_i = 0.1)

| N | RR | BCQI | BET | PF | Jain RR | Jain BCQI | Jain BET | Jain PF |
|---|---|---|---|---|---|---|---|---|
| 10 | 29.24 | 44.79 | 20.98 | 30.13 | 0.811 | 0.100 | 1.000 | 0.823 |
| 20 | 28.24 | 44.79 | 19.85 | 30.18 | 0.798 | 0.050 | 1.000 | 0.837 |
| 40 | 26.40 | 44.79 | 17.20 | 30.25 | 0.766 | 0.028 | 1.000 | 0.834 |
| 60 | 24.66 | 44.79 | 14.92 | 30.22 | 0.733 | 0.030 | 1.000 | 0.834 |
| 80 | 22.96 | 44.79 | 12.90 | 30.27 | 0.701 | 0.029 | 1.000 | 0.836 |
| 100 | 21.41 | 44.79 | 11.21 | 30.16 | 0.672 | 0.028 | 1.000 | 0.838 |

- **PF prácticamente no cambia** (30.1–30.3 Mbps, J = 0.82–0.84). **RR y BET caen** al aumentar N: RR pierde 27 % de throughput y BET 47 %.
- BCQI se queda siempre en el techo de 44.79 Mbps (todos los RB con CQI 15), y su Jain es ≈ 1/N: con N = 10, J = 0.100.
- Con N = 100, RR desperdicia 5.2 % de los RB y BET 11.0 % (se asignan a UE con CQI 0).

### 2.2 Radio de la celda (N = 40, f_i = 0.1)

| r (m) | RR | BCQI | BET | PF | Jain RR | Jain BCQI | Jain BET | Jain PF |
|---|---|---|---|---|---|---|---|---|
| 250 | 44.72 | 44.79 | 44.72 | 44.79 | 1.000 | 0.074 | 1.000 | 1.000 |
| 500 | 39.49 | 44.79 | 37.99 | 42.15 | 0.970 | 0.049 | 1.000 | 0.989 |
| 750 | 32.20 | 44.79 | 26.70 | 35.82 | 0.878 | 0.036 | 1.000 | 0.926 |
| 1000 | 26.40 | 44.79 | 17.20 | 30.25 | 0.766 | 0.028 | 1.000 | 0.834 |
| 1250 | 22.05 | 44.79 | 10.38 | 26.00 | 0.660 | 0.026 | 1.000 | 0.737 |
| 1500 | 18.81 | 44.79 | 6.15 | 22.24 | 0.571 | 0.025 | 1.000 | 0.647 |

- Es el parámetro que **más afecta a todos** los despachadores menos BCQI.
- Con r = 250 m, todos los UE tienen CQI 15 casi siempre: RR, BET y PF dan prácticamente lo mismo (~44.7 Mbps, J = 1). **Si todos los UE tienen buen canal, el despachador no importa** (salvo BCQI, que sigue concentrando todo en un UE).
- Al crecer r aparecen las diferencias. BET es el más afectado (de 44.7 a 6.2 Mbps), porque para igualar el throughput le da muchos RB a los UE del borde. Con r = 1500 m, BET desperdicia 6.8 % de los RB y RR 2.2 %.
- PF y RR pierden equidad al mismo ritmo, pero PF queda siempre arriba en ambas métricas.

### 2.3 Factor de interferencia (N = 40, r = 1000 m)

| f_i | FN (dB) | RR | BCQI | BET | PF | Jain RR | Jain BCQI | Jain BET | Jain PF |
|---|---|---|---|---|---|---|---|---|---|
| 0 | 0 | 30.25 | 44.79 | 23.26 | 30.25 | 0.840 | 0.025 | 1.000 | 0.840 |
| 0.05 | 2 | 28.31 | 44.79 | 20.17 | 30.28 | 0.802 | 0.025 | 1.000 | 0.838 |
| 0.1 | 4 | 26.40 | 44.79 | 17.20 | 30.25 | 0.766 | 0.028 | 1.000 | 0.834 |
| 0.15 | 6 | 24.61 | 44.79 | 14.80 | 30.19 | 0.731 | 0.033 | 1.000 | 0.834 |
| 0.2 | 8 | 22.96 | 44.79 | 12.73 | 30.15 | 0.699 | 0.038 | 1.000 | 0.832 |
| 0.3 | 12 | 20.09 | 44.79 | 9.76 | 30.14 | 0.645 | 0.045 | 1.000 | 0.829 |

- **Con f_i = 0, PF y RR dan exactamente el mismo resultado** (30.248 Mbps, J = 0.8401).
- Al crecer la interferencia, RR pierde 34 % de throughput y BET 58 %, mientras que **PF se queda prácticamente igual** que sin interferencia (30.14 contra 30.25 Mbps).
- Con f_i = 0.3, BET desperdicia 17.8 % de los RB y RR 9.1 %. PF no desperdicia ninguno en ninguna condición: su métrica es 0 para un RB con CQI 0, así que nunca lo elige mientras haya otro UE que pueda usarlo.
- El Jain de BCQI sube un poco con la interferencia (0.025 → 0.045): la interferencia a veces deja a otro UE cercano con mejor SNR que el más cercano, y este le gana algunos RB.

---

## 3. Lo que muestran los resultados

### 3.1 ¿PF mantiene su ventaja sobre RR?

**En este modo, sí: PF nunca queda por debajo de RR**, en ninguna condición ni en ninguna de las dos métricas (`comparacion_PF_RR_equi_1s.csv`: "PF favorable" en 17 de 18 condiciones y "Sin diferencia" en f_i = 0). Hay dos condiciones que en la práctica son empates, no pérdidas:

| Condición | PF − RR | Por qué no hay diferencia |
|---|---|---|
| f_i = 0 | 0 exacto | Sin interferencia, cada UE tiene la misma SNR en todos los RB. PF no tiene RB "buenos" que elegir y reparte en partes iguales, como RR. |
| r = 250 m | +0.07 Mbps (+0.17 %), J +0.00002 | Todos los UE están en CQI 15. No hay nada que optimizar. Aunque el CSV la marca como "PF favorable", en la práctica es un empate. |

La ventaja de PF **crece con la interferencia y con el número de UE** (hasta +10.1 Mbps / +50 % con f_i = 0.3, y +8.8 Mbps / +41 % con N = 100). Contra el radio, sube hasta un máximo de +3.96 Mbps en r = 1250 m y baja un poco en 1500 m, aunque en términos relativos sigue creciendo (+18.2 %).

Así que, dentro de este modelo, **PF deja de ser la mejor alternativa frente a RR solo cuando no hay variación del canal entre RB o cuando todos los UE tienen el canal saturado**. En esas condiciones ambos son equivalentes. No se encontró ninguna condición en la que RR supere a PF.

### 3.2 En este modelo, PF es casi inmune a la interferencia

La observación más fuerte de esta corrida es que **PF da lo mismo con cualquier nivel de interferencia**: alrededor de 30.2 Mbps y J ≈ 0.83, que es justamente lo que dan PF y RR sin interferencia. La explicación probable está en cómo se modela la interferencia: en cada RB y para cada UE se sortea un valor independiente `|N(0, FN)|` que solo puede degradar la SNR. Con 480 RB por trama, PF casi siempre encuentra para cada UE RB con interferencia cercana a 0, y lo atiende ahí. En la práctica, "esquiva" la interferencia, mientras que RR y BET la reciben completa.

Es una interpretación consistente con los datos, pero el modelo la favorece: la interferencia real no es independiente entre RB contiguos ni entre tramas, así que no siempre se podría esquivar así. **La ventaja de PF sobre RR en estos resultados viene casi por completo del término de interferencia**, y la tesis debe decirlo al presentarlos (ver también `matlab/README.md`, §3.7).

### 3.3 El barrido de N mide en realidad la interferencia

En el modelo, la dispersión de la interferencia es `FN = N·f_i`. Comparando RR y BET en el barrido de N (f_i = 0.1) con el barrido de f_i (N = 40) **al mismo FN**, los resultados casi coinciden:

| FN (dB) | RR, barrido de N | RR, barrido de f_i | BET, barrido de N | BET, barrido de f_i |
|---|---|---|---|---|
| 2 | 28.24 (N = 20) | 28.31 (f_i = 0.05) | 19.85 | 20.17 |
| 6 | 24.66 (N = 60) | 24.61 (f_i = 0.15) | 14.92 | 14.80 |
| 8 | 22.96 (N = 80) | 22.96 (f_i = 0.2) | 12.90 | 12.73 |

Es decir, **la caída de RR y BET al aumentar el número de usuarios se debe casi toda al aumento de la interferencia, no a que haya más usuarios**. Tiene sentido: con los UE equiespaciados de 0 a r, agregar usuarios no cambia cómo se reparten las distancias, solo las hace más densas. Esto apoya la pregunta pendiente de fijar FN en el barrido de N para separar ambos efectos.

### 3.4 El compromiso throughput–equidad (`fig_compromiso_equi_1s`)

- Los cuatro despachadores forman la frontera esperada: **BCQI** arriba a la izquierda (máximo throughput, equidad ≈ 1/N), **BET** en el borde derecho (J = 1, throughput más bajo) y **RR** y **PF** en medio.
- En los barridos de N y de f_i, **PF se queda como un solo punto** (no se mueve), mientras RR se desplaza hacia abajo y a la izquierda: pierde throughput y equidad a la vez. La distancia entre ambos es la ventaja de PF.
- En el barrido de r, PF y RR recorren **casi la misma curva**, con PF siempre un poco arriba y a la derecha, y ambas convergen en la esquina superior derecha (r = 250 m) junto con BET. El radio mueve a todos los despachadores a lo largo de la frontera; la interferencia separa a PF de RR.
- PF domina a RR (arriba y a la derecha) en todas las condiciones. BET es el único que mantiene J = 1, pero a costa de un throughput que cae mucho más rápido que el de los demás.

---

## 4. Alcance y precauciones

1. **Es una sola corrida por condición, con una sola distribución de usuarios** (equiespaciados). No hay intervalos de confianza, así que no se puede afirmar estadísticamente que diferencias pequeñas sean reales (p. ej. las variaciones de PF entre 30.13 y 30.28 Mbps, que son ruido de la interferencia sorteada). Las tendencias grandes (RR y BET cayendo, PF constante) sí son claras. El modo Monte Carlo (`rdg = 1`) permitiría confirmarlas con IC.
2. **Modelo de una dimensión** (solo la distancia, UE sobre una línea). Sobrerrepresenta a los UE cercanos a la gNB frente a una celda real de dos dimensiones (ver `matlab/README.md`, §1).
3. **Sin desvanecimiento rápido, sombra ni interferencia real entre celdas.** Los throughputs absolutos son optimistas, y la ventaja de PF depende del modelo de interferencia (§3.2).
4. **La eficiencia espectral no aporta información adicional**: con BW fijo en 10 MHz es el throughput dividido entre 10.
5. Los números son reproducibles (semilla fija, salidas guardadas en esta carpeta). Para citarlos en la tesis hay que indicar que corresponden a una sola realización con UE equiespaciados.
