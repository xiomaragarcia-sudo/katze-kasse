// Envuelve handlers async para enviar errores al middleware central
const ah = (fn) => (req, res, next) => Promise.resolve(fn(req, res, next)).catch(next);

class HttpError extends Error {
  constructor(status, message) { super(message); this.status = status; }
}

const requireFields = (body, fields) => {
  const faltan = fields.filter((f) => body[f] === undefined || body[f] === null || body[f] === '');
  if (faltan.length) throw new HttpError(400, `Faltan campos: ${faltan.join(', ')}`);
};

const positiveNumber = (v, campo) => {
  const n = Number(v);
  if (!Number.isFinite(n) || n <= 0) throw new HttpError(400, `${campo} debe ser un número mayor a 0`);
  return n;
};

module.exports = { ah, HttpError, requireFields, positiveNumber };
