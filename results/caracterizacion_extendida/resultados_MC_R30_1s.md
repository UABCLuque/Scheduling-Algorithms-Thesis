# Resultados de la caracterización extendida: Monte Carlo (R = 30)

Resultados del análisis de sensibilidad de `matlab/Caracterizacion_extendida.m` en el modo **Monte Carlo** (`rdg = 1`): distancias aleatorias uniformes en [0, r], **30 corridas independientes por condición** y media con intervalo de confianza (IC) del 95 %. El escenario, las métricas, el método y la forma de leer las figuras se explican en [`matlab/README.md`](../../matlab/README.md) (§1 y §3). Los resultados del modo sin Monte Carlo están en [`resultados_equi_1s.md`](resultados_equi_1s.md).

## 1. Cómo se generaron

| Parámetro | Valor |
|---|---|
| Script | `matlab/Caracterizacion_extendida.m` con `rdg = 1` |
| Posición de los UE | Aleatorias uniformes en distancia: `d = r·rand(1, N)`, nuevas en cada corrida |
| Corridas por condición | 30, con semillas `rng(1)` … `rng(30)`. En una misma corrida los cuatro despachadores usan la misma semilla (números aleatorios comunes) |
| Estadística | Media ± semiancho del IC del 95 % con la t de Student (29 grados de libertad, t = 2.045). Diferencias PF − RR pareadas por corrida |
| Tiempo simulado por corrida | `Tsim = 1` s (100 tramas, 48,000 RB) |
| Escenario base | N = 40 UE, r = 1000 m, f_i = 0.1 (3.5 GHz, 10 MHz, UMa NLOS, buffer lleno) |
| Barridos | N ∈ {10, 20, 40, 60, 80, 100}; r ∈ {250, …, 1500} m; f_i ∈ {0, 0.05, 0.1, 0.15, 0.2, 0.3} |
| Fecha de la corrida | 25 de noviembre de 2026 |
| Tiempo de ejecución | 47.3 min (18 condiciones × 30 corridas × 4 despachadores = 2160 simulaciones) |

**Cómo se produjeron los archivos.** Las 2160 simulaciones se corrieron en MATLAB en modo `-batch`. Al terminar, y ya con todas las corridas guardadas en `sensibilidad_MC_R30_1s.mat`, MATLAB se cerró con un error interno (*access violation*) al escribir el primer CSV. Las estadísticas, los CSV y las figuras se generaron después con el mismo script y `reusarMat = true`, que carga las corridas de ese `.mat` (verifica que los parámetros coincidan) sin volver a simular. Los números son los mismos que habría dado la corrida completa.

**Corrección previa en `BCQI_function.m`.** Con posiciones aleatorias y f_i = 0, a veces caen dos UE a menos de 10 m de la gNB (la distancia mínima del modelo UMa), y entonces tienen exactamente la misma SNR. BCQI le asignaba el RB a los dos y fallaba. Ahora atiende a uno al azar, como ya lo hacían BET y PF. Esto no cambia ningún resultado anterior: sin empate, el código hace exactamente lo mismo que antes.

**Archivos de esta carpeta (sufijo `_MC_R30_1s`):**

| Archivo | Contenido |
|---|---|
| `metricas_N_MC_R30_1s.csv`, `metricas_r_MC_R30_1s.csv`, `metricas_fi_MC_R30_1s.csv` | Media y semiancho del IC de throughput, eficiencia espectral y Jain, más los diagnósticos, por (valor, despachador). |
| `comparacion_PF_RR_MC_R30_1s.csv` | Diferencia pareada PF − RR en throughput y en Jain por condición, con IC y clasificación. |
| `fig_metricas_N_MC_R30_1s`, `fig_metricas_r_MC_R30_1s`, `fig_metricas_fi_MC_R30_1s` (`.pdf`/`.png`) | Métricas contra cada parámetro, con barras de IC. |
| `fig_compromiso_MC_R30_1s` (`.pdf`/`.png`) | Plano throughput–equidad. |
| `fig_dif_PF_RR_MC_R30_1s` (`.pdf`/`.png`) | Diferencia pareada PF − RR contra cada parámetro, con IC. |
| `sensibilidad_MC_R30_1s.mat` | Las 2160 corridas individuales, las estadísticas y los parámetros. |

---

## 2. Resultados por barrido

Throughput de la celda en Mbps, como media ± semiancho del IC del 95 % (la eficiencia espectral es el mismo número entre 10, en bps/Hz). BCQI da 44.79 Mbps (el techo, todos los RB con CQI 15) en todas las condiciones, sin variación entre corridas, así que en las tablas solo aparece su Jain. Los IC de Jain son de ±0.023 o menos (0 para BET) y no se muestran; están en los CSV. La condición base (N = 40, r = 1000 m, f_i = 0.1) aparece en los tres barridos con los mismos números, porque es la misma simulación.

### 2.1 Número de UE activos (r = 1000 m, f_i = 0.1)

| N | RR | BET | PF | Jain RR | Jain BCQI | Jain BET | Jain PF |
|---|---|---|---|---|---|---|---|
| 10 | 30.28 ± 1.90 | 24.00 ± 2.27 | 31.12 ± 1.84 | 0.843 | 0.103 | 1.000 | 0.855 |
| 20 | 28.98 ± 1.07 | 21.29 ± 1.19 | 30.76 ± 1.01 | 0.812 | 0.063 | 1.000 | 0.843 |
| 40 | 26.33 ± 0.80 | 17.91 ± 0.81 | 30.17 ± 0.74 | 0.773 | 0.038 | 1.000 | 0.842 |
| 60 | 24.61 ± 0.72 | 15.27 ± 0.57 | 30.24 ± 0.65 | 0.738 | 0.031 | 1.000 | 0.841 |
| 80 | 22.86 ± 0.60 | 13.19 ± 0.48 | 30.22 ± 0.57 | 0.706 | 0.029 | 1.000 | 0.842 |
| 100 | 21.25 ± 0.45 | 11.41 ± 0.32 | 30.17 ± 0.43 | 0.676 | 0.029 | 1.000 | 0.841 |

- **PF se mantiene en ~30.2 Mbps y J ≈ 0.84** (de 30.17 a 31.12 Mbps; las variaciones son menores que sus IC). **RR pierde 30 % de throughput y BET 52 %** de N = 10 a N = 100.
- Los IC se angostan al crecer N: con más usuarios por corrida, la distribución de distancias de cada corrida se parece más a la uniforme y varía menos de una corrida a otra.
- Con N = 100, RR desperdicia 5.2 % de los RB y BET 10.5 % (asignados a UE con CQI 0). PF no desperdicia ninguno.

### 2.2 Radio de la celda (N = 40, f_i = 0.1)

| r (m) | RR | BET | PF | Jain RR | Jain BCQI | Jain BET | Jain PF |
|---|---|---|---|---|---|---|---|
| 250 | 44.73 ± 0.01 | 44.73 ± 0.01 | 44.79 ± 0.00 | 1.000 | 0.068 | 1.000 | 1.000 |
| 500 | 39.70 ± 0.42 | 38.42 ± 0.51 | 42.46 ± 0.26 | 0.974 | 0.048 | 1.000 | 0.990 |
| 750 | 32.26 ± 0.69 | 27.33 ± 0.80 | 36.05 ± 0.62 | 0.885 | 0.041 | 1.000 | 0.933 |
| 1000 | 26.33 ± 0.80 | 17.91 ± 0.81 | 30.17 ± 0.74 | 0.773 | 0.038 | 1.000 | 0.842 |
| 1250 | 21.81 ± 0.86 | 11.04 ± 0.67 | 25.51 ± 0.85 | 0.667 | 0.036 | 1.000 | 0.746 |
| 1500 | 18.44 ± 0.89 | 6.68 ± 0.50 | 21.83 ± 0.88 | 0.577 | 0.035 | 1.000 | 0.658 |

- El radio sigue siendo el parámetro que **más afecta a todos** los despachadores menos BCQI.
- Con r = 250 m, RR, BET y PF dan prácticamente lo mismo (~44.7 Mbps, J = 1).
- BET es el más afectado (de 44.7 a 6.7 Mbps). Con r = 1500 m, BET desperdicia 5.6 % de los RB y RR 1.9 %.

### 2.3 Factor de interferencia (N = 40, r = 1000 m)

| f_i | FN (dB) | RR | BET | PF | Jain RR | Jain BCQI | Jain BET | Jain PF |
|---|---|---|---|---|---|---|---|---|
| 0 | 0 | 30.23 ± 0.74 | 23.79 ± 0.83 | 30.23 ± 0.74 | 0.845 | 0.029 | 1.000 | 0.845 |
| 0.05 | 2 | 28.28 ± 0.78 | 20.80 ± 0.83 | 30.20 ± 0.74 | 0.810 | 0.033 | 1.000 | 0.843 |
| 0.1 | 4 | 26.33 ± 0.80 | 17.91 ± 0.81 | 30.17 ± 0.74 | 0.773 | 0.038 | 1.000 | 0.842 |
| 0.15 | 6 | 24.48 ± 0.82 | 15.43 ± 0.76 | 30.15 ± 0.74 | 0.739 | 0.042 | 1.000 | 0.841 |
| 0.2 | 8 | 22.76 ± 0.82 | 13.34 ± 0.70 | 30.14 ± 0.74 | 0.708 | 0.046 | 1.000 | 0.840 |
| 0.3 | 12 | 19.78 ± 0.81 | 10.25 ± 0.58 | 30.12 ± 0.74 | 0.655 | 0.053 | 1.000 | 0.836 |

- **Con f_i = 0, PF y RR dan exactamente lo mismo en las 30 corridas.**
- De f_i = 0 a 0.3, RR pierde 35 % de throughput y BET 57 %, mientras que **PF pierde 0.4 %** (30.23 → 30.12 Mbps).
- El IC de PF es ±0.74 Mbps en todo el barrido: su variación entre corridas viene de las posiciones de los usuarios, no de la interferencia.
- Con f_i = 0.3, BET desperdicia 16.3 % de los RB y RR 8.7 %. BCQI deja sin ningún bit entre 84 % y 97 % de los UE según el nivel de interferencia.

---

## 3. Lo que muestran los resultados

### 3.1 ¿PF mantiene su ventaja sobre RR?

**Sí, con significancia estadística.** La diferencia pareada PF − RR (`comparacion_PF_RR_MC_R30_1s.csv`, `fig_dif_PF_RR_MC_R30_1s`) es positiva y su IC excluye el 0, en throughput y en Jain, en **17 de las 18 condiciones** ("PF favorable"). La única excepción es f_i = 0 ("Sin diferencia significativa"), donde la diferencia es exactamente 0.

| Condición | ΔThroughput PF − RR (Mbps) | % sobre RR | ΔJain PF − RR |
|---|---|---|---|
| N = 10 | +0.85 ± 0.13 | +2.8 % | +0.013 ± 0.002 |
| N = 40 (base) | +3.84 ± 0.15 | +14.6 % | +0.069 ± 0.004 |
| N = 100 | +8.92 ± 0.17 | +42.0 % | +0.165 ± 0.004 |
| r = 250 m | +0.06 ± 0.01 | +0.14 % | +0.00001 |
| r = 1000 m (máximo) | +3.84 ± 0.15 | +14.6 % | +0.069 ± 0.004 |
| r = 1500 m | +3.39 ± 0.14 | +18.4 % | +0.081 ± 0.003 |
| f_i = 0 | 0 (exacto) | 0 | 0 |
| f_i = 0.3 | +10.34 ± 0.30 | +52.3 % | +0.182 ± 0.006 |

- La ventaja de PF **crece casi linealmente con f_i y con N**. Contra el radio sube hasta ~3.8 Mbps entre 750 y 1000 m y baja un poco después, aunque en términos relativos y en Jain sigue creciendo.
- **r = 250 m es estadísticamente significativa pero irrelevante en la práctica** (+0.14 %): todos los UE están en CQI 15. Para la tesis conviene tratarla como empate.
- Así, **PF deja de ser la alternativa más favorable frente a RR solo cuando no hay variación del canal entre RB (f_i = 0) o cuando todos los UE tienen el canal saturado (celda pequeña)**. En ambos casos queda empatado con RR; no hay ninguna condición en la que RR supere a PF.

### 3.2 Por qué se compara con diferencias pareadas

Con N = 10, los IC de RR (30.28 ± 1.90) y de PF (31.12 ± 1.84) **se traslapan**, y viéndolos por separado no se podría afirmar que PF sea mejor. Sin embargo, la diferencia pareada es +0.85 ± 0.13 Mbps, claramente significativa. La razón es que la mayor parte de la variación entre corridas viene de dónde caen los usuarios, y esa variación afecta igual a los dos despachadores. Al restar PF − RR en la misma corrida (misma semilla, mismas posiciones), esa variación se cancela. Es el beneficio de usar números aleatorios comunes.

### 3.3 ¿Fueron suficientes 30 corridas?

Sí. Cada diferencia PF − RR distinta de 0 es **entre 6 y 53 veces el semiancho de su IC** en throughput y entre 5 y 40 veces en Jain. Ninguna conclusión cambiaría con más corridas: aumentar R solo angostaría intervalos que ya están lejos del 0. El IC del throughput de cada despachador es de ±2.5 % a ±4.5 % de la media en la condición base (PF 30.17 ± 0.74, RR 26.33 ± 0.80, BET 17.91 ± 0.81 Mbps).

### 3.4 Comparación con el modo sin Monte Carlo

Las conclusiones son **las mismas** que con los UE equiespaciados, y las medias quedan muy cerca: en la condición base, RR 26.33 ± 0.80 contra 26.40, PF 30.17 ± 0.74 contra 30.25 y BET 17.91 ± 0.81 contra 17.20 Mbps. Las diferencias más notables son:

- **BET con pocos UE** (N = 10: 24.00 ± 2.27 contra 20.98 Mbps equiespaciados). Con `linspace`, uno de los 10 UE queda exactamente en el borde (r = 1000 m), que es el peor caso, y BET le da muchos RB para igualarlo. Con posiciones aleatorias, el UE más lejano está en promedio a N/(N+1)·r ≈ 909 m.
- **El Jain de BCQI es un poco mayor** en Monte Carlo (0.029–0.103 contra 0.025–0.100). Con posiciones aleatorias, a veces caen dos o más UE muy cerca de la gNB y se reparten los RB.

Es decir, el modo sin Monte Carlo ya daba las tendencias correctas. El Monte Carlo añade la confirmación estadística y quita la dependencia de una distribución particular de los usuarios.

### 3.5 Lo que se mantiene de la corrida sin Monte Carlo

Las observaciones de `resultados_equi_1s.md` (§3.2 a §3.4) se confirman con IC:

- **PF es casi inmune a la interferencia en este modelo** (§2.3). La explicación probable sigue siendo que la interferencia se sortea independiente en cada RB y PF elige para cada UE los RB con interferencia baja. **La ventaja de PF sobre RR depende de ese modelo**, y la tesis debe decirlo.
- **El barrido de N refleja sobre todo la interferencia** (`FN = N·f_i`). Al mismo FN, RR da lo mismo en ambos barridos, dentro del IC: 24.61 ± 0.72 (N = 60) contra 24.48 ± 0.82 (f_i = 0.15), y 22.86 ± 0.60 (N = 80) contra 22.76 ± 0.82 (f_i = 0.2).
- **En el plano throughput–equidad** (`fig_compromiso_MC_R30_1s`), PF domina a RR en todas las condiciones; en los barridos de N y f_i PF casi no se mueve, mientras RR baja y se va a la izquierda. En el de r, ambos recorren casi la misma curva, con PF siempre arriba y a la derecha.

---

## 4. Alcance y precauciones

1. **Modelo de una dimensión** (solo la distancia, UE sobre una línea). Las posiciones aleatorias son uniformes en distancia, no en área, así que sobrerrepresentan a los UE cercanos a la gNB frente a una celda real de dos dimensiones (ver `matlab/README.md`, §1). Una distribución uniforme en el área (`d = r·sqrt(rand)`) pondría más usuarios cerca del borde.
2. **Sin desvanecimiento rápido, sombra ni interferencia real entre celdas.** Los throughputs absolutos son optimistas y la ventaja de PF depende del modelo de interferencia (§3.5).
3. **El IC cubre solo la variación de las posiciones y de la interferencia sorteada**, no la incertidumbre del modelo en sí.
4. **La eficiencia espectral no aporta información adicional**: con BW fijo en 10 MHz es el throughput dividido entre 10.
5. Los números son reproducibles (semillas fijas, todas las corridas guardadas en `sensibilidad_MC_R30_1s.mat`). Para citarlos en la tesis hay que indicar el número de corridas, el nivel de confianza y que las posiciones son uniformes en distancia. El método de IC necesita una referencia de análisis de salida de simulaciones: [CITA REQUERIDA].
