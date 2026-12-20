# Third-party service and dependency risk

Every outside service the platform depends on, what it receives, which credential reaches it,
and what happens if it fails. Services that tenants integrate with for their own purposes (for
example a tenant's SaaS data store) are out of scope here.

## Services

| Service | Purpose | Data it receives | Credential and scope | If it fails | Notes |
|---|---|---|---|---|---|
| Tailscale | Overlay network, device identity, TLS for Serve, public path through Funnel | Device and user identities; connection metadata; public webhook traffic to the node | Owner's account; node key on the host | Remote access and public webhooks stop; LAN console and LAN SSH still work | Only `/webhook/*` is public |
| Cloud storage (Google Drive, through rclone) | Off-site backup copies | Ciphertext only | OAuth token with the `drive.file` scope: only files the tool itself created | Off-site copy fails; the job pings the monitor's failure endpoint | The OAuth token is printed by one set-up screen; never screenshot it |
| GitHub (private repository) | Configuration snapshot: compose file, init scripts, gateway code, workflow exports | Configuration; workflow exports may contain monitoring URLs, endpoint paths and alert identifiers | Deploy key with write access to that one repository | Snapshot fails; the backup itself is unaffected | Must stay private (R15) |
| GitHub (workload repositories) | Source for read-only code clones | Nothing from the platform | Read-only deploy key per repository | No new releases; running code unaffected | |
| healthchecks.io | Dead-man's switch and per-job checks | Ping timing only | Secret ping URLs | No alerts: a silent failure mode | Ping URLs treated as secrets |
| Telegram | Failure alerts | Workflow name, failing step, error text, a link to the tailnet-only editor | Dedicated bot token, used for nothing else | Alerts not delivered | Error text could carry data (R09) |
| Password manager | Every secret, the backup private key, the orchestrator encryption key | All credentials | Owner's account | Rebuild and restore impossible without it | Key-person risk (R08, R14) |
| Web push services (Apple, Google, Microsoft, Mozilla) | Notifications to the owner's devices | Encrypted push messages limited to fixed phrases | Push signing key, in one container only | Notifications not delivered | Off-list text refused; off-list push hosts refused |
| Docker Hub | Images: orchestrator, PostgreSQL with pgvector, Node | Nothing from the platform | None (public pulls) | Upgrades blocked; running containers unaffected | Pinned by tag, not digest (R11) |
| Debian and Docker package repositories | Operating system and Docker Engine updates | Nothing from the platform | None | Security updates delayed | Unattended security updates |

## AI providers

Workload B calls an AI provider only when its user asks for a suggestion, sending the content
the user selected. The keys live only in that workload's container, and the workload enforces a
monthly spend cap of USD 2, computed from its own price settings; the provider's billing console
is the authoritative figure.

| Provider | Status | Terms position |
|---|---|---|
| Google (Gemini API) | Unbilled tier; selectable by the user per request, and the app's selected provider since 9 Dec 2026 | See below |
| Anthropic (Claude API) | Selectable by the user per request; the workload's default | Not reviewed in this record |

The workload's public demo is built and hosted separately, uses the Anthropic API only, and is out
of scope for this platform.

**Google Gemini API: terms as reviewed on 20 Dec 2026.** The Gemini API Additional Terms
currently published (effective 23 March 2026) state that:
- for users in the European Economic Area, Switzerland or the United Kingdom, the data-use terms
  for **Paid Services** apply to all Services, including unpaid quota. Under those terms Google
  does not use prompts or responses to improve its products, and logs them for a limited period
  to detect policy violations and for legal or regulatory disclosures;
- only Paid Services may be used when making API clients available to users in those regions;
- the API counts as a Paid Service only when used through a Cloud project with active billing;
- the services are for professional or business purposes, not consumer use.

**What this means for the platform.** The key is on the unbilled tier. Because of the regional
provision, the paid-tier data-use terms still apply: prompts and responses are not used to
improve Google's products. The platform's build record had noted only the general rule for unpaid
use, which does not reflect that provision. Whether a tool used only by its owner counts as an
API client "made available to users" is an open question of interpretation, tracked as R17 in the
[risk register](risk-register.md). Re-read the terms at the time of any change. Source: Google, *Gemini API Additional Terms of
Service*, ai.google.dev/terms (accessed 20 Dec 2026).

## Licences

| Component | Licence | Effect |
|---|---|---|
| n8n (orchestrator) | Sustainable Use License | Personal and internal business use permitted; offering it to others as a service is restricted (R16) |
| This repository's own scripts and documents | MIT | See [LICENSE](../../LICENSE) |
