// Provenance: illustrative. Network checks run from inside the sandbox.
//   node probe.js orchestrator    run as the orchestrator stand-in (default + wa_internal)
//   node probe.js internal-only   run from a container on the internal network only
// Prints PASS/FAIL lines and exits non-zero on any failure.
'use strict';
const http = require('node:http');
const https = require('node:https');

const GW_PUBLIC_ADDR = '10.252.10.2';
const mode = process.argv[2];
let failed = 0;

function request(url, headers = {}) {
  const lib = url.startsWith('https:') ? https : http;
  return new Promise((resolve) => {
    const req = lib.get(url, { headers, timeout: 3000 }, (res) => { res.resume(); resolve(String(res.statusCode)); });
    req.on('timeout', () => { req.destroy(); resolve('unreachable (timeout)'); });
    req.on('error', (e) => resolve(`unreachable (${e.code || e.message})`));
  });
}

async function expect(name, url, headers, want) {
  const got = await request(url, headers);
  const ok = want === 'unreachable' ? got.startsWith('unreachable') : got === want;
  if (!ok) failed += 1;
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}  [${got}]`);
}

(async () => {
  if (mode === 'orchestrator') {
    const internal = 'http://workload-a-gateway:8788/internal/ping';
    await expect('internal listener refuses a request without the key', internal, {}, '401');
    await expect('internal listener ignores a forged identity header', internal,
      { 'Tailscale-User-Login': process.env.OWNER_LOGIN }, '401');
    await expect('internal listener accepts the shared key', internal,
      { 'X-Internal-Key': process.env.INTERNAL_KEY }, '200');
    await expect('tailnet-facing listener is unreachable by its address',
      `http://${GW_PUBLIC_ADDR}:8787/healthz`, {}, 'unreachable');
    await expect('tailnet-facing listener is unreachable by name',
      'http://workload-a-gateway:8787/healthz', {}, 'unreachable');
    await expect('workload B is unreachable (no shared network)',
      'http://workload-b:8932/api/health', {}, 'unreachable');
  } else if (mode === 'internal-only') {
    await expect('internal network has no route to the internet',
      'https://example.com/', {}, 'unreachable');
    await expect('internal network still reaches the gateway internal listener',
      'http://workload-a-gateway:8788/internal/ping', {}, '401');
  } else {
    console.error('mode: orchestrator or internal-only'); process.exit(2);
  }
  process.exit(failed ? 1 : 0);
})();
