# Formato del archivo de datos

Especificación del archivo que consume PRANA para entrenar y para predecir.

## Estructura mínima

Una fila por proyecto, encabezados en la primera fila, sin celdas combinadas ni títulos decorativos encima.

| Columna | Tipo | Obligatoria | Uso |
|---|---|---|---|
| `N°` | entero | no | correlativo del registro |
| `CUI` | texto | no | Código Único de Inversión; etiqueta el caso |
| `PROYECTO DE INVERSIÓN` | texto | sí | denominación oficial |
| `TIPO DE INFRAESTRUCTURA` | categórico | sí | variable de entrada (one-hot) |
| `FACTOR DE DESEMPEÑO` | categórico | sí | variable de entrada (one-hot) |
| `ACTIVIDAD` | categórico | sí | variable de entrada (one-hot) |
| `% DE RETRASO` | numérico | sí | **variable objetivo** |

Ejemplo:

```csv
N°,CUI,PROYECTO DE INVERSIÓN,TIPO DE INFRAESTRUCTURA,FACTOR DE DESEMPEÑO,ACTIVIDAD,% DE RETRASO
1,2420842,MEJORAMIENTO DEL ESTADIO CIUDAD DE LAS AMERICAS,infraestructura deportiva,accesibilidad,OBRAS PRELIMINARES,5.00
2,2436456,MEJORAMIENTO DEL SERVICIO EDUCATIVO DE LA FACULTAD DE CIENCIAS DE LA EDUCACIÓN,infraestructura educativa,desabastecimiento,ESTRUCTURA,7.00
3,2430904,CREACIÓN DEL CAMINO VECINAL MUCHKA-WIRACOCHA,infraestructura vial,lluvias,PLATAFORMA,8.00
```

## Columnas adicionales

Se añaden a la derecha de la tabla y la plataforma las detecta automáticamente. Numéricas → estandarizadas; categóricas → one-hot.

| Columna sugerida | Tipo | Dimensión |
|---|---|---|
| `PROVINCIA`, `DISTRITO` | categórico | contexto |
| `MONTO_CONTRATO` | numérico (S/) | económica |
| `PLAZO_DIAS` | numérico (días) | programación |
| `AVANCE_PROGRAMADO`, `AVANCE_EJECUTADO` | numérico (%) | programación |
| `DIAS_TRANSCURRIDOS` | numérico (días) | programación |
| `AMPLIACIONES_PLAZO` | entero | administrativa-contractual |
| `MODALIDAD_CONTRATO` | categórico | administrativa-contractual |
| `SUMINISTRO` | categórico | recursos |

## Reglas de consistencia

1. **Porcentaje como número.** `7.50`, no `7,50 %`. Se toleran coma decimal y el símbolo `%`, pero el número debe ser inequívoco.
2. **Categorías homogéneas.** `Vial` y `vial` se unifican; `infraestructura vial` y `vías` son categorías distintas. Unifique la redacción antes de cargar.
3. **Sin filas de subtotal.** Las filas con `TOTAL`, `SUBTOTAL` o `PROMEDIO` se descartan, pero conviene eliminarlas en origen.
4. **Sin filas vacías dentro de la tabla.**
5. **Identificadores.** `N°` y `CUI` se tratan como texto, nunca como variables de entrada.
6. **Formato.** `.xlsx` (recomendado) o `.csv`. El `.xls` antiguo no es compatible: guarde como `.xlsx`.

## Cómo se lee el archivo

PRANA interpreta el `.xlsx` directamente en el navegador —descomprime el libro, resuelve la cadena compartida y reconstruye la primera hoja— sin subir el archivo a ningún servidor. El `.csv` se analiza detectando el separador entre tabulador, punto y coma y coma.

La fila de encabezados se busca entre las doce primeras filas, de modo que un título de una o dos líneas sobre la tabla no impide la carga. Los nombres de columna se normalizan: se ignoran mayúsculas, tildes y signos. Se reconocen sinónimos habituales (`% RETRASO`, `PORCENTAJE DE RETRASO`, `TIPO`, `CAUSA`, `PARTIDA`, `NOMBRE DEL PROYECTO`).

## Número de casos

Como orientación, conviene disponer de al menos 30 casos por clase y, en lo posible, más de 100 en total, de modo que el conjunto de prueba conserve representación de ambas clases. Si la clase minoritaria queda con menos de 5 casos en prueba, las métricas no son concluyentes y así debe informarse.

Con menos de 30 registros en total, el entrenamiento es solo demostrativo: la plataforma lo advierte al cargar.
