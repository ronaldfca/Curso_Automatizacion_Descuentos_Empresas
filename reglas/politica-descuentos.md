# Política de descuento para clientes nuevos

versión: 3 · **Estado: propuesta, sin aprobar** · Debe aprobarla: gerencia comercial

> Precios, costos y márgenes son inventados para el ejercicio.

## Alcance

Cliente nuevo: el que todavía no despacha con nosotros. Los clientes actuales quedan fuera.

## Supuestos

Precio de lista: $4.000 por envío. El costo por envío baja con el volumen.

| Envíos mensuales | Costo por envío | Margen sin descuento |
| --- | --- | --- |
| Menos de 500 | $2.900 | 27,5% |
| 500 a 1.999 | $2.750 | 31,3% |
| 2.000 o más | $2.600 | 35,0% |

## Quién aprueba

El nivel depende del margen que queda después del descuento: analista si es 22% o más, jefatura si es 17% o más, gerencia si es 12% o más. Bajo 12% no se otorga. Los topes se redondean hacia abajo.

| Envíos mensuales | Analista | Jefatura | Gerencia |
| --- | --- | --- | --- |
| Menos de 500 | hasta 7% | hasta 12% | hasta 17% |
| 500 a 1.999 | hasta 11% | hasta 17% | hasta 21% |
| 2.000 o más | hasta 16% | hasta 21% | hasta 26% |
| **Plazo máximo** | 12 meses | 12 meses | 12 meses |

El plazo máximo es el mismo en los tres niveles: quién aprueba depende solo del porcentaje. Sobre el tope de gerencia o sobre 12 meses: se rechaza.

## Antes de aplicar la tabla

1. Si es un cliente actual: **fuera de alcance**.
2. Si no se sabe si es nuevo, o falta o es ambiguo el porcentaje, el volumen o el plazo: **devolver al ejecutivo**.

## Control después de aprobar

El volumen es una promesa de un cliente que no tiene historia. Al segundo mes, y luego cada tres meses, se compara con el real; si cae en un tramo menor, el descuento baja al tope de ese tramo para el mismo nivel. Al terminar el plazo, el descuento vence; renovarlo es una solicitud nueva.

La misma regla está programada en `n8n/regla.js`. Si cambia esta política, cambia el código.
