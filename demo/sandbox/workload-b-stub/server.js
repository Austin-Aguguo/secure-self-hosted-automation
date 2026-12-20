// Provenance: illustrative. A stand-in written for the sandbox, NOT the real workload's code.
// Health is open; the API needs a bearer token.
'use strict';
const http = require('node:http');
const crypto = require('node:crypto');

const token = process.env.API_TOKEN;
const port = Number(process.env.PORT || 8932);
if (!token) { console.error('missing API_TOKEN'); process.exit(1); }

const same = (a, b) => {
  const x = Buffer.from(String(a)); const y = Buffer.from(String(b));
  return x.length === y.length && crypto.timingSafeEqual(x, y);
};

http.createServer((req, res) => {
  const reply = (code, body) => {
    res.writeHead(code, { 'content-type': 'application/json' });
    res.end(JSON.stringify(body));
  };
  if (req.url === '/api/health') return reply(200, { ok: true });
  if (req.url.startsWith('/api/')) {
    if (!same(req.headers.authorization || '', `Bearer ${token}`)) return reply(401, { error: 'token required' });
    return reply(200, { ok: true, state: { objects: 0 } });
  }
  return reply(404, { error: 'not found' });
}).listen(port, process.env.BIND || '0.0.0.0', () => console.log(`workload B stub on :${port}`));
