# Safe command sequence

Commands for demonstrating the platform without changing it. Read [demo/README.md](README.md)
section 4 first: several of these print names that must be neutralised before recording.

**Live** commands are read-only. Nothing here restarts, edits or deploys anything.

## Live: on the server, over SSH

| # | Command | Shows | Before recording |
|---|---|---|---|
| 1 | `uptime -p` | How long it has run unattended | Safe |
| 2 | `free -h` | Host memory: used and available | Safe |
| 3 | `sudo swapon --show` | zram at priority 100, disk swap at −2 | Safe |
| 4 | `sudo docker compose -f "$P/compose.yml" ps --format 'table {{.Service}}\t{{.Status}}'` | Every service up and healthy | Service names: neutralise |
| 5 | `sudo docker stats --no-stream --format 'table {{.Name}}\t{{.MemUsage}}\t{{.CPUPerc}}'` | Per-container memory against the 128 MB caps | Container names: neutralise |
| 6 | `ss -Hltn \| awk '{print $4}' \| sort -u` | Published ports listen on 127.0.0.1 only | Safe (port numbers only) |
| 7 | `sudo docker inspect --format '{{.Config.User}} ro={{.HostConfig.ReadonlyRootfs}} caps={{.HostConfig.CapDrop}} mem={{.HostConfig.Memory}}' <container>` | The hardening baseline | Container name: use a variable |
| 8 | `bash tests/gates/02-host-bindings.sh` | Loopback-only bindings, PASS lines | Safe |
| 9 | `bash tests/gates/05-container-hardening.sh` | Hardening baseline, PASS lines | Set `HARDENED_SERVICES` off camera; neutralise names |
| 10 | `bash tests/gates/06-after-reboot.sh` | Recovery after a reboot, memory | Neutralise names; run only after a planned reboot |
| 11 | `backup/restore-test.sh files <copy of newest archive> "$WB_DATA"` | Byte-for-byte restore | Rename the downloaded archive first; set `$WB_DATA` off camera; the key prompt is hidden |

`$P` and `$WB_DATA` are set before recording so that real paths never appear.

## Live: from PowerShell on the admin PC

Set the node name first, off camera: `$N = '<node>.<tailnet>.ts.net'`.

```powershell
# Overlay network OFF (public internet view)
curl.exe -s -o NUL -w "%{http_code}`n" "https://$N/"                 # 404
curl.exe -s -o NUL -w "%{http_code}`n" "https://$N/rest/settings"    # 404
curl.exe -s -o NUL -w "%{http_code}`n" -X POST "https://$N/webhook/<throwaway-path>"   # 403
curl.exe -s -o NUL -m 8 -w "%{http_code}`n" "https://${N}:8443/"     # 000: no answer

# Overlay network ON (tailnet view)
curl.exe -s -o NUL -w "%{http_code}`n" "https://${N}:8443/"          # 200
```

The `403` check needs a published throwaway webhook that requires a header. Create it before
recording and delete it, with its credential, before the nightly configuration snapshot.

## Sandbox: on any machine with Docker

```bash
bash demo/sandbox/run-checks.sh
```

Fully synthetic: every name and credential in it is a published dummy. Safe to record uncropped.
