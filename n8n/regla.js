// Política de descuento para clientes nuevos (reglas/politica-descuentos.md, versión 2). Sin IA.
const PRECIO = 4000;
const TRAMOS = [
  { desde: 2000, costo: 2600, topes: [16, 21, 26] },
  { desde: 500, costo: 2750, topes: [11, 17, 21] },
  { desde: 0, costo: 2900, topes: [7, 12, 17] },
];
const PLAZOS = [3, 6, 12];
const NIVELES = ['aprueba analista', 'aprueba jefatura', 'aprueba gerencia', 'rechazar'];

function aplicarPolitica(d) {
  const numero = (v) => {
    const t = String(v ?? '').trim().replace('%', '').replace(/\.(?=\d{3}(\D|$))/g, '').replace(',', '.');
    return /^\d+(\.\d+)?$/.test(t) ? Number(t) : null;
  };
  const tipo = String(d.tipo_cliente ?? '').toLowerCase();
  if (tipo === 'actual') {
    return { resultado: 'fuera de alcance', detalle: 'La política es solo para clientes nuevos' };
  }
  const pct = numero(d.descuento_pct);
  const envios = numero(d.envios_mensuales);
  const plazo = numero(d.plazo_meses);
  const faltan = [];
  if (tipo !== 'nuevo') faltan.push('tipo de cliente');
  if (pct === null) faltan.push('porcentaje');
  if (envios === null) faltan.push('volumen');
  if (plazo === null) faltan.push('plazo');
  if (faltan.length) {
    return { resultado: 'devolver al ejecutivo', detalle: 'Falta o es ambiguo: ' + faltan.join(', ') };
  }
  const tramo = TRAMOS.find((t) => envios >= t.desde);
  const nivel = (valor, limites) => {
    const i = limites.findIndex((max) => valor <= max);
    return i === -1 ? 3 : i;
  };
  const final = Math.max(nivel(pct, tramo.topes), nivel(plazo, PLAZOS));
  const precio = PRECIO * (1 - pct / 100);
  const margen = ((precio - tramo.costo) / precio * 100).toFixed(1);
  const costoMensual = Math.round(envios * PRECIO * pct / 100);
  return { resultado: NIVELES[final], detalle: `Pide ${pct}% por ${plazo} meses; margen ${margen}%; descuento $${costoMensual} al mes` };
}
