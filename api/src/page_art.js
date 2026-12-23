// Drawings for the download page: Vonky's mark and one sign for each store.
const mark = 'M0 0H210L355 245L500 0H1000L885 200H615L360 610Z M630 278H840L745 460H530Z';

export const logo = `<svg class="logo" viewBox="0 0 1000 610" aria-label="Vonky" role="img"><path fill="currentColor" d="${mark}"/></svg>`;

/** The tab icon: the mark in white on a black rounded square. */
export const icon = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect width="64" height="64" rx="14" fill="#111"/><g transform="translate(14 21) scale(.036)"><path fill="#fff" d="${mark}"/></g></svg>`;

const apple =
  '<path d="M12.152 6.896c-.948 0-2.415-1.078-3.96-1.04-2.04.027-3.91 1.183-4.961 3.014-2.117 3.675-.546 9.103 1.519 12.09 1.013 1.454 2.208 3.09 3.792 3.039 1.52-.065 2.09-.987 3.935-.987 1.831 0 2.35.987 3.96.948 1.637-.026 2.676-1.48 3.676-2.948 1.156-1.688 1.636-3.325 1.662-3.415-.039-.013-3.182-1.221-3.22-4.857-.026-3.04 2.48-4.494 2.597-4.559-1.429-2.09-3.623-2.324-4.39-2.376-2-.156-3.675 1.09-4.61 1.09zM15.53 3.83c.843-1.012 1.4-2.427 1.245-3.83-1.207.052-2.662.805-3.532 1.818-.78.896-1.454 2.338-1.273 3.714 1.338.104 2.715-.688 3.559-1.701"/>';
const windows = '<path d="M1 1h10.5v10.5H1zM12.5 1H23v10.5H12.5zM1 12.5h10.5V23H1zM12.5 12.5H23V23H12.5z"/>';
const android =
  '<path d="M6.2 4.1 7.9 7A9.6 9.6 0 0 1 12 6.1c1.5 0 2.9.3 4.1.9l1.700-2.900.9.500-1.700 2.900A9 9 0 0 1 22 17H2a9 9 0 0 1 5-9.500L5.300 4.600zM7.500 12.200a1.100 1.100 0 1 0 0 2.200 1.100 1.100 0 0 0 0-2.200zm9 0a1.100 1.100 0 1 0 0 2.200 1.100 1.100 0 0 0 0-2.200z" fill-rule="evenodd"/>';

const sign = (inner) => `<svg viewBox="0 0 24 24" width="22" height="22" fill="currentColor" aria-hidden="true">${inner}</svg>`;

export const signs = { macos: sign(apple), ios: sign(apple), windows: sign(windows), android: sign(android) };
