# Revisor de descuentos para clientes nuevos, con IA

Un ejecutivo comercial pide un descuento para un cliente nuevo por correo, en texto libre. Hoy una persona lo lee, busca el tope y responde: unos 20 minutos por solicitud, unas 20 al mes (**cerca de 7 horas**, estimado). Esta solución lee el correo, aplica la política y deja una sugerencia; **la decisión la toma una persona** (analista, jefatura o gerencia, según el margen que quede).

> Ejercicio de curso. Todos los correos, clientes, precios, costos y topes son inventados.

## Cómo se conectan las piezas

```mermaid
flowchart LR
  A[Correo del ejecutivo] --> B[IA: extrae los datos]
  B --> C[Regla: aplica la política]
  C --> D[Tabla con sugerencia]
  D --> E[Persona: aprueba o rechaza]
```

| Paso | Lo hace | Dónde está |
| --- | --- | --- |
| Leer el correo y extraer datos | IA | `prompts/extraer.md` |
| Comparar con los topes | Regla | `reglas/politica-descuentos.md`, `n8n/regla.js` |
| Aprobar o rechazar | Persona | Tabla de resultados |

## Cómo se evaluó

20 correos inventados (17 difíciles), con la respuesta escrita antes por mi. Umbral: 18 de 20 y ningún dato inventado.

**Resultado:** prompt simple, 18 de 20; prompt con reglas y formato fijo, **20 de 20** (al repetirlo, el único caso distinto fue por un correo que el script cortó). El simple falló en el volumen anual y en un volumen contradictorio. En el flujo de n8n (08-12-2026, una corrida) los 20 correos terminaron en la tabla con 20 de 20. Son correos inventados: con correos reales es esperable menos. Detalle en `eval/resultados.md`; para repetirlo, `eval/evaluar.ps1`.

![Los 20 correos pasando por el flujo en n8n](docs/img/ejecucion-n8n.jpg)

## Decisiones

La IA solo lee; los topes son una regla, para que se puedan auditar y cambiar sin tocar el prompt. Sin agente, sin búsqueda en documentos y sin ajuste fino. El detalle está en `docs/decisiones.md`.

## Cómo se usa

**En n8n**

1. En *Data tables*, crea la tabla `solicitudes` con estas columnas de texto: `correo`, `tipo_cliente`, `descuento_pct`, `envios_mensuales`, `plazo_meses`, `evidencia`, `resultado`, `detalle`, `version_prompt`, `leido`.
2. Importa `n8n/revisor-descuentos.json`.
3. En el nodo *Modelo Gemini* elige tu clave; en *Guardar solicitud* elige la tabla.
4. Pulsa *Execute workflow* y, en el formulario de prueba, pega el contenido de `eval/correos-para-n8n.txt`.

**Sin n8n:** pega `prompts/extraer.md` en un chat nuevo con un correo y aplica la tabla de la política.

## Carpeta

| Carpeta | Qué guarda |
| --- | --- |
| `docs/` | Problema, diseño, riesgos, propuesta y decisiones |
| `prompts/` | Instrucciones con versión |
| `reglas/` | La política, fuera del prompt |
| `n8n/` | El flujo |
| `eval/` | Casos y resultados |
