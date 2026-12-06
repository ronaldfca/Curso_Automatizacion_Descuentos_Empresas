# 4 · Propuesta

**El problema.** Revisar unas 20 solicitudes de descuento para clientes nuevos al mes toma cerca de 7 horas (estimado).

**La solución.** El sistema lee cada solicitud y indica quién puede aprobarla según el margen que deja. Una persona decide.

**Lo que mostró la prueba.** En 20 solicitudes inventadas leyó bien 20, y 19 al repetir la prueba; la que falló quedó devuelta al ejecutivo, no aprobada. Falta probarlo con solicitudes reales.

**El riesgo principal.** Que lea mal un dato y sugiera aprobar de más. Se controla mostrando la frase original y exigiendo que una persona apruebe.

**Dónde se prueba primero.** Un mes en paralelo con la revisión manual, en el área comercial.

**Qué se pide aprobar.** La política de descuento para clientes nuevos (`reglas/politica-descuentos.md`).
