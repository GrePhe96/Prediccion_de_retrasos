# Metodología del modelo

Correspondencia entre el plan de tesis y la implementación computacional de PRANA.

## 1. Diseño del estudio

| Elemento | Definición |
|---|---|
| Enfoque | Cuantitativo |
| Tipo | Aplicada |
| Alcance | Predictivo |
| Diseño | No experimental, longitudinal, retrospectivo |
| Unidad de análisis | Proyecto de construcción pública de Ayacucho |
| Muestreo | No probabilístico, intencional, por disponibilidad y consistencia de registros |
| Técnica | Análisis documental mediante ficha estructurada de extracción (Anexo 1) |

## 2. Variables

**Variable objetivo.** Porcentaje de retraso del proyecto, entendido como la desviación negativa respecto del cronograma contractual o del avance programado.

**Variables predictoras.** Factores de desempeño observados antes de la materialización del retraso:

| Dimensión | Indicadores típicos |
|---|---|
| Programación | avance programado, avance ejecutado, días transcurridos, plazo contractual |
| Recursos | disponibilidad de materiales, rendimiento de cuadrillas, frentes de trabajo |
| Económica | monto contractual, valorización programada y ejecutada, ejecución financiera |
| Administrativa-contractual | ampliaciones de plazo, adicionales de obra, suspensiones, modalidad de contratación |
| Contexto | tipo de infraestructura, provincia, distrito, temporada de ejecución |

> **Regla crítica.** No deben incluirse variables conocidas solo después de ocurrido el retraso. Hacerlo invalida la predicción temprana: el modelo aprendería del desenlace, no de sus señales previas.

## 3. Preprocesamiento

1. **Depuración.** Se descartan las filas sin variable objetivo numérica; se informa cuántas quedaron fuera. Las filas de subtotal o vacías se detectan al leer el archivo.
2. **Codificación de categóricas.** One-hot, con un máximo de 20 niveles por variable ordenados por frecuencia. Las columnas de texto libre con más de 25 valores únicos se excluyen automáticamente para evitar sobreajuste.
3. **Estandarización de numéricas.** `z = (x − μ) / σ`, con μ y σ calculados **solo con el conjunto de entrenamiento**. Los valores faltantes se imputan con la mediana de entrenamiento.
4. **Estandarización del objetivo.** El porcentaje de retraso se transforma con la media y desviación del conjunto de entrenamiento y se desestandariza al predecir, para que la salida se exprese en puntos porcentuales.
5. **Partición.** 70 / 15 / 15 por defecto, estratificada por clase de retraso (con/sin retraso según el umbral). El conjunto de validación controla la parada temprana; el de prueba se reserva para la evaluación final y no interviene en ninguna decisión.

## 4. Arquitectura

Perceptrón multicapa con retropropagación del error del gradiente y optimizador Adam (β₁ = 0.9, β₂ = 0.999, ε = 1e-8).

```
entrada x → [capa oculta 1 · activación] → [capa oculta 2 · activación] → salida lineal → retraso (%)
pérdida   =  MSE(y_est, ŷ) + λ·Σw²
```

- Inicialización de pesos tipo He (ReLU) o Xavier (tanh / sigmoide).
- Activación configurable: ReLU, Tanh o Sigmoide; capa de salida lineal por tratarse de una regresión.
- Regularización L2 configurable (λ).
- Parada temprana con paciencia de 40 épocas y restauración de los mejores pesos según la pérdida de validación.

### Configuraciones recomendadas

| Muestra | Capas ocultas | Épocas | Lote | L2 |
|---|---|---|---|---|
| Pequeña (< 80) | 8 · 0 | 200–400 | 4–8 | 0.001–0.01 |
| Media (80–300) | 12 · 8 | 400–800 | 8–16 | 0.001 |
| Amplia (> 300) | 16 · 12 | 800–1500 | 16–32 | 0.0001–0.001 |

## 5. Umbral de decisión

La red estima una magnitud continua. El umbral la convierte en una alerta binaria y hace explícito qué se considera «retraso». Por defecto 5 %, ajustable entre 0 y 30 %.

Si el costo de un falso negativo supera al de un falso positivo —lo habitual en obra pública—, conviene bajar el umbral hasta alcanzar el recall exigido, aceptando menor precisión. El criterio adoptado debe documentarse: forma parte de la justificación metodológica.

## 6. Métricas

| Métrica | Definición | Lectura |
|---|---|---|
| Accuracy | (TP+TN)/N | referencia general; engañosa con clases desbalanceadas |
| Precisión | TP/(TP+FP) | de los proyectos alertados, cuántos se retrasaron |
| Recall | TP/(TP+FN) | de los retrasados, cuántos fueron detectados — métrica prioritaria |
| F1-score | 2PR/(P+R) | equilibrio cuando hay desbalance |
| AUC-ROC | área bajo la curva TPR vs. FPR | 0.5 = azar; sobre 0.80, buena discriminación |
| MAE | media de \|y − ŷ\| | error en puntos porcentuales |
| RMSE | raíz de la media de (y − ŷ)² | penaliza errores grandes |
| R² | 1 − SS_res/SS_tot | valores negativos: el modelo no supera a la media |

### Costo de los errores

| Resultado | Significado | Consecuencia |
|---|---|---|
| Verdadero positivo | se anticipó el retraso | permite activar medidas preventivas |
| Falso negativo | retraso no detectado | **el error más costoso**: obra sin alerta |
| Falso positivo | alerta sin retraso | trabajo de verificación innecesario |
| Verdadero negativo | cumplimiento confirmado | sin acción |

## 7. Importancia de variables

Se calcula por permutación sobre el conjunto de prueba: se altera aleatoriamente cada variable y se mide el incremento del MAE, promediado en seis repeticiones. Valores altos indican mayor asociación con el retraso y responden al primer objetivo específico del estudio. Es una medida de dependencia del modelo, no de causalidad.

## 8. Reproducibilidad

La ficha del experimento registra arquitectura, entradas codificadas, registros usados, partición, épocas ejecutadas, mejor época, semilla y tiempo de cómputo. La exportación JSON añade la curva de aprendizaje, las métricas y la importancia de variables.

Para cada corrida que se reporte en la tesis, conservar:

1. El archivo Excel original sin editar.
2. El conjunto depurado efectivamente usado.
3. La ficha del experimento en JSON.
4. La partición y la semilla declaradas en el texto.

Advertencia metodológica: cambiar la semilla produce otra partición. Si las métricas varían mucho entre semillas, la muestra es insuficiente para conclusiones estables y así debe informarse.

## 9. Limitaciones declaradas

- Tamaño y calidad de la muestra condicionan la generalización.
- El muestreo intencional introduce sesgo de selección hacia proyectos con información disponible.
- Deriva temporal: cambios normativos o de mercado reducen la vigencia del modelo.
- Variables no observadas (conflictos sociales, capacidad real del contratista, interferencias prediales) pueden explicar parte del error.
- El modelo no establece causalidad ni sustituye el juicio técnico de la supervisión.

## 10. Referencias del marco teórico

- Chollet, F. (2021). *Deep learning with Python* (2.ª ed.). Manning.
- Elhegazy, H., Badra, N., AboulHaggag, S., & Abdel Rashid, I. (2022). Implementation of the neural networks for improving the projects performance of steel structures projects. *Journal of Industrial Integration and Management, 7*(1), 133–152.
- Géron, A. (2022). *Hands-on machine learning with Scikit-Learn, Keras and TensorFlow* (3.ª ed.). O'Reilly.
- Goodfellow, I., Bengio, Y., & Courville, A. (2016). *Deep learning*. MIT Press.
- Han, J., Kamber, M., & Pei, J. (2022). *Data mining: Concepts and techniques* (4.ª ed.). Morgan Kaufmann.
- Obianyo, J. I., Okey, O. E., & Alaneme, G. U. (2023). Application of neural network and neuro-fuzzy models in construction scheduling for duration and cost optimization. *Scientific Reports*.
- Project Management Institute. (2021). *A guide to the project management body of knowledge* (7.ª ed.). PMI.
- Ujong, J. A., Mbadike, E. M., & Alaneme, G. U. (2022). Prediction of cost and duration of building construction using artificial neural network. *Asian Journal of Civil Engineering*.
