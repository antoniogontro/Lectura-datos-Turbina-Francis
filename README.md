# Caracterización de una turbina Francis (MATLAB)

Script de MATLAB que procesa los ensayos de una **turbina Francis** de laboratorio y obtiene:

- las **curvas características** (par, caudal, potencia hidráulica, potencia útil y rendimiento) frente a la velocidad de giro,
- las **curvas H–Q** (altura neta frente a caudal) de los ensayos específicos,
- los **números adimensionales** de la turbina,
- la **velocidad específica** y el **diámetro específico**,
- la **velocidad de embalamiento**, experimental y teórica.

Cada ensayo se lee de un fichero Excel, y los resultados de todos los ficheros se superponen en las mismas figuras.

## Contenido

- [Estructura del proyecto](#estructura-del-proyecto)
- [Datos de entrada](#datos-de-entrada)
- [Uso](#uso)
- [Cálculos realizados](#cálculos-realizados)
- [Resultados](#resultados)
- [Parámetros configurables](#parámetros-configurables)
- [Limitaciones y problemas conocidos](#limitaciones-y-problemas-conocidos)
- [Posibles mejoras](#posibles-mejoras)

## Estructura del proyecto

```
.
├── turbinafrancis.m   # Script principal
├── H_Q_1.xlsx         # Ensayo altura–caudal 1
├── H_Q_2.xlsx         # Ensayo altura–caudal 2
├── pos_1-80.xlsx      # Distribuidor en posición 1, AB-1 = 80 %
├── pos_1-90.xlsx      # Distribuidor en posición 1, AB-1 = 90 %
├── pos_1-100.xlsx     # Distribuidor en posición 1, AB-1 = 100 %
├── pos_2-80.xlsx      # Distribuidor en posición 2, AB-1 = 80 %
├── pos_2-90.xlsx      # Distribuidor en posición 2, AB-1 = 90 %
└── pos_2-100.xlsx     # Distribuidor en posición 2, AB-1 = 100 %
```

El script procesa **todos los ficheros `.xlsx` de la carpeta**. Los nombres `H_Q_1.xlsx` y `H_Q_2.xlsx` están escritos dentro del código para tratarlos de forma distinta al resto.

## Datos de entrada

Cada hoja de cálculo tiene la fecha y la hora del ensayo en la primera fila, la cabecera con los nombres de las 19 columnas en la segunda, y después una fila por punto de medida. Las columnas que usa el script son:

| Col. | Nombre | Contenido | Tratamiento en el script |
|------|--------|-----------|--------------------------|
| 2 | `SC-1(l/min)` | Caudal | L/min → m³/s |
| 3 | `SP-1(bar)` | Presión a la entrada de la turbina | Se multiplica por 101325 (ver [limitaciones](#limitaciones-y-problemas-conocidos)) |
| 4 | `SP-2(bar)` | Presión a la salida de la turbina | Igual que la anterior |
| 6 | `SV-1(rpm)` | Velocidad de giro | rpm → rad/s |
| 8 | `HYDRAULIC(W)` | Potencia hidráulica | Sin cambios |
| 9 | `TORQUE(N/m)` | Par en el eje | Sin cambios |
| 10 | `MECHANICAL POWER(W)` | Potencia mecánica (potencia útil) | Sin cambios |
| 11 | `EFFICIENCY(%)` | Rendimiento | Sin cambios |

Las demás columnas (tiempo, fuerza `SF-1`, `AB-1`, estado de la interfaz y parámetros del control PID) no se utilizan.

Sobre los nombres de los ficheros:

- `pos_X-YY`: `X` es la **posición (apertura) del distribuidor** (1 o 2) e `YY` es el valor de la columna `AB-1(%)` de ese fichero (80, 90 o 100 %), el porcentaje de la velocidad nominal o del caudal al que se hace funcionar la turbina.
- En cada ensayo `pos_*` el distribuidor permanece fijo y se **varía la carga** sobre la turbina, de modo que gira a distintas velocidades. Así se ve cómo cambian el rendimiento y la potencia lejos del punto óptimo.
- `H_Q_1` y `H_Q_2`: ensayos que el script utiliza para dibujar la curva altura–caudal (figura 10).

## Uso

1. Abre MATLAB y sitúa como directorio actual la carpeta del proyecto.
2. Ejecuta el script. No pide ningún dato por teclado:

   ```matlab
   turbinafrancis
   ```

3. Se abren las diez figuras y en la ventana de comandos se imprimen los resultados numéricos.

### Requisitos

- MATLAB con la función `xlsread` (en versiones recientes está marcada como no recomendada, pero sigue funcionando).

## Cálculos realizados

Con ρ la densidad, g la gravedad, D la longitud característica del rodete, Δz la diferencia de cotas entre las tomas de presión, Ω la velocidad de giro (rad/s), Q el caudal y Γ el par:

### Altura neta

```
Hn = (p_entrada − p_salida) / (ρ·g) + Δz
```

### Ajustes polinómicos

Se ajustan con `polyfit` los puntos de cada ensayo:

| Curva | Grado | Ficheros |
|-------|-------|----------|
| Par Γ(Ω) | 1 | `pos_*` |
| Caudal Q(Ω) | 1 | `pos_*` |
| Potencia hidráulica W<sub>h</sub>(Ω) | 1 | `pos_*` |
| Potencia útil W<sub>u</sub>(Ω) | 2 | `pos_*` |
| Rendimiento η(Ω) | 2 | `pos_*` |
| Altura neta Hn(Q) | 2 | `H_Q_*` |

### Números adimensionales

Tal como están escritos en el código:

| Número | Expresión |
|--------|-----------|
| Π<sub>Ω</sub> | `Ω·D / √(g·Hn)` |
| Π<sub>Γ</sub> | `Γ / (Hn·ρ·g·D³)` |
| Π<sub>Wu</sub> | `W_u / (ρ·D²·(g·Hn)^(3/4))` |
| Π<sub>Wh</sub> | `W_h / (ρ·D²·(g·Hn)^(3/4))` |
| Π<sub>η</sub> | `W_u / W_h · 100` |

### Punto de rendimiento máximo, velocidad específica y diámetro específico

El punto óptimo de cada ensayo es la fila de mayor rendimiento medido (`Ω_opt`, `Q_opt`, `H_opt`). A partir de él:

```
Ω_s = Ω_opt · √Q_opt / (g·H_opt)^(3/4)       (velocidad específica)
D_s = D · (g·H_opt)^(1/4) / √Q_opt           (diámetro específico)
```

### Velocidad de embalamiento

- **Experimental:** la mayor velocidad de giro medida en el ensayo.
- **Teórica:** `Ω_emb = Ω_opt · (3/2 + Ω_s/4)`.

## Resultados

### Figuras

Las figuras 1 a 9 reúnen los ficheros `pos_*`, con puntos medidos (marcadores) y ajuste (línea azul). La figura 10 reúne los ficheros `H_Q_*`.

| Figura | Contenido |
|--------|-----------|
| 1 | Par frente a velocidad de giro |
| 2 | Caudal frente a velocidad de giro |
| 3 | Potencia útil frente a velocidad de giro |
| 4 | Potencia hidráulica frente a velocidad de giro |
| 5 | Rendimiento frente a velocidad de giro |
| 6 | Π<sub>Γ</sub> frente a Π<sub>Ω</sub> |
| 7 | Π<sub>Wu</sub> frente a Π<sub>Ω</sub> |
| 8 | Π<sub>Wh</sub> frente a Π<sub>Ω</sub> |
| 9 | Rendimiento frente a Π<sub>Ω</sub> |
| 10 | Altura neta frente a caudal (ajuste cuadrático) |

### Salida por consola

Se imprimen cuatro listados con **un valor por fichero**, en el orden en que MATLAB devuelve los ficheros de la carpeta (alfabético):

1. Velocidad específica
2. Diámetro específico
3. Velocidad de embalamiento experimental
4. Velocidad de embalamiento teórica

Con los ficheros de este proyecto el orden es `H_Q_1`, `H_Q_2`, `pos_1-100`, `pos_1-80`, `pos_1-90`, `pos_2-100`, `pos_2-80`, `pos_2-90`.

## Parámetros configurables

Se modifican al principio de `turbinafrancis.m`:

| Variable | Valor | Significado |
|----------|-------|-------------|
| `rho` | 1000 kg/m³ | Densidad del agua |
| `g` | 9.8 m/s² | Aceleración de la gravedad |
| `D` | 0.05 m | Longitud característica del rodete |
| `dz` | 0.2 m | Diferencia de cotas entre las tomas de presión |
