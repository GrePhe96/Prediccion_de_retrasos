# PRANA

**Plataforma de predicción temprana de retrasos en proyectos de construcción pública mediante redes neuronales artificiales.**

Implementación operativa del modelo planteado en la tesis *«Modelo predictivo con redes neuronales artificiales para identificar tempranamente retrasos en proyectos de construcción pública en Ayacucho, 2026»* — Universidad Nacional de San Cristóbal de Huamanga, Escuela de Posgrado, Maestría en Ingeniería Civil con mención en Construcción.

![Panel de control](assets/panel.png)

`HTML · CSS · JavaScript` · sin dependencias · sin backend · los datos no salen del navegador

---

## Qué resuelve

En la ejecución de obra pública los retrasos se detectan cuando ya ocurrieron: el control se apoya en cronogramas valorizados, informes de avance y cuadernos de obra, instrumentos descriptivos y reactivos. PRANA invierte esa lógica. Con el historial de proyectos ejecutados aprende la relación entre los factores de desempeño y el porcentaje de retraso, y estima el retraso esperado de una obra nueva antes de que se materialice.

El recorrido completo —carga de datos, verificación, entrenamiento, evaluación y predicción— ocurre en una sola página, sin instalar nada y sin enviar expedientes a servidores externos.

## Módulos

| Módulo | Función |
|---|---|
| **01 · Panel** | Regla de retraso con las observaciones históricas, métricas de la base y avance del protocolo en cuatro pasos |
| **02 · Datos** | Carga de `.xlsx` / `.csv` por arrastre, examen o pegado; detección automática de columnas; selección de variable objetivo y variables de entrada; control de integridad y vista previa |
| **03 · Entrenamiento** | Arquitectura configurable, partición estratificada train/validación/prueba, Adam, regularización L2, parada temprana, curva de aprendizaje en vivo, matriz de confusión, ROC e importancia de variables por permutación |
| **04 · Predicción** | Formulario generado desde el modelo, retraso estimado con intervalo de referencia, nivel de riesgo, casos históricos comparables y predicción masiva por lote con exportación CSV |
| **05 · Manual** | Diez capítulos integrados: formato del archivo, protocolo paso a paso, hiperparámetros, lectura de métricas, límites y ética, preguntas frecuentes y glosario |
| **06 · Modelo y método** | Correspondencia con el plan de tesis, flujo computacional, ficha metodológica, reporte imprimible y exportación de la sesión |

![Entrenamiento y evaluación](assets/entrenamiento.png)

## El modelo

Perceptrón multicapa entrenado por retropropagación del error con optimizador Adam.

- **Categóricas** → codificación one-hot (máximo 20 niveles por variable).
- **Numéricas** → estandarización con media y desviación calculadas **solo en el conjunto de entrenamiento**, para no filtrar información.
- **Objetivo** → el porcentaje de retraso se estandariza durante el entrenamiento y se desestandariza al predecir, de modo que la salida se exprese en puntos porcentuales.
- **Salida** → magnitud continua (regresión) que el **umbral de decisión** convierte en la clasificación binaria «con retraso / sin retraso». Cambiar el umbral recalcula todas las métricas sin reentrenar.

La evaluación se realiza siempre sobre el conjunto de prueba, que no participa del entrenamiento ni de la parada temprana. Se reportan accuracy, precisión, recall, F1-score, AUC-ROC, matriz de confusión, MAE, RMSE y R². El detalle metodológico está en [`docs/METODOLOGIA.md`](docs/METODOLOGIA.md).

![Predicción](assets/prediccion.png)

## Inicio rápido

### 1. Usar la plataforma

Abra `index.html` en cualquier navegador moderno. No requiere servidor ni conexión a internet.

```bash
git clone https://github.com/<usuario>/prana.git
cd prana
open index.html          # macOS
xdg-open index.html      # Linux
start index.html         # Windows
```

### 2. Publicarla como sitio web

El repositorio incluye un flujo de GitHub Actions que publica la plataforma en GitHub Pages con cada push a `main`.

1. Suba el repositorio (ver más abajo).
2. En **Settings → Pages**, elija *Source: GitHub Actions* si aún no está activo.
3. La plataforma quedará en `https://<usuario>.github.io/prana/`.

Como es un archivo único y autocontenido, también puede alojarse en cualquier servidor estático o abrirse desde una memoria USB en campo.

### 3. Publicar en GitHub

```bash
cd prana
./publicar.sh <usuario>/<repositorio>
```

El script inicializa el repositorio, crea el primer commit y hace el push. Requiere `git` configurado y credenciales de GitHub activas (`gh auth login` o token personal).

## Los datos

La base se organiza como una tabla con una fila por proyecto. Cinco columnas mínimas:

| Columna | Tipo | Uso |
|---|---|---|
| `PROYECTO DE INVERSIÓN` | texto | denominación oficial del proyecto |
| `TIPO DE INFRAESTRUCTURA` | categórico | variable de entrada |
| `FACTOR DE DESEMPEÑO` | categórico | variable de entrada |
| `ACTIVIDAD` | categórico | variable de entrada |
| `% DE RETRASO` | numérico | **variable objetivo** |

Opcionales: `N°`, `CUI` (identificadores). Se admiten columnas adicionales —monto, plazo, avance programado y ejecutado, ampliaciones de plazo, provincia— que la plataforma detecta e incorpora como entradas.

- Plantilla lista para usar: [`data/plantilla_prana_datos.xlsx`](data/plantilla_prana_datos.xlsx), con hojas de *Diccionario de datos*, *Estructura ampliada* e *Instrucciones*.
- Los 12 proyectos de referencia del estudio: [`data/proyectos_referencia.csv`](data/proyectos_referencia.csv).
- Especificación completa de columnas y reglas de consistencia: [`docs/FORMATO-DATOS.md`](docs/FORMATO-DATOS.md).

> **Sobre la muestra.** La plataforma parte con los 12 proyectos de referencia del estudio. Con ese volumen el modelo es inestable y sirve solo para verificar el procedimiento. El botón *Base de demostración* genera 240 casos **sintéticos**, útiles para mostrar el funcionamiento; nunca deben presentarse como evidencia empírica.

## Estructura del repositorio

```
prana/
├── index.html                      plataforma completa (autocontenida)
├── assets/                         capturas para la documentación
├── data/
│   ├── plantilla_prana_datos.xlsx  plantilla de carga con diccionario
│   └── proyectos_referencia.csv    los 12 proyectos del estudio
├── docs/
│   ├── METODOLOGIA.md              modelo, preprocesamiento y métricas
│   └── FORMATO-DATOS.md            especificación del archivo de datos
├── .github/workflows/pages.yml     publicación automática en GitHub Pages
├── publicar.sh                     script de publicación
├── CITATION.cff                    datos de citación
└── LICENSE                         MIT
```

Todo el motor —lectura de XLSX, red neuronal, métricas y gráficos— está escrito en JavaScript sin librerías externas. No hay `npm install`, ni compilación, ni `node_modules`.

## Reproducibilidad

La ficha del experimento registra arquitectura, número de entradas codificadas, registros usados, partición, épocas ejecutadas, mejor época, semilla y tiempo de cómputo. La exportación **JSON** conserva además la curva de aprendizaje, las métricas y la importancia de variables, de modo que un tercero puede reconstruir el experimento a partir del archivo.

Recomendación para la tesis: conservar el Excel original sin editar, el conjunto depurado exportado y la ficha del experimento de cada corrida que se reporte.

## Límites y uso responsable

- Los resultados dependen del tamaño y la calidad de la muestra; con pocos casos la red memoriza en lugar de generalizar.
- El muestreo intencional del estudio favorece proyectos con información disponible: debe declararse como limitación.
- Un modelo entrenado con obras de años anteriores pierde vigencia ante cambios normativos o de mercado y requiere reentrenamiento periódico.
- Variables no observadas —conflictos sociales, capacidad real del contratista, interferencias prediales— pueden explicar parte del error.
- La estimación es apoyo a la decisión: no sustituye la evaluación de la supervisión ni constituye dictamen contractual.

## Autora

**Grecia Gianeli Gutiérrez Gavilán**
ORCID [0000-0002-6766-3410](https://orcid.org/0000-0002-6766-3410)
Asesor: Edward León Palacios — ORCID [0000-0003-4305-9582](https://orcid.org/0000-0003-4305-9582)

Universidad Nacional de San Cristóbal de Huamanga · Escuela de Posgrado
Maestría en Ingeniería Civil con mención en Construcción · Ayacucho, Perú · 2026

## Cómo citar

Los metadatos están en [`CITATION.cff`](CITATION.cff). GitHub mostrará el botón *Cite this repository*.

## Licencia

MIT — ver [`LICENSE`](LICENSE).
