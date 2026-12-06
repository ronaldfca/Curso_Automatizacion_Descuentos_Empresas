// Política de descuentos (reglas/politica-descuentos.md, versión 1). Sin IA.
function aplicarPolitica(d) {
  const numero = (v) => {
    const t = String(v ?? '').trim().replace('%', '').replace(',', '.');
    return /^\d+(\.\d+)?$/.test(t) ? Number(t) : null;
  };
  const motivo = String(d.motivo ?? '').toLowerCase();
  if (motivo === 'compensar falla de servicio') {
    return { resultado: 'derivar a reclamos', detalle: 'Una compensación no es un descuento' };
  }
  const pct = numero(d.descuento_pct);
  const envios = numero(d.envios_mensuales);
  const plazo = numero(d.plazo_meses);
  const faltan = [];
  if (pct === null) faltan.push('porcentaje');
  if (envios === null) faltan.push('volumen');
  if (plazo === null) faltan.push('plazo');
  if (faltan.length) {
    return { resultado: 'devolver al ejecutivo', detalle: 'Falta o es ambiguo: ' + faltan.join(', ') };
  }
  const tope = envios >= 2000 ? 15 : envios >= 500 ? 10 : 5;
  if (pct > tope || plazo > 6) {
    return { resultado: 'requiere jefatura', detalle: `Pide ${pct}% por ${plazo} meses; máximo ${tope}% y 6 meses` };
  }
  return { resultado: 'dentro de política', detalle: `Pide ${pct}%; máximo ${tope}%` };
}
