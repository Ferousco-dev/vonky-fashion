import { body, tidyName } from './accounts.js';
import { fail, ok } from './http.js';
import { getPhoto, putPhoto } from './photos.js';
import { me } from './shops.js';
import { isId } from './validate.js';

// A person's own picture lives under their own id. Nobody else can name it.
const keyFor = (session, id) => `user/${session.user_id}/${id}`;
const noPerson = () => fail(403, 'not_allowed', 'Sign in with your account to do this.');

/** Changes your own name and picture. The picture must be uploaded first. */
export async function saveProfile(request, env, session) {
  if (!session.user_id) return noPerson();
  const { value, reply } = await body(request);
  if (reply) return reply;
  const name = tidyName(value.name);
  if (!name || name.length > 60) return fail(400, 'bad_name', 'Use a name of 1 to 60 characters.');
  const photo = value.photo_id ?? null;
  if (photo !== null && (!isId(photo) || !(await env.PHOTOS.head(keyFor(session, photo))))) {
    return fail(400, 'bad_photo', 'We could not find that picture. Add it again.');
  }
  await env.DB.prepare('UPDATE users SET name = ?1, photo_id = ?2 WHERE id = ?3')
    .bind(name, photo, session.user_id)
    .run();
  return ok(await me(env, session));
}

export const putFace = (request, env, session, id) =>
  session.user_id ? putPhoto(request, env, session, id, keyFor) : noPerson();

export const getFace = (env, session, id) =>
  session.user_id ? getPhoto(env, session, id, keyFor) : noPerson();
