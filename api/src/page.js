import { icon, logo, signs } from './page_art.js';
import { goodFile, goodLink, goodVersion, published } from './releases.js';

const names = { macos: 'Mac', windows: 'Windows', android: 'Android', ios: 'iPhone' };
const safe = (text) => String(text).replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);

export const css = `
*{box-sizing:border-box;-webkit-tap-highlight-color:transparent}
::selection{background:#111;color:#fff}
html{color-scheme:light dark}
body{margin:0;min-height:100vh;min-height:100dvh;display:grid;place-items:center;padding:32px 20px;
font-family:Satoshi,-apple-system,"Segoe UI",Roboto,sans-serif;background:#fff;color:#111;-webkit-font-smoothing:antialiased}
main{width:100%;max-width:340px;text-align:center}
.logo{width:76px;height:auto;display:block;margin:0 auto 22px}
h1{font-size:28px;font-weight:900;letter-spacing:-.6px;margin:0 0 6px}
p{margin:0;font-size:15px;font-weight:500;color:#77777f}
ul{list-style:none;margin:32px 0 0;padding:0;display:grid;gap:10px}
.b{display:flex;align-items:center;gap:12px;height:58px;padding:0 20px;border-radius:16px;
background:#f2f2f5;color:#111;text-decoration:none;text-align:left;outline:none;transition:transform .12s}
a.b:active{transform:scale(.98)}
.b.mine{background:#111;color:#fff}
.b.off{color:#a0a0a8}
.b b{display:block;font-size:16px;font-weight:700;line-height:1.2}
.b small{display:block;font-size:12px;font-weight:500;opacity:.6;line-height:1.2}
.b i{margin-left:auto;font-style:normal;font-size:13px;font-weight:500;opacity:.6}
a.b:focus-visible{box-shadow:0 0 0 3px #fff,0 0 0 5px #111}
@media (prefers-reduced-motion:reduce){.b{transition:none}}
@media (prefers-color-scheme:dark){body{background:#000;color:#f5f5f7}p{color:#8e8e96}
.b{background:#1c1c1f;color:#f5f5f7}.b.mine{background:#f5f5f7;color:#111}.b.off{color:#5c5c63}
::selection{background:#f5f5f7;color:#111}a.b:focus-visible{box-shadow:0 0 0 3px #000,0 0 0 5px #f5f5f7}}
`;

// Puts the button for the device in hand first and makes it the dark one.
const js = `
var u=navigator.userAgent,k=/iPhone|iPad/.test(u)?'ios':/Android/.test(u)?'android':/Mac/.test(u)?'macos':/Win/.test(u)?'windows':'';
var a=document.querySelector('[data-k="'+k+'"]');if(a){if(a.tagName=='A')a.className+=' mine';a.parentNode.parentNode.prepend(a.parentNode)}
`;

/** Where one platform's button leads, or null when it is not out yet. */
function linkFor(entry) {
  if (entry?.web) return '/iphone';
  if (!entry || !goodVersion(entry.version)) return null;
  // A page made for people wins over the raw package.
  if (goodLink(entry.page)) return entry.page;
  if (goodLink(entry.url)) return entry.url;
  const file = entry.get ?? entry.file;
  return goodFile(file) ? `/releases/file/${file}` : null;
}

function button(key, entry) {
  const link = linkFor(entry);
  const lead = entry?.web ? 'Add to' : link ? 'Download for' : 'Coming to';
  const words = `<span><small>${lead}</small><b>${names[key]}</b></span>`;
  return link
    ? `<li><a class="b" data-k="${key}" href="${safe(link)}">${signs[key]}${words}<i>${entry.web ? 'Free' : safe(entry.version)}</i></a></li>`
    : `<li><div class="b off" data-k="${key}">${signs[key]}${words}<i>Soon</i></div></li>`;
}

const headers = (type, more = {}) => ({
  'content-type': type,
  'cache-control': 'public, max-age=60',
  'x-content-type-options': 'nosniff',
  ...more,
});

/** The tab icon. */
export const favicon = () => new Response(icon, { headers: headers('image/svg+xml', { 'cache-control': 'public, max-age=86400' }) });

/** Wraps a page's middle in the shared head, styles and safety headers. */
export function shell(title, body, script = '') {
  const html = `<!doctype html><html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1"><title>${title}</title>
<meta name="description" content="Measurements for your shop, on every device.">
<link rel="icon" href="/icon.svg" type="image/svg+xml"><link rel="apple-touch-icon" href="/app/icons/apple-touch-icon.png">
<link rel="stylesheet" href="https://api.fontshare.com/v2/css?f[]=satoshi@500,700,900&display=swap">
<style>${css}</style></head><body><main>${body}</main>${script ? `<script>${script}</script>` : ''}</body></html>`;
  return new Response(html, {
    headers: headers('text/html; charset=utf-8', {
      'x-frame-options': 'DENY',
      'referrer-policy': 'no-referrer',
      'content-security-policy':
        "default-src 'none'; img-src 'self'; style-src 'unsafe-inline' https://api.fontshare.com; font-src https://cdn.fontshare.com; script-src 'unsafe-inline'; base-uri 'none'; form-action 'none'",
    }),
  });
}

/** The page the QR code opens: the logo and one button for each app. */
export async function page(_request, env) {
  const all = await published(env);
  // iPhone gets the browser app, with a short guide to put it on the home screen.
  all.ios = { version: all.macos?.version ?? '1', page: 'https://vonky.appmd.dev/iphone', web: true };
  const list = Object.keys(names).map((key) => button(key, all[key])).join('');
  return shell('Get Vonky', `${logo}<h1>Vonky</h1><p>Measurements for your shop, on every device.</p><ul>${list}</ul>`, js);
}
