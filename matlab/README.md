# Caracterización de los despachadores: `Caracterizacion.m` y `Caracterizacion_extendida.m`

Dos scripts caracterizan los cuatro despachadores del enlace descendente (Round Robin, Best CQI, Blind Equal Throughput, Proportional Fair) en una sola celda de 5G NR:

| Script | Propósito | Carpeta de salida |
|---|---|---|
| `Caracterizacion.m` | Evaluación publicada en el artículo de CITCA 2026: **un solo escenario**, una corrida por despachador. | `results/citca/` |
| `Caracterizacion_extendida.m` | **Análisis de sensibilidad** solicitado por los asesores. Usa el mismo escenario y las mismas métricas, pero varía el número de usuarios, el radio de la celda y el factor de interferencia. Se puede correr sin Monte Carlo (UE equiespaciados, una corrida por condición) o con Monte Carlo (posiciones aleatorias, muchas corridas independientes e intervalos de confianza). | `results/caracterizacion_extendida/` |

Las funciones de los despachadores, el modelo de canal y la definición de las métricas se describen en el [`README.md`](../README.md) de la raíz (§2–§4). Este archivo se enfoca en los **parámetros de entrada, las salidas y cómo interpretar los resultados**.

> El README de la raíz todavía describe la configuración anterior tipo LTE (2.6 GHz, 1.4–5 MHz, 84 RE por RB). Los scripts de aquí usan los parámetros de **5G NR** de `NR_parametros.m` (3.5 GHz, 30 kHz entre subportadoras, 168 RE por RB). Las reglas de despacho y la definición de las métricas son las mismas.

---

## 1. Escenario común

Ambos scripts simulan la misma celda. Solo los parámetros marcados como "barrido" cambian en el script extendido.

| Parámetro | Variable | Valor | Motivo / fuente |
|---|---|---|---|
| Frecuencia portadora | `freq` | 3.5 GHz | Banda n78, la principal de FR1 en 5G. |
| Ancho de banda | `BW` | 10 MHz | Menor canal de n78 con 30 kHz entre subportadoras. |
| Separación entre subportadoras | (en `NR_parametros.m`) | 30 kHz (µ = 1) | Numerología usual en n78. |
| RB por trama | `RBxFrame` | 24 RB/slot × 20 slots = **480** | TS 38.101-1, tabla 5.3.2-1. |
| RE por RB | `REperRB` | 12 subportadoras × 14 símbolos = **168** | TS 38.211. No se descuentan las señales de referencia ni de control. |
| Ronda de despacho | `TTI` | 10 ms (una trama de NR) | Los RB de toda la trama se asignan uno por uno. |
| Potencia de transmisión de la gNB | `Pout` | 43 dBm | Capozzi et al. 2013. |
| Pérdidas por trayectoria | `plm` | `'38901_UMa_NLOS'` | 3GPP TR 38.901 Urban Macro, sin línea de vista. Determinista: sin desvanecimiento por sombra. |
| Ruido | (dentro de los despachadores) | −174 dBm/Hz + 10·log10(BW) | Solo ruido térmico, sin figura de ruido. |
| Factor de interferencia | `fi` | 0.1 (**barrido** en el script extendido) | En cada RB, `I = |N(0, FN)|` dB con `FN = N·fi`. |
| UE activos | `N` | 40 (**barrido**) | Capozzi et al. 2013, Fig. 11. |
| Radio de la celda | `r` | 1000 m (**barrido**) | |
| Tráfico | `buffer` | 0 = buffer lleno | Todos los UE tienen siempre datos, así que solo el despachador decide a quién se atiende. |
| Posición de los usuarios | `rdg` | 2 (artículo); 2 o 1 en el extendido | Solo distancia, en una dimensión. Ver "Geometría" abajo y §3.2. |

**Geometría: modelo de una dimensión.** Cada UE se describe solo por su distancia `d` a la gNB, como si todos estuvieran sobre una línea que sale de la gNB hacia el borde de la celda. No hay coordenadas (x, y) ni ángulo. Esto basta para el modelo actual, porque las pérdidas por trayectoria dependen solo de la distancia y la gNB es omnidireccional. Las dos formas de generar distancias que se usan aquí son uniformes **en distancia**:
- `rdg = 2` (artículo, y extendido sin Monte Carlo): `d = r·linspace(0, 1, N)`, UE equiespaciados de 0 a r. Las posiciones son siempre las mismas.
- `rdg = 1` (extendido con Monte Carlo): `d = r·rand(1, N)`, distancias aleatorias uniformes en [0, r], nuevas en cada corrida.

En ambos casos hay el mismo número de UE en cada tramo de distancia (p. ej. 0–100 m y 900–1000 m). En una celda real de dos dimensiones, el anillo de 900–1000 m tiene 19 veces más área que el círculo de 0–100 m, así que con usuarios repartidos uniformemente en el área habría muchos más UE cerca del borde. Por lo tanto, el modelo de una dimensión **sobrerrepresenta a los UE cercanos a la gNB**: los throughputs tienden a ser optimistas y las diferencias de equidad entre despachadores tienden a ser menores que en una celda real.

> **Nota (trabajo futuro):** se podría pasar a un modelo más realista de dos dimensiones, con UE uniformes en el área de la celda. Basta con generar `d = r·sqrt(rand(1, N))` (equivale a sortear un punto uniforme en el disco y tomar su distancia), lo que requiere agregar una opción de `rdg` en los cuatro despachadores. Un modelo 2D también permitiría más adelante incluir sectores, varias celdas e interferencia entre celdas en función de la posición.

**SNR a lo largo de la celda** (sin interferencia, con el modelo UMa NLOS). Determina el CQI que puede alcanzar cada UE:

| Distancia | 10–25 m | 100 m | 250 m | 500 m | 1000 m | 1500 m | 2000 m |
|---|---|---|---|---|---|---|---|
| SNR (dB) | ~62–68 | 44 | 29 | 17 | 5.3 | −1.5 | −6.4 |

El CQI 15 (el más alto) requiere ≥ 22.7 dB, y por debajo de −6.7 dB el CQI es 0 (no se transmite nada). El término de interferencia reduce estos valores en `FN·√(2/π)` dB en promedio (3.2 dB con N = 40 y fi = 0.1).

**Métricas** (las mismas en ambos scripts):
- **Throughput de la celda** `atp`: bits entregados en total / tiempo simulado (bps).
- **Eficiencia espectral** `Ef = atp / BW` (bps/Hz). Con BW fijo es solo el throughput escalado por una constante, así que ambas curvas tienen siempre la misma forma.
- **Índice de equidad de Jain** sobre el throughput de cada UE: `J = (Σx_i)² / (N·Σx_i²)`. Vale 1 cuando todos los UE reciben el mismo throughput y 1/N cuando un solo UE recibe todo (0.025 con 40 UE).

Cota superior a tener en cuenta: si todos los RB se transmitieran con CQI 15, la celda llevaría 480 × 168 × 5.5547 bits / 10 ms = **44.79 Mbps** (4.48 bps/Hz).

---

## 2. `Caracterizacion.m` (artículo de CITCA)

### 2.1 Qué ejecuta
- **Escenario A (activo):** buffer lleno, 40 UE equiespaciados de 0 a 1000 m (`rdg = 2`), `Tsim = 60` s (6000 tramas). Cada despachador se corre una vez con `rng(1)`, así que los cuatro ven las mismas posiciones y la misma semilla.
- **Escenario B (comentado):** tráfico por paquetes (`buffer = 3`, paquetes ~N(50 kbit, 10 kbit), los UE que terminan se reemplazan), usado para el retardo contra la distancia. Las Figs. 2–5 también están comentadas para que la corrida de 60 s no se alargue, porque necesitan las matrices de asignación por RB.
- Los archivos de salida llevan el tiempo simulado en el nombre (`_60s`, `_1s`), para que corridas de distinta duración no se sobrescriban.

| Parámetro | Variable | Valor |
|---|---|---|
| Semilla | `seed` | 1 |
| Tiempo simulado | `Tsim` | 60 s (`framesA = 6000`) |
| Tamaño de paquete (solo B) | `Pkg` | 50 kbit. Solo ilustrativo, no corresponde a una clase de servicio. |

### 2.2 Salidas (`results/citca/`)
| Archivo | Contenido |
|---|---|
| `fig_tp_distancia_60s.pdf/.png` | Fig. 1: throughput de cada UE contra su distancia a la gNB. |
| `metricas_60s.csv` | Throughput (Mbps), eficiencia espectral, índice de Jain y tiempo de ejecución de cada despachador. |
| `caracterizacion_60s.mat` | Parámetros (`param`), métricas (`metA`) y datos por UE (`infoA`: distancia, bits, throughput, RB). |
| `*_1s.*` | Lo mismo, de una corrida de 1 s. |
| `metricas.csv` y `fig_*` sin sufijo | De una corrida anterior de 1 s con el escenario B y las Figs. 2–5 activos. El script actual no los regenera, así que hay que volver a correrlo antes de citarlos. |

### 2.3 Resultados (`metricas_60s.csv`)

| Despachador | Throughput (Mbps) | Ef (bps/Hz) | Jain | Throughput por UE |
|---|---|---|---|---|
| RR | 26.43 | 2.64 | 0.766 | 152 kbps (borde) a 1.12 Mbps (centro) |
| BCQI | 44.79 | 4.48 | 0.028 | 37 de 40 UE reciben **0 bits** |
| BET | 17.24 | 1.72 | 1.000 | 431 kbps para todos los UE |
| PF | 30.27 | 3.03 | 0.834 | 239 kbps (borde) a 1.13 Mbps (centro) |

La corrida de 1 s da los mismos valores con diferencias menores a 1.5 %, así que 1 s basta para que las métricas con buffer lleno se estabilicen. El script extendido se apoya en esto.

### 2.4 Cómo interpretarlos

- **BCQI alcanza la cota superior y nada más.** 44.79 Mbps es exactamente el techo de CQI 15: todos los RB van al UE más cercano a la gNB (ordena por SNR, y ese UE siempre está por encima de 22.7 dB). Su índice de Jain de 0.028 está casi en el mínimo 1/N (0.025). Es la esquina extrema de "solo eficiencia" del compromiso.
- **BET es la esquina opuesta.** Todos los UE reciben el mismo throughput (Jain = 1), pero los UE del borde necesitan muchos más RB por bit, así que el throughput de la celda es el más bajo.
- **RR es equitativo en RB, no en throughput.** Todos los UE reciben el mismo número de RB, pero un UE del centro lleva ~7 veces más bits por RB que uno del borde. Por eso Jain = 0.77 y no 1. RR ignora el canal, así que no aprovecha la variación de un RB a otro.
- **En este escenario PF supera a RR en ambas métricas** (+14.5 % de throughput, +0.07 en Jain). Atiende a cada UE en los RB donde su canal es relativamente bueno (menor interferencia), lo que aumenta los bits por RB para todos, y los UE del borde son los que más ganan (239 contra 152 kbps).
- **Fig. 1 (escala logarítmica):** una línea plana significa el mismo throughput a cualquier distancia (BET). Una línea descendente significa que los UE lejanos reciben menos. La curva de BCQI desaparece después de ~50 m porque los UE con throughput 0 no se pueden dibujar en un eje logarítmico, no porque falten datos.

---

## 3. `Caracterizacion_extendida.m` (análisis de sensibilidad)

### 3.1 Qué responde
En lugar de comparar los despachadores en un solo punto de operación, caracteriza cómo se mueve el **compromiso entre throughput y equidad** al cambiar las condiciones de la red, y si **PF mantiene su ventaja sobre RR** en todas las condiciones o la pierde en alguna.

### 3.2 Modos de corrida: con o sin Monte Carlo

El script tiene dos modos. Se elige con **una sola variable, `rdg`**, al inicio del script:

| | `rdg = 2`: sin Monte Carlo (valor por defecto) | `rdg = 1`: Monte Carlo |
|---|---|---|
| Posición de los UE | Equiespaciados de 0 a r (`d = r·linspace(0, 1, N)`), como en el artículo | Aleatorias uniformes en [0, r] (`d = r·rand(1, N)`), nuevas en cada corrida |
| Corridas por condición | 1 (semilla `rng(seedBase + 1)` = `rng(1)`) | `R_MC` = 30 (semillas `rng(1)` … `rng(30)`) |
| Resultado por condición | El valor de esa corrida | Media de las 30 corridas ± IC del 95 % |
| Barras de error en las figuras | No | Sí |
| Clasificación PF contra RR | Solo por el signo de la diferencia, marcada `(sin IC)` | Por significancia estadística (IC que excluye el 0) |
| Sufijo de los archivos | `_equi_1s` | `_MC_R30_1s` |
| Tiempo de corrida (medido) | 2.3 min | 47 min |

**Por qué cada modo usa su propia forma de colocar a los UE.** Con los UE equiespaciados solo existe una celda posible. Repetir la corrida solo cambiaría la interferencia, que ya se promedia dentro de cada corrida (§3.3), así que todas las repeticiones darían casi el mismo número. Por eso ese modo hace una sola corrida. El Monte Carlo solo tiene sentido si algo que **no** se promedia dentro de una corrida cambia entre corridas, y aquí eso es la posición de los usuarios. Por eso el Monte Carlo usa posiciones aleatorias.

**Cuál usar.** El modo sin Monte Carlo es rápido, se puede comparar directamente con el artículo y sirve para ver tendencias. Su condición base (N = 40, r = 1000 m, fi = 0.1) es exactamente la misma llamada con la misma semilla que la corrida de 1 s del artículo, así que debe reproducir `results/citca/metricas_1s.csv`. Su limitación es que los resultados corresponden a **una** distribución particular de los usuarios, y no se puede decir si una diferencia pequeña entre despachadores es real. El Monte Carlo responde a eso, a cambio de tiempo de cómputo. La idea es revisar primero los resultados sin Monte Carlo y decidir después si vale la pena correr el Monte Carlo.

**Otros parámetros** (iguales en ambos modos):

| Parámetro | Variable | Valor | Significado |
|---|---|---|---|
| Tiempo simulado por corrida | `Tsim` | 1 s (100 tramas) | Ver §2.3. |
| Corridas de Monte Carlo | `R_MC` | 30 | Solo con `rdg = 1`. Ver §3.3. |
| Nivel de confianza | `ICnivel` | 0.95 | Solo con `rdg = 1`. |
| Semilla base | `seedBase` | 0 | La corrida *k* usa `rng(seedBase + k)`. |
| Reusar corridas | `reusarMat` | `false` | Con `true` no simula: carga las corridas de `sensibilidad<sufijo>.mat` (verifica que los parámetros coincidan) y solo recalcula estadísticas, CSV y figuras. Sirve para cambiar una figura sin repetir la simulación, o si MATLAB falla después de simular (el `.mat` se guarda al terminar cada barrido). |

**Barridos** (un parámetro a la vez; los otros dos se quedan en el valor base N = 40, r = 1000 m, fi = 0.1):

| Barrido | Variable | Valores |
|---|---|---|
| UE activos | `N` | 10, 20, 40, 60, 80, 100 |
| Radio de la celda | `r` | 250, 500, 750, 1000, 1250, 1500 m |
| Factor de interferencia | `fi` | 0, 0.05, 0.1, 0.15, 0.2, 0.3 |

**Límites de los rangos:** el radio máximo es 1500 m y el fi máximo es 0.3. Más allá, muchos UE quedan por debajo de −6.7 dB (CQI 0) y no reciben nada. BET les seguiría dando RB (su métrica 1/R_i es infinita mientras R_i = 0), lo que mide un hueco de cobertura y no al despachador. Los CSV reportan el porcentaje de RB que no llevaron bits para poder revisarlo (§3.4).

**Tiempo de ejecución:** PF domina (evalúa el CQI de cada UE en cada RB). Los tiempos de la tabla son estimaciones a partir de las corridas del artículo, todavía no medidas a tamaño completo. La consola muestra el avance y el tiempo restante después de cada condición, y el `.mat` se guarda al terminar cada barrido, así que una interrupción pierde como máximo un barrido.

### 3.3 El Monte Carlo (`rdg = 1`)

**Qué es.** Cada corrida es aleatoria en dos cosas: dónde quedan los UE (se sortea una vez al inicio) y la interferencia en cada RB (se sortea continuamente). Por eso el resultado de una corrida, por ejemplo el throughput de PF, es una **variable aleatoria**: con otra semilla sale otro número. Lo que interesa es su **valor esperado**, es decir, cómo se comporta PF en promedio en una celda con 40 usuarios y 1000 m de radio, no en una distribución particular de los usuarios. No hay una fórmula cerrada para ese valor, así que se estima por Monte Carlo:

1. Se corre la simulación R veces, cada una con una semilla distinta (`rng(seedBase + k)`, k = 1…R). Cada corrida es una muestra independiente.
2. La **media muestral** de las R corridas es la estimación del valor esperado.
3. La dispersión entre corridas (desviación estándar muestral s) da el **intervalo de confianza**:

   x̄ ± t(0.975, R−1) · s / √R

   Se usa la t de Student y no la normal porque s se estima con las mismas corridas. Con R = 30, t = 2.045 (la normal daría 1.96). El cuantil t se calcula con `betaincinv` porque el Statistics Toolbox no está instalado.

El experimento completo son 18 condiciones × 30 corridas × 4 despachadores = 2,160 simulaciones.

**Dos tipos de promedio.** Hay que distinguir:
- **Dentro de una corrida**, las métricas ya son promedios en el tiempo por definición (bits totales / tiempo simulado), igual que en el artículo. En una corrida de 1 s se sortea la interferencia de cada UE en cada uno de los 48,000 RB, así que su efecto se promedia y casi no cambia de una corrida a otra.
- **Entre corridas** se promedia lo que una sola corrida no puede capturar: la posición de los usuarios, que queda fija durante toda la corrida. Una corrida responde "¿cómo le va a PF en *esta* celda en particular?", y otra distribución (p. ej. con varios UE juntos en el borde) da una respuesta bastante distinta.

Las corridas independientes sirven para:
- estimar el desempeño **esperado** de cada despachador ante cualquier distribución de usuarios, no ante una en particular;
- medir qué tan precisa es esa estimación (el IC), y
- saber si una diferencia entre despachadores (p. ej. PF − RR) es real o solo se debe a cómo cayeron los usuarios.

**Números aleatorios comunes.** Dentro de la corrida *k*, los cuatro despachadores (y todos los valores del barrido de r) usan la misma semilla, así que ven la misma distribución de usuarios. Así, la diferencia PF − RR se puede medir corrida por corrida (comparación pareada), lo que elimina la variación debida a las posiciones y da IC mucho más angostos para la diferencia que para cada despachador por separado (§3.5, Fig. 5).

**Por qué R = 30.** Es un punto de partida convencional, no un número derivado de los datos. Viene de una regla práctica: a partir de unas 30 muestras, la media muestral se aproxima bien a una distribución normal (teorema central del límite), y los intervalos con la t son confiables aunque los resultados individuales no sean normales. El semiancho del IC se reduce como 1/√R, así que la ganancia disminuye rápido mientras el costo crece linealmente. En múltiplos de la desviación estándar entre corridas s:

| R | t | Semiancho del IC | Tiempo aprox. |
|---|---|---|---|
| 10 | 2.262 | 0.72·s | 16 min |
| 20 | 2.093 | 0.47·s | 32 min |
| **30** | 2.045 | **0.37·s** | **47 min (medido)** |
| 50 | 2.010 | 0.28·s | 1.3 h |
| 100 | 1.984 | 0.20·s | 2.6 h |

- **Menos corridas (~10):** los IC salen casi el doble de anchos y la aproximación normal es menos segura, sobre todo para Jain, que está acotado en 1 y cuya distribución se carga hacia ese límite para BET y PF.
- **Más corridas:** reducir el IC a la mitad requiere 4 veces más corridas (120 en vez de 30). Solo vale la pena si con 30 los IC son demasiado anchos para distinguir a los despachadores.

**Cómo justificar R en la tesis.** Lo que importa es que los IC sean **angostos comparados con las diferencias que se quieren detectar**. Después de correr con R = 30 hay que revisar los semianchos, sobre todo los de PF − RR en `comparacion_PF_RR_*.csv`. Si un IC cruza el 0 solo porque es ancho (la diferencia media parece grande pero el IC es todavía mayor), conviene aumentar R. Si ya son angostos, 30 basta, y se puede afirmar con los números. Otra opción es elegir R de antemano para una precisión E deseada: con una corrida piloto que dé s, R ≈ (t·s/E)². En la corrida con R = 30 (`results/caracterizacion_extendida/resultados_MC_R30_1s.md`), cada diferencia PF − RR distinta de 0 es entre 6 y 53 veces el semiancho de su IC en throughput, y entre 5 y 40 veces en Jain, así que 30 corridas bastan para este análisis. El método (número de corridas, IC con la t) necesita una referencia de análisis de salida de simulaciones en la tesis: [CITA REQUERIDA].

### 3.4 Salidas (`results/caracterizacion_extendida/`, sufijo `_equi_1s` o `_MC_R30_1s`)

| Archivo | Contenido |
|---|---|
| `metricas_N_*.csv`, `metricas_r_*.csv`, `metricas_fi_*.csv` | Una fila por (valor, despachador): media y semiancho del IC del throughput (Mbps), Ef (bps/Hz) y Jain. También dos diagnósticos: `RB_sin_bits_pct` (% de RB asignados a un UE con CQI 0, es decir, desperdiciados) y `UE_sin_bits_pct` (% de UE que no recibieron nada en toda la corrida). |
| `comparacion_PF_RR_*.csv` | Por condición: diferencia media PF − RR en throughput (Mbps, y % sobre RR) y en Jain, cada una con su IC, más la clasificación de §3.6. También se imprime en la consola. |

Sin Monte Carlo, la "media" es el valor de la única corrida y las columnas de IC (`*_IC`) quedan en `NaN`. El `.mat` tiene la misma estructura, con una sola corrida (`k = 1`).
| `fig_metricas_{N,r,fi}_*.pdf/.png` | Figs. 1–3: métricas contra cada parámetro barrido. |
| `fig_compromiso_*.pdf/.png` | Fig. 4: plano throughput–equidad. |
| `fig_dif_PF_RR_*.pdf/.png` | Fig. 5: diferencias pareadas PF − RR. |
| `sensibilidad_*.mat` | Todo: `param`, `sweeps` y `res(s)` con cada corrida individual (`res(s).T(v,k,a)` = throughput del barrido *s*, valor *v*, corrida *k*, despachador *a*), las medias (`Tm`, `Jm`, `Efm`), los semianchos de los IC (`Th`, `Jh`, `Efh`) y la tabla de comparación `Tc`. |

### 3.5 Cómo leer las figuras

Cada figura indica en su subtítulo los parámetros fijos y el modo (corrida única o Monte Carlo con su número de corridas). En Monte Carlo, las barras de error son el IC del 95 % de la media, no la dispersión de las corridas individuales. Sin Monte Carlo no hay barras de error, y todo lo que se diga abajo sobre IC no aplica: las curvas muestran una sola distribución de los usuarios.

**Figs. 1–3, métricas contra un parámetro.**
- (a) Throughput de la celda (eje izquierdo) y eficiencia espectral (eje derecho, la misma curva escalada por 1/BW). (b) Índice de Jain.
- Hay que leer la *pendiente* de cada curva: qué tan sensible es cada despachador a esa condición. Dos despachadores cuyos IC no se traslapan en un valor difieren significativamente ahí. Que los IC se traslapen no demuestra por sí solo que sean iguales; para PF contra RR hay que usar la Fig. 5.
- Patrones esperados: el throughput de BCQI se mantiene cerca del techo de 44.79 Mbps mientras quede un UE con CQI 15, y su índice de Jain se mantiene cerca de 1/N. El índice de Jain de BET se mantiene en ~1 mientras su throughput es el que más cae cuando las condiciones empeoran.
- Un IC sobre Jain puede pasar de 1 porque es un intervalo simétrico alrededor de una media cercana a 1. El eje se recorta en 1.05.

**Fig. 4, plano throughput–equidad** (x = Jain, y = throughput).
- Cada curva es un despachador mientras el parámetro recorre su rango. El marcador grande con borde negro es el primer valor (N = 10, r = 250 m, fi = 0) e indica el sentido.
- **Arriba y a la derecha es mejor en ambas métricas.** Un despachador cuya curva completa queda arriba y a la derecha de la de otro lo domina en todas las condiciones de ese barrido.
- Los cuatro despachadores forman una frontera entre eficiencia y equidad: BCQI arriba a la izquierda, BET en el borde derecho, RR y PF en medio. Hay que observar cómo cambia la *distancia entre PF y RR* a lo largo de la curva y si las curvas se cruzan.
- Las barras de error horizontales son el IC de Jain y las verticales el IC del throughput.

**Fig. 5, diferencia pareada PF − RR** (fila superior throughput, fila inferior Jain; una columna por barrido).
- En Monte Carlo, cada punto es la media sobre las 30 corridas de (PF − RR) *en la misma corrida*. El pareo elimina la variación entre corridas debida a las posiciones de los usuarios, así que estos IC son mucho más angostos que la separación entre las curvas de las Figs. 1–3. Sin Monte Carlo, cada punto es la diferencia en la única corrida.
- **Arriba de la línea punteada en 0, PF es mejor. Si la barra de error cruza el 0, la diferencia no es estadísticamente significativa.** Así se responde "bajo qué condiciones PF deja de ser la alternativa más favorable". Sin Monte Carlo solo se puede leer el signo, no la significancia.

### 3.6 Clasificación en `comparacion_PF_RR_*.csv`

En Monte Carlo, una diferencia se considera significativa cuando su IC excluye el 0:

| Throughput PF − RR | Jain PF − RR | `Clasificacion` |
|---|---|---|
| > 0 | > 0 o n.s. | `PF favorable` |
| n.s. | > 0 | `PF favorable` |
| > 0 | < 0 | `Compromiso: PF mas throughput, menos equidad` |
| < 0 | > 0 | `Compromiso: PF menos throughput, mas equidad` |
| n.s. | n.s. | `Sin diferencia significativa` |
| < 0 | < 0 o n.s. | `RR favorable` |
| n.s. | < 0 | `RR favorable` |

(n.s. = no significativa.) El par que se compara se define con `iA`/`iB` al inicio del script, así que PF se puede comparar contra BET o BCQI cambiando esos dos nombres.

Sin Monte Carlo no hay IC, así que la misma tabla se aplica solo con el signo de cada diferencia ("n.s." pasa a ser "exactamente 0"). La etiqueta termina en `(sin IC)`, y en lugar de `Sin diferencia significativa` dice `Sin diferencia (sin IC)`. Esa clasificación describe una sola distribución de los usuarios y no permite afirmar que una diferencia pequeña sea real.

### 3.7 Puntos a considerar al interpretar

1. **La ventaja de PF sobre RR viene de la variación de un RB a otro, y en este modelo esa variación es solo el término de interferencia.** El canal no tiene desvanecimiento rápido, así que con `fi = 0` todos los RB tienen la misma SNR para un UE dado. PF no tiene nada que aprovechar y reparte los RB en partes iguales, como RR. Con fi = 0, PF − RR = 0 exacto en ambos modos (en las 30 corridas del Monte Carlo). Al crecer fi crece la variación, y con ella el margen de PF para elegir buenos RB. Por lo tanto, parte de la tendencia en el barrido de fi está incorporada en el modelo, y la tesis debe decirlo.
2. **El barrido de N también cambia la interferencia.** `FN = N·fi`, así que pasar de 10 a 100 UE multiplica por 10 la dispersión de la interferencia. Las curvas contra N mezclan dos efectos: más usuarios compitiendo (más diversidad multiusuario) y una SNR peor para todos los usuarios.
3. **Los resultados son relativos al modelo.** No hay sombra, desvanecimiento rápido, figura de ruido ni interferencia real entre celdas. Los throughputs absolutos son optimistas. Lo que sostiene el análisis de sensibilidad es el orden *relativo* y las tendencias.
4. **La eficiencia espectral no aporta información adicional al throughput** aquí, porque BW está fijo. Se muestra en el eje derecho para completar, ya que los asesores pidieron las mismas métricas que en el artículo.
5. **Hay que revisar los diagnósticos antes de explicar una caída de BET.** Si `RB_sin_bits_pct` es alto para BET con r o fi grandes, la caída se debe a UE sin cobertura que absorben RB, no a la regla de equidad en sí.
6. **Resultados de ambos modos** (25 nov 2026, `Tsim = 1` s) en `results/caracterizacion_extendida/`, cada uno explicado en su `.md`: `resultados_equi_1s.md` y `resultados_MC_R30_1s.md`.
7. **Empates en BCQI.** Con posiciones aleatorias y fi = 0, dos UE a menos de 10 m de la gNB (distancia mínima de UMa) tienen exactamente la misma SNR. `BCQI_function.m` asignaba el RB a ambos y fallaba; ahora atiende a uno al azar, igual que BET_FAST y PF_FAST. Sin empates (todas las corridas anteriores) el resultado no cambia.

---

## 4. Cómo ejecutarlo

En MATLAB (solo MATLAB base, no se requieren toolboxes):

```matlab
cd matlab
Caracterizacion            % artículo: ~6.5 min con Tsim = 60 s
Caracterizacion_extendida  % análisis de sensibilidad (modo según rdg)
```

Para elegir el modo del análisis de sensibilidad, cambiar `rdg` al inicio de `Caracterizacion_extendida.m`:
- `rdg = 2` (por defecto): sin Monte Carlo, UE equiespaciados, una corrida por condición. 2.3 min.
- `rdg = 1`: Monte Carlo, distancias aleatorias, `R_MC` corridas por condición. 47 min con `R_MC = 30`.

Con `reusarMat = true` se regeneran estadísticas, CSV y figuras desde el `.mat` en unos segundos, sin simular.

Para una revisión rápida, fijar temporalmente `Tsim = 0.03` (y `R_MC = 2` en Monte Carlo); tarda unos 20 s. Los archivos de salida llevan el modo, `R` y `Tsim` en el nombre, así que una corrida de prueba no sobrescribe los resultados completos, y los resultados de los dos modos pueden convivir en la misma carpeta.
