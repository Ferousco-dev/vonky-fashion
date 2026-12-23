import { fail, ok } from './http.js';
import { isId } from './validate.js';

const maxBytes = 8_000_000;

/** The first bytes each allowed picture type must start with. */
const types = {
  'image/jpeg': (b) => b[0] === 0xff && b[1] === 0xd8 && b[2] === 0xff,
  'image/png': (b) => b[0] === 0x89 && b[1] === 0x50 && b[2] === 0x4e && b[3] === 0x47,
  'image/webp': (b) => ascii(b, 0, 4) === 'RIFF' && ascii(b, 8, 12) === 'WEBP',
  'image/heic': (b) => ascii(b, 4, 8) === 'ftyp',
};

const ascii = (bytes, from, to) => String.fromCharCode(...bytes.slice(from, to));
const keyFor = (session, id) => `ws/${session.workspace_id}/${id}`;

/**
 * Stores a photo once. A second upload with the same id is ignored.
 * `key` says where it is kept: a cloth photo in its shop by default.
 */
export async function putPhoto(request, env, session, id, key = keyFor) {
  if (!isId(id)) return fail(404, 'not_found', 'We could not find that photo.');
  const type = request.headers.get('content-type') ?? '';
  if (!Object.hasOwn(types, type)) {
    return fail(415, 'unsupported_type', 'Use a JPEG, PNG, WebP or HEIC photo.');
  }
  if (Number(request.headers.get('content-length') ?? 0) > maxBytes) {
    return fail(413, 'too_large', 'That photo is too big. Use one under 8 MB.');
  }
  const bytes = new Uint8Array(await request.arrayBuffer());
  if (bytes.byteLength > maxBytes) {
    return fail(413, 'too_large', 'That photo is too big. Use one under 8 MB.');
  }
  if (bytes.byteLength < 12 || !types[type](bytes)) {
    return fail(415, 'unsupported_type', 'Use a JPEG, PNG, WebP or HEIC photo.');
  }
  const stored = await env.PHOTOS.put(key(session, id), bytes, {
    httpMetadata: { contentType: type },
    onlyIf: { etagDoesNotMatch: '*' },
  });
  return ok({ status: stored ? 'stored' : 'duplicate' });
}

export async function getPhoto(env, session, id, key = keyFor) {
  if (!isId(id)) return fail(404, 'not_found', 'We could not find that photo.');
  const object = await env.PHOTOS.get(key(session, id));
  if (!object) return fail(404, 'not_found', 'We could not find that photo.');
  return new Response(object.body, {
    headers: {
      'content-type': object.httpMetadata?.contentType ?? 'application/octet-stream',
      'cache-control': 'private, max-age=31536000, immutable',
      'x-content-type-options': 'nosniff',
    },
  });
}
