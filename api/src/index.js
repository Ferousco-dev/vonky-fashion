import { signIn, signOut, signUp } from './accounts.js';
import { sessionFor } from './auth.js';
import { iphoneGuide } from './guide.js';
import { fail, log, ok } from './http.js';
import { favicon, page } from './page.js';
import { permsOf } from './perms.js';
import { getPhoto, putPhoto } from './photos.js';
import { getFace, putFace, saveProfile } from './profile.js';
import { file, latest } from './releases.js';
import { forgot, reset } from './resets.js';
import { createShop, joinShop, renameShop, switchShop, whoAmI } from './shops.js';
import { approve, listTeam, remove, setPerms } from './team.js';
import { pull, push } from './sync.js';

/** Open to anyone: getting an account or getting back into one. */
function open(method, path) {
  if (method !== 'POST') return null;
  return { '/auth/signup': signUp, '/auth/signin': signIn, '/auth/forgot': forgot, '/auth/reset': reset }[path] ?? null;
}

/** Need a signed-in person, but not a shop yet. */
function personal(method, path) {
  if (method === 'GET' && path === '/me') return whoAmI;
  if (method === 'PATCH' && path === '/me') return saveProfile;
  const face = /^\/me\/photo\/([^/]+)$/.exec(path);
  if (face && method === 'PUT') return (r, e, s) => putFace(r, e, s, face[1]);
  if (face && method === 'GET') return (_r, e, s) => getFace(e, s, face[1]);
  if (method !== 'POST') return null;
  return { '/auth/signout': signOut, '/shops': createShop, '/shops/join': joinShop, '/shops/switch': switchShop }[path] ?? null;
}

/** Need a signed-in device that is in a shop. Everything else is refused. */
function route(method, path) {
  if (method === 'POST' && path === '/sync/push') return (r, e, s) => push(r, e, s);
  if (method === 'GET' && path === '/sync/pull') return (r, e, s) => pull(r, e, s);
  if (method === 'PATCH' && path === '/shop') return renameShop;
  if (method === 'GET' && path === '/team') return listTeam;
  if (method === 'POST' && path === '/team/approve') return approve;
  if (method === 'POST' && path === '/team/remove') return remove;
  if (method === 'PATCH' && path === '/team/member') return setPerms;
  const photo = /^\/photos\/([^/]+)$/.exec(path);
  if (photo && method === 'PUT') {
    return (r, e, s) =>
      permsOf(s).has('add_cloths')
        ? putPhoto(r, e, s, photo[1])
        : fail(403, 'not_allowed', 'You cannot add cloths in this team.');
  }
  if (photo && method === 'GET') return (_r, e, s) => getPhoto(e, s, photo[1]);
  return null;
}

async function handle(request, env) {
  const { pathname } = new URL(request.url);
  const method = request.method;
  if (method === 'GET' && pathname === '/health') return ok();
  if (method === 'GET' && pathname === '/') return page(request, env);
  if (method === 'GET' && (pathname === '/icon.svg' || pathname === '/favicon.ico')) return favicon();
  if (method === 'GET' && pathname === '/iphone') return iphoneGuide();
  if (method === 'GET' && pathname === '/releases/latest') return latest(request, env);
  const pack = /^\/releases\/file\/([^/]+)$/.exec(pathname);
  if (method === 'GET' && pack) return file(env, pack[1]);
  const anyone = open(method, pathname);
  if (anyone) return anyone(request, env);
  const mine = personal(method, pathname);
  const handler = mine ?? route(method, pathname);
  if (!handler) return fail(404, 'not_found', 'We could not find that.');
  const session = await sessionFor(request, env);
  if (!session) return fail(401, 'signed_out', 'Sign in again to carry on.');
  if (mine) {
    // Accounts only: a device token without a person cannot use these.
    if (!session.user_id) return fail(403, 'not_allowed', 'Sign in with your account to do that.');
    return mine(request, env, session);
  }
  if (!session.workspace_id) return fail(409, 'no_shop', 'Start or join a shop first.');
  return handler(request, env, session);
}

export default {
  async fetch(request, env) {
    const requestId = crypto.randomUUID();
    const started = Date.now();
    let response;
    try {
      response = await handle(request, env);
    } catch (error) {
      log({ level: 'error', requestId, error: error?.name ?? 'Error' });
      response = fail(500, 'server_error', 'Something went wrong on our side. Try again in a moment.');
    }
    log({
      level: 'info',
      requestId,
      method: request.method,
      path: new URL(request.url).pathname.replace(/[0-9a-f-]{36}/, ':id'),
      status: response.status,
      ms: Date.now() - started,
    });
    return response;
  },
};
