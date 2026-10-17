// Regenerates every logo file of the site from one geometry: app icons, favicon, PWA icons, public/brand/.
// Run from the repo root: npm i --no-save opentype.js@1.3.4 && node <wiki>/scripts/brand-build.js
const fs = require('fs')
const path = require('path')
const { createRequire } = require('module')
const req = createRequire(path.join(process.cwd(), 'package.json'))
const sharp = req('sharp')
const opentype = req('opentype.js')

const S = { 200: '#8bd6e8', 300: '#45c2db', 400: '#0cafd2', 500: '#0090bf', 600: '#0172b6', 700: '#023c85' }
// The Z on a 44 x 48 box: one strip folded twice. Bands 14 high, folds 7.5 wide, diagonal edges parallel.
const W = 44, H = 48, T = 14, F = 7.5
const k = (W - F) / (H - T), xl = k * (H - 2 * T), xr = W - xl
const P = {
  top: [[0, 0], [W - F, 0], [W, T], [0, T]],
  mid: [[xl, T], [W, T], [F, H], [0, H - T]],
  bot: [[F, H], [W, H], [W, H - T], [xr, H - T]],
  shadeTop: [[xl, T], [W, T], [xl - 4.5 * k, T + 4.5]],
  shadeBot: [[F, H], [xr, H - T], [xr + 6, H - T]],
}
const LIGHT = { top: S[300], mid: S[500], bot: S[700] }
const DARK = { top: S[200], mid: S[400], bot: S[600] }
const poly = (p, fill, extra = '') => `<polygon points="${P[p].map(([x, y]) => `${+x.toFixed(2)} ${+y.toFixed(2)}`).join(' ')}" fill="${fill}"${extra}/>`
const mark = (c = LIGHT, shade = true) => poly('top', c.top) + poly('mid', c.mid)
  + (shade ? poly('shadeTop', '#000', ' fill-opacity=".16"') : '') + poly('bot', c.bot)
  + (shade ? poly('shadeBot', '#000', ' fill-opacity=".26"') : '')
const mono = (fill) => poly('top', fill) + poly('mid', fill) + poly('bot', fill)

const svg = (vb, body, w, h) => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${vb}"${w ? ` width="${w}" height="${h}"` : ''}>${body}</svg>\n`
const place = (body, s) => `<g transform="translate(32 32) scale(${s}) translate(-22 -24)">${body}</g>`
const tile = (shade = true) => `<rect width="64" height="64" rx="14" fill="#fff"/>` + place(mark(LIGHT, shade), 0.95)
const bleed = (s) => `<rect width="64" height="64" fill="#fff"/>` + place(mark(), s)
const png = (s, w, h = w) => sharp(Buffer.from(s), { density: 600 }).resize(w, h).png({ compressionLevel: 9, palette: true, colours: 64 }).toBuffer()
const write = (p, data) => { fs.mkdirSync(path.dirname(p), { recursive: true }); fs.writeFileSync(p, data) }

// Mark 1.2 cap heights tall, centred on the cap height, gap 0.3 mark.
function lockup(font, c, ink) {
  const p = font.getPath('Zhesen', 0, 0, 100, { kerning: true, letterSpacing: -0.02 })
  const b = p.getBoundingBox(), capH = -b.y1, mh = capH * 1.2, mw = (mh * W) / H, top = -capH / 2 - mh / 2
  const tx = mw + 0.3 * mh - b.x1, width = tx + b.x2, y0 = Math.min(top, b.y1), y1 = Math.max(top + mh, b.y2)
  const body = `<g transform="translate(0 ${top}) scale(${mh / H})">${mark(c)}</g><path transform="translate(${tx} 0)" d="${p.toPathData(2)}" fill="${ink}"/>`
  return { s: svg(`0 ${y0.toFixed(2)} ${width.toFixed(2)} ${(y1 - y0).toFixed(2)}`, body), ratio: width / (y1 - y0) }
}

// PNG-in-ICO, one entry per size.
function ico(list) {
  const head = Buffer.alloc(6 + 16 * list.length)
  head.writeUInt16LE(1, 2); head.writeUInt16LE(list.length, 4)
  let off = head.length
  list.forEach(({ size, buf }, i) => {
    const e = 6 + 16 * i
    head.writeUInt8(size, e); head.writeUInt8(size, e + 1); head.writeUInt16LE(1, e + 4); head.writeUInt16LE(32, e + 6)
    head.writeUInt32LE(buf.length, e + 8); head.writeUInt32LE(off, e + 12); off += buf.length
  })
  return Buffer.concat([head, ...list.map((x) => x.buf)])
}

;(async () => {
  const ttf = await (await fetch('https://cdn.jsdelivr.net/fontsource/fonts/be-vietnam-pro@latest/latin-800-normal.ttf')).arrayBuffer()
  const font = opentype.parse(ttf)
  const icon = svg('0 0 64 64', tile(), 64, 64)
  write('app/icon.svg', icon)
  // 16 px drops the two shadows, which are under a pixel there.
  write('app/favicon.ico', ico([
    { size: 16, buf: await png(svg('0 0 64 64', tile(false), 64, 64), 16) },
    { size: 32, buf: await png(icon, 32) }, { size: 48, buf: await png(icon, 48) },
  ]))
  write('app/apple-icon.png', await png(svg('0 0 64 64', bleed(0.86)), 180))
  write('public/icon-192.png', await png(icon, 192))
  write('public/icon-512.png', await png(icon, 512))
  // Android's safe zone is the centre circle of 80% diameter: the mark's diagonal fits at 0.78.
  write('public/icon-maskable-512.png', await png(svg('0 0 64 64', bleed(0.78)), 512))
  const B = 'public/brand/'
  write(B + 'zhesen-mark.svg', svg('0 0 44 48', mark(LIGHT)))
  write(B + 'zhesen-mark-dark.svg', svg('0 0 44 48', mark(DARK)))
  write(B + 'zhesen-mark-mono.svg', svg('0 0 44 48', mono(S[700])))
  const L = lockup(font, LIGHT, S[700]), Ld = lockup(font, DARK, '#fff')
  write(B + 'zhesen-logo.svg', L.s)
  write(B + 'zhesen-logo-dark.svg', Ld.s)
  write(B + 'zhesen-mark.png', await png(svg('0 0 44 48', mark(LIGHT)), 1100, 1200))
  write(B + 'zhesen-icon.png', await png(icon, 1024))
  const lh = Math.round(1800 / L.ratio)
  write(B + 'zhesen-logo.png', await png(L.s, 1800, lh))
  write(B + 'zhesen-logo-dark.png', await png(Ld.s, 1800, lh))
  console.log('written')
})()
