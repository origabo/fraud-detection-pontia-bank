# Detección de fraude en transacciones bancarias · Proyecto Júpiter

**Fraud detection on 6.3M bank transactions** · MySQL · Python · scikit-learn · TensorFlow/Keras · Power BI · Generative AI

Trabajo final del Máster en Data Analytics & Data Science (pontIA). Pontia Bank S.L. es una empresa ficticia del caso de uso académico.

## Problema
El banco guarda sus transacciones en ficheros JSON sin analizarlas, revisa el fraude a mano y solo dispone de una alarma para transferencias de más de 200.000 €.

## Solución
1. Modelo relacional en MySQL y carga de los datos.
2. 15 KPIs de negocio en SQL.
3. EDA, reglas de negocio y calidad del dato en Python.
4. Modelos de Machine Learning y Deep Learning para detectar fraude.
5. Prueba de concepto de IA generativa: generador de consultas SQL.
6. Dashboard en Power BI.

## Mi contribución (Oriol Garcia)
- Resolución de KPIs en SQL.
- Modelos propios: regresión logística (SMOTE) y red neuronal MLP-Dual.
- Dashboard en Power BI.
- [CONFIRMAR: participación en EDA, tabla comparativa y guía de estilo]

Equipo: [CONFIRMAR permiso] Alexandra Aranguren y Juan Pablo Hernández.

## Resultados
> PENDIENTE. No publicar cifras hasta corregir la asignación de etiquetas de fraude y reentrenar.

| Modelo | Autoría | Recall | Precision | ROC-AUC | PR-AUC |
|---|---|---|---|---|---|
| | | | | | |

## Control de calidad: etiquetas desalineadas
[COMPLETAR tras la corrección: cómo se detectó, causa, solución y comparación antes/después.]

## Limitaciones
- Detección a posteriori: usa balances posteriores a la transacción.
- Datos de un solo mes.

## Estructura
```
sql/           creación de la base de datos y KPIs
notebooks/     eda/ · modelos/ · ia_generativa/
dashboard/     capturas y medidas DAX
docs/          esquema relacional y resumen del proyecto
data/          descripción de los datos (sin datos)
```

## Cómo reproducirlo
[COMPLETAR: versión de Python, requirements.txt, orden de ejecución]
