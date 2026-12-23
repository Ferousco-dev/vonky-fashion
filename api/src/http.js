const headers = {
  'content-type': 'application/json; charset=utf-8',
  'cache-control': 'no-store',
  'x-content-type-options': 'nosniff',
};

export const json = (status, body) =>
  new Response(JSON.stringify(body), { status, headers });

export const ok = (data = {}) => json(200, { ok: true, ...data });

/** Every error a client sees: a code for the app, a plain sentence for people. */
export const fail = (status, error, message) =>
  json(status, { ok: false, error, message });

/** One JSON line per event. Names and codes only, never contents or tokens. */
export const log = (fields) => console.log(JSON.stringify(fields));

/** Reads a JSON body, refusing anything larger than `maxBytes`. */
export async function readJson(request, maxBytes) {
  const declared = Number(request.headers.get('content-length') ?? 0);
  if (declared > maxBytes) return { tooBig: true };
  const bytes = await request.arrayBuffer();
  if (bytes.byteLength > maxBytes) return { tooBig: true };
  try {
    return { value: JSON.parse(new TextDecoder().decode(bytes)) };
  } catch {
    return { bad: true };
  }
}
