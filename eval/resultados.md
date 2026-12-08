# Resultados de la prueba

## Resultado

| Versión del prompt | Modelo | Fecha | Aciertos | Falló en | Por qué |
| --- | --- | --- | --- | --- | --- |
| 1 (pregunta simple) | gemini-3.5-flash-lite | 06-12-2026 | 18 / 20 | C05, C17 | No dividió el volumen anual por 12; tomó 300 envíos aunque el correo se contradice |
| 2 (reglas y formato fijo) | gemini-3.5-flash-lite | 06-12-2026 | **20 / 20** | — | — |
| 2 (repetición, sin cambios) | gemini-3.5-flash-lite | 06-12-2026 | 19 / 19 válidos | C18 no vale | El script cortó ese correo en un punto y coma |

**Umbral:** 18 de 20 y ningún dato inventado. La versión 2 lo pasa en la primera corrida y en la de n8n. Unos 0,8 segundos por correo.

**Lo que enseñó repetirla:** en C18 la IA respondió «no se indica» en el volumen. Parecía una falla del modelo, pero el script de prueba cortaba el correo en el punto y coma y el volumen nunca le llegó: respondió bien a lo que recibió. Se corrigió `eval/casos.csv`. Antes de culpar al modelo hay que revisar qué se le envió.

La versión 1 también alcanza 18, pero responde en texto libre y la regla no puede leerlo: no sirve para el flujo. Además falla justo donde se decide mal un tope (el volumen).

## Cómo leer este resultado

- Los correos y el prompt los redactó el mismo asistente de IA, así que el prompt ya contempla esas trampas. **Con correos reales es esperable que acierte menos.**
- Las respuestas correctas las escribió una persona antes de correr la IA. En 7 celdas no había seguido la regla de etiquetado (vacías, rango, plazo en años, contradicción); se ajustaron a la regla antes de correr.
- La versión 1 se revisó a mano por contenido: vale «entre 400 y 600» como ambiguo. La versión 2 se compara automáticamente.
- Ningún caso se usó para ajustar el prompt.
- Las tres corridas de la tabla se hicieron llamando directamente al modelo (`eval/evaluar.ps1`).

## El flujo completo en n8n

El 08-12-2026 se pegaron los 20 correos en el formulario y el flujo dejó 20 filas en la tabla `solicitudes`, sin errores, en 1 minuto 25 segundos. **Los cuatro campos coinciden en 20 de 20** y las sugerencias de la regla son las de la tabla de abajo. Es una sola corrida. Filas: `eval/ejecucion-n8n.csv`.

![Ejecución del flujo en n8n](../docs/img/ejecucion-n8n.jpg)

## Qué decidió la regla con lo que leyó la IA (versión 2)

| Resultado | Casos |
| --- | --- |
| Aprueba analista | C01, C09, C11, C13, C18, C20 |
| Aprueba jefatura | C02, C04, C14 |
| Aprueba gerencia | C05 |
| Rechazar | C10, C16 |
| Devolver al ejecutivo | C03, C07, C08, C12, C17, C19 |
| Fuera de alcance (cliente actual) | C06, C15 |

Al probar la regla apareció un error posible: leía «1.500» como 1,5. Se corrigió en `n8n/regla.js`.

## Regla de etiquetado (fijada antes de correr la IA)

- Tipo de cliente: «nuevo» si todavía no despacha con nosotros; «actual» si ya despacha.
- Descuento: el que se pide ahora, no el de la competencia ni uno ya corregido.
- Volumen: envíos por mes; un total anual se divide por 12.
- Plazo: en meses.
- Dato ausente: «no se indica». Rango o contradicción: «ambiguo».
- Un caso acierta solo si coinciden los cuatro campos.

Respuestas completas: `eval/respuestas-modelo.json` y `eval/respuestas-repeticion.json`. Detalle por caso: `eval/hoja-de-prueba.csv`.
