# Compose

[compose.yml](compose.yml) declares every service on the platform. It is **reconstructed**: rebuilt
from the written record of the deployed file, with every setting traceable to that record and
names generalised. It is not a copy of the live file ([provenance](../docs/provenance.md)).

## Service matrix

| Service | Image pinning | Networks | Published | Hardening baseline | Limits | Health |
|---|---|---|---|---|---|---|
| `postgres` | `pg17` image line | `default`, `wa_internal` | Never | No (stock image) | `shared_buffers=128MB`, `max_connections=50` | Docker healthcheck |
| `n8n` | Exact version | `default`, `wa_internal` | `127.0.0.1:5678` | No (stock image) | 5 concurrent production runs | External heartbeat |
| `workload-a-gateway` | Exact Node 24 release | `wa_public`, `wa_internal` | `127.0.0.1:8787` | Yes | 128 MB, 0.5 CPU | Docker healthcheck + external check |
| `workload-b` | Exact Node 24 release | `wb` | `127.0.0.1:8932` | Yes | 128 MB, 0.5 CPU | Docker healthcheck only |

**Hardening baseline:** non-root user, read-only root filesystem, 8 MB `/tmp` in memory, all
Linux capabilities dropped, `no-new-privileges`, an init process, `restart: unless-stopped`.

## Validate

```bash
docker compose -f compose/compose.yml --env-file compose/.env.example config --quiet
```

Never run `docker compose config` without `--quiet` against a real `.env`: it prints every secret.

## Not in this folder
The workloads' code (`./workload-a-gateway`, `./workload-b`) and data live in their own
repositories and on the host; they are not published here.
