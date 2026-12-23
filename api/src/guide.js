import { logo } from './page_art.js';
import { shell } from './page.js';

const extra = `
ol{list-style:none;margin:22px 0 0;padding:0;display:grid;gap:12px;text-align:left}
ol li{padding:16px 16px 0;border-radius:18px;background:#f2f2f5;overflow:hidden}
ol b{display:block;font-size:16px;font-weight:700;line-height:1.25}
ol small{display:block;font-size:13.5px;font-weight:500;color:#77777f;line-height:1.3;margin-top:3px}
ol img{display:block;width:100%;height:auto;margin-top:14px;border-radius:12px 12px 0 0}
.go{margin-top:26px;justify-content:center;font-weight:700;font-size:16px}
@media (prefers-color-scheme:dark){ol li{background:#1c1c1f}ol small{color:#8e8e96}}
`;

const step = (n, title, line) =>
  `<li><span><b>${n}. ${title}</b><small>${line}</small></span><img src="/guide/${n}.jpg" alt="" loading="lazy"></li>`;

/** How to put Vonky on an iPhone's home screen. Apple has no install button. */
export function iphoneGuide() {
  const body = `<style>${extra}</style>${logo}<h1>Vonky on iPhone</h1><p>Three steps in Safari. No App Store needed.</p>
<a class="b mine go" href="/app/">Open Vonky in Safari</a>
<ol>${step(1, 'Tap the menu, then Share', 'The menu is the three lines at the bottom.')}${step(2, 'Add to Home Screen', 'Tap View More if you do not see it.')}${step(3, 'Tap Add', 'Vonky is now on your home screen.')}</ol>`;
  return shell('Vonky on iPhone', body);
}
