# Demonstrating a headless platform

The platform has no graphical interface and is administered over SSH from PowerShell. These
demonstrations keep it that way: real terminals, real results, no dashboard built for show.

Every scene is labelled **Live** (the real server) or **Sandbox** (the disposable synthetic copy
in [sandbox/](sandbox/)). Say which one the viewer is watching, on screen. Anything that would
expose a tenant's data or a live identifier is shown in the sandbox instead.

## 1. Recruiter cut: 60–90 seconds

One idea per scene, one caption per scene, no narration needed.

| Time | Scene | Source | On screen | Caption |
|---|---|---|---|---|
| 0:00–0:08 | The machine | Photo or 3-second clip | The laptop, lid closed, on its shelf. No labels or serial plate visible | "This is the server: an old 4 GB laptop." |
| 0:08–0:20 | What it runs | Live | `free -h` then `docker stats --no-stream` with neutral names | "Four isolated services. About 1 GB of RAM used." |
| 0:20–0:32 | How it is shaped | Diagram | System overview diagram, slow zoom from the access gate to the fenced workloads | "Private by default. One public door, and it's locked." |
| 0:32–0:46 | The locked door | Live | PowerShell, overlay network off: site root 404, admin API 404, webhook without its secret 403. Overlay on: the editor answers | "Only what should answer, answers." |
| 0:46–0:60 | Isolation, proved | Sandbox | `run-checks.sh`: forged identity refused (401), other workload unreachable, internal network has no route out | "Each workload is fenced off, and the fences are tested." |
| 0:60–0:72 | Data integrity | Sandbox | The access suite: "even the owner cannot update history"; "permission denied" lines; `passed: 27 failed: 0` | "History can't be rewritten. Not even by the owner." |
| 0:72–0:84 | Recovery | Live | Restore test ending in `PASS restored folder identical to live, byte for byte` | "Backups are encrypted, and restores are tested." |
| 0:84–0:90 | Close | Text card | Repository link; "0 open router ports · 4 restore tests passed · 18 releases, each with a rollback path" | "Secure Self-Hosted Automation Platform. Designed, built and run by Austin Aguguo." |

Keep the closing numbers exactly as the [evidence](../evidence/) supports them. If a new restore
test passes, update the count; never round up.

## 2. Interviewer walkthrough: 12–15 minutes

| Minutes | Topic | Show | Talking points | Likely questions |
|---|---|---|---|---|
| 0–2 | Constraints | The machine; `free -h`; `swapon --show` | Orchestration, not compute; RAM as a budget; zram before disk | Why not a cloud VM? What happens at the memory limit? |
| 2–5 | Ingress and identity | Topology diagram; PowerShell exposure checks | No router ports is not the same as no public exposure; one public path; Serve replaces identity headers | What if a webhook forgets its header check? (R04) |
| 5–7 | The trust boundary | [ADR 0006](../docs/adr/0006-dual-listener-gateway.md); sandbox probe output | Two listeners, two networks, one container; `internal: true`; fixed addresses outside `ip_range` | Why not a source-IP check? What can the host itself still do? (R03) |
| 7–9 | Database governance | [40-grants.sql](../postgres/tenant-template/40-grants.sql); the access suite | Owner without login; column grants hide credentials; append-only triggers; tests that can fail | How would you change a guarded row legitimately? (the 2 Dec clean-up) |
| 9–11 | Recovery | DR diagram; restore-test run or its recorded result | Public-key backups: the host can't read its own backups; key custody; restore into a no-network container | What is your recovery time? (honestly: not yet measured) |
| 11–13 | Change control | [release-assurance.md](../evidence/release-assurance.md); `guarded-deploy.sh` | Gates written before the build; the guard stopping two releases; the stale process caught by a negative test | Who reviews your changes? (the owner; no second reviewer) |
| 13–15 | Judgement | [Risk register](../docs/governance/risk-register.md); [verification gaps](../evidence/verification-gaps.md) | What was accepted and why; what is not yet proven | What would you do first with more budget? |

## 3. Safe command sequence
See [safe-commands.md](safe-commands.md): read-only commands for the live server, the PowerShell
exposure checks, and the sandbox, each with what it reveals.

## 4. Recording and sanitising

**Before recording**
- Use a fresh terminal profile with a neutral title. Windows Terminal shows the SSH target in the
  tab title by default: set a fixed title.
- Connect with an SSH host alias (`ssh platform`) defined in your SSH config, so no address or
  username is ever typed on screen.
- On the server, start a recording shell with a neutral prompt:
  `PS1='operator@platform-node:~$ '`. In PowerShell: `function prompt { 'PS> ' }`.
- Put the real node name in a variable before you start (`$N = '...'`), then type `$N` on camera.
- Real container and service names reveal the tenants. Pipe name-bearing output through a
  private `sed` mapping kept on the server (for example `demo-names.sed`) through a shell
  function defined off-camera. The mapping file never appears on screen or in this repository.
- Turn off notifications; close the browser, password manager and anything else on screen;
  clear the clipboard.
- Use 1920×1080, a terminal font of at least 18 pt, and about 100 × 28 characters.

**Never run on camera**
`cat .env`, `env`, `printenv`, `docker compose config` (without `--quiet`), `docker logs`,
`docker inspect` without a `--format`, `tailscale status`, `tailscale serve status`, `ip a`,
`ip route`, `systemctl list-timers` (shows the maintenance window), `journalctl` without a filter,
`rclone config`, and anything that prints a URL containing the node's real name.

**After recording**
- Watch every frame at full resolution before publishing, including scroll-back.
- Strip metadata: `exiftool -all= file.mp4` (and from every screenshot and GIF).
- Run the repository's identifier scan over any transcript or caption file:
  `python3 tests/portfolio/scan_secrets.py`, with your private deny-list in `PRIVATE_DENYLIST`.
- Name files neutrally (`demo-recruiter.mp4`, not a name containing the host or a date-time stamp).

**Formats**
- GitHub README: an MP4 under 10 MB dragged into the README editor, or a GIF under 5 MB.
- LinkedIn: the 60–90 second MP4 with burned-in captions (most viewers watch muted).
- CV: a link to the repository, not a video.
- Terminal-only clips: `asciinema` (from WSL on Windows) records text, not pixels, so it can be
  edited for sanitisation and rendered to SVG; review the `.cast` file as text before sharing.

## 5. Strongest visual evidence to capture

1. The physical laptop, lid closed, no labels visible.
2. `free -h` and `docker stats --no-stream` at idle, names neutralised.
3. A split screen of the exposure checks: overlay off (404, 404, 403) and overlay on (200).
4. The sandbox `run-checks.sh` output ending in `ALL SANDBOX CHECKS PASSED` (fully synthetic and
   safe to show uncropped).
5. The green GitHub Actions run for this repository, once it exists.
6. A live restore test ending in `PASS`.
7. The reboot gate output a few minutes after `sudo reboot`.
8. The three architecture diagrams.

Avoid: dashboards of the uptime monitor or the orchestrator editor (they show job names and
schedules), and any screen of the password manager.
