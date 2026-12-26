import { fail, ok } from './http.js';

// The newest version of each app, and the packages people download, live
// in the photo store under releases/. Nothing here needs a sign-in: an app
// that is too old to sign in must still be able to find its update.
const manifest = 'releases/manifest.json';
const platforms = ['ios', 'android', 'macos', 'windows', 'linux'];
// Android has one package per kind of chip. The 64-bit one keeps the plain
// "android" line, so apps that ask without a chip still get what they had.
const chips = { 'arm64-v8a': 'android', 'armeabi-v7a': 'android-armeabi-v7a' };
export const goodVersion = (v) => typeof v === 'string' && /^\d{1,4}(\.\d{1,4}){0,3}$/.test(v);
export const goodFile = (v) => typeof v === 'string' && /^[A-Za-z0-9][A-Za-z0-9._-]{0,79}$/.test(v) && !v.includes('..');
export const goodLink = (v) => typeof v === 'string' && v.length <= 300 && /^https:\/\//.test(v);

/** What is published, by platform. Empty when nothing is, or it is unreadable. */
export async function published(env) {
  try {
    const object = await env.PHOTOS.get(manifest);
    const all = object ? await object.json() : {};
    return all && typeof all === 'object' ? all : {};
  } catch {
    return {};
  }
}

/** The newest version for one platform, and where to get it. */
export async function latest(request, env) {
  const url = new URL(request.url);
  const platform = url.searchParams.get('platform') ?? '';
  if (!platforms.includes(platform)) return fail(400, 'bad_request', 'We could not read that.');
  // A phone says which chip it has. One we publish nothing for gets no update.
  const chip = url.searchParams.get('abi');
  const line = platform !== 'android' || chip === null ? platform : Object.hasOwn(chips, chip) ? chips[chip] : null;
  const entry = line ? (await published(env))[line] : null;
  // Nothing published yet, or a line we do not trust: say there is no update.
  if (!entry || !goodVersion(entry.version)) return ok({ version: null });
  const link = goodLink(entry.url)
    ? entry.url
    : goodFile(entry.file)
      ? `/releases/file/${entry.file}`
      : null;
  if (!link) return ok({ version: null });
  const notes = typeof entry.notes === 'string' ? entry.notes.slice(0, 200) : '';
  // The package's fingerprint: an app only installs a file that matches it.
  const sha256 = /^[0-9a-f]{64}$/.test(entry.sha256 ?? '') ? entry.sha256 : null;
  return ok({ version: entry.version, url: link, notes, sha256 });
}

/** Sends one published package to whoever asks for it. */
export async function file(env, name) {
  if (!goodFile(name)) return fail(404, 'not_found', 'We could not find that.');
  const object = await env.PHOTOS.get(`releases/files/${name}`);
  if (!object) return fail(404, 'not_found', 'We could not find that.');
  return new Response(object.body, {
    headers: {
      'content-type': 'application/octet-stream',
      'content-length': String(object.size),
      'content-disposition': `attachment; filename="${name}"`,
      'cache-control': 'public, max-age=300',
      'x-content-type-options': 'nosniff',
    },
  });
}
