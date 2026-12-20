// Provenance: illustrative. A stand-in written for the sandbox, NOT the real gateway's code.
// It reproduces one design decision: two listeners in one process, each bound to a single
// network address, with different trust rules.
//   tailnet-facing listener: trusts the identity header (in production only the overlay
//     proxy can reach it, and the proxy overwrites that header)
//   internal listener: ignores identity headers entirely and requires a shared key
'use strict';
const http = require('node:http');
const crypto = require('node:crypto');

const cfg = {
  publicBind: process.env.PUBLIC_BIND,
  internalBind: process.env.INTERNAL_BIND,
  publicPort: Number(process.env.PUBLIC_PORT || 8787),
  internalPort: Number(process.env.INTERNAL_PORT || 8788),
  owner: process.env.OWNER_LOGIN,
  key: process.env.INTERNAL_KEY,
};
for (const [k, v] of Object.entries(cfg)) {
  if (v === undefined || v === '') { console.error(`missing setting: ${k}`); process.exit(1); }
}
if (cfg.publicBind === '0.0.0.0' || cfg.internalBind === '0.0.0.0') {
  console.error('each listener must bind one specific address, never 0.0.0.0');
  process.exit(1);
}

const same = (a, b) => {
  const x = Buffer.from(String(a)); const y = Buffer.from(String(b));
  return x.length === y.length && crypto.timingSafeEqual(x, y);
};
const send = (res, code, body) => {
  res.writeHead(code, { 'content-type': 'application/json' });
  res.end(JSON.stringify(body));
};

const tailnetFacing = http.createServer((req, res) => {
  if (req.url === '/healthz') return send(res, 200, { ok: true, listener: 'tailnet-facing' });
  const login = req.headers['tailscale-user-login'];
  if (!login || !same(login, cfg.owner)) return send(res, 403, { error: 'owner only' });
  return send(res, 200, { ok: true, listener: 'tailnet-facing', user: 'owner' });
});

const internal = http.createServer((req, res) => {
  // Identity headers are never read here, whatever a caller sends.
  if (!same(req.headers['x-internal-key'] || '', cfg.key)) {
    return send(res, 401, { error: 'internal key required' });
  }
  if (req.url === '/internal/ping') return send(res, 200, { ok: true, listener: 'internal' });
  return send(res, 404, { error: 'not found' });
});

tailnetFacing.listen(cfg.publicPort, cfg.publicBind, () =>
  console.log(`tailnet-facing listener on ${cfg.publicBind}:${cfg.publicPort}`));
internal.listen(cfg.internalPort, cfg.internalBind, () =>
  console.log(`internal listener on ${cfg.internalBind}:${cfg.internalPort}`));
