# Detección de fraude en transacciones bancarias · Proyecto Júpiter

**Fraud detection on 6.3M bank transactions** · MySQL · SQL · Python · scikit-learn · TensorFlow/Keras · Power BI · Generative AI

Trabajo final del Máster en Data Analytics & Data Science (pontIA). Pontia Bank S.L. es una empresa ficticia del caso de uso académico.

![Esquema relacional](docs/esquema_relacional.png)

📄 [Memoria del proyecto](docs/memoria_proyecto.pdf)

## Problema
El banco guarda sus transacciones en ficheros JSON sin analizarlas, revisa el fraude a mano y solo dispone de una alarma para transferencias de más de 200.000 €.

## Solución
1. Modelo relacional en MySQL y carga de los datos.
2. KPIs de negocio en SQL.
3. Análisis exploratorio y calidad del dato en Python.
4. Modelos de Machine Learning y Deep Learning para detectar fraude.
5. Prueba de concepto de IA generativa: generador de consultas SQL.
6. Dashboard en Power BI.

## Dashboard en Power BI
Datos de septiembre de 2025.

### Resumen ejecutivo
![Resumen ejecutivo](dashboard/img/01_resumen.png)

### Patrones del fraude
![Patrones del fraude](dashboard/img/02_patronesfraude.png)

### Alarma y flujo del dinero
![Alarma y flujo del dinero](dashboard/img/03_flujodinero.png)

### Propuesta de mejora: alarma entrenada
![Propuesta de mejora: alarma entrenada](dashboard/img/04_propuestamejora.png)

## Resultados
Conjunto de test: 1.272.504 transacciones.

| Modelo | Autoría | Tipo | Umbral | Recall | ROC-AUC |
|---|---|---|---|---|---|
| **HistGradientBoosting** (elegido) | Alexandra Aranguren | ML | 0,5 | 0,7375 | 0,8635 |
| MLP simple | Alexandra Aranguren | DL | 0,5 | 0,7473 | 0,8261 |
| MLP dual | Oriol Garcia | DL | 0,5 | 0,3136 | 0,7713 |
| MLP dual (umbral ajustado) | Oriol Garcia | DL | 0,1334 | 0,4117 | 0,7713 |
| LSTM | Juan Pablo Hernández | DL | 0,5 | 0,0682 | 0,7427 |
| SGDClassifier | Juan Pablo Hernández | ML | 0,5 | 0,4683 | 0,6300 |
| Regresión logística | Oriol Garcia | ML | 0,5 | 0,5378 | 0,6220 |

## Mi contribución (Oriol Garcia)
- Resolución de KPIs en SQL.
- Modelos de regresión logística y red neuronal MLP dual.
- Dashboard en Power BI.

Proyecto en equipo con Alexandra Aranguren y [Juan Pablo Hernández](https://github.com/JuanPHer).

## Limitaciones
- Detección a posteriori: usa balances posteriores a la transacción.
- Datos de un solo mes.

## Estructura
```
sql/           creación de la base de datos y KPIs
notebooks/     eda/ · modelos/ · ia_generativa/
dashboard/     capturas del informe de Power BI
docs/          memoria y esquema relacional
data/          descripción de los datos (sin datos)
```

## Reproducción
Dependencias en `requirements.txt`. Los datos no se incluyen; las rutas de los notebooks deben adaptarse.
