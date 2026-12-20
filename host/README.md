# Host hardening

Settings applied to the Debian 13 host. All are **reconstructed** from the build record unless
marked otherwise ([provenance](../docs/provenance.md)).

| File | Install to | Purpose |
|---|---|---|
| [sshd_config.d/10-key-only.conf](sshd_config.d/10-key-only.conf) | `/etc/ssh/sshd_config.d/` | Key-only SSH |
| [logind.conf.d/lid.conf](logind.conf.d/lid.conf) | `/etc/systemd/logind.conf.d/` | Keep running with the lid closed |
| [zramswap](zramswap) | `/etc/default/zramswap` | Compressed RAM swap ahead of disk swap |
| [docker-daemon.json](docker-daemon.json) | `/etc/docker/daemon.json` | Docker log rotation, 10 MB × 3 |
| [journald.conf.d/size.conf](journald.conf.d/size.conf) | `/etc/systemd/journald.conf.d/` | System journal capped at 200 MB |
| [apt/52unattended-upgrades-local](apt/52unattended-upgrades-local) | `/etc/apt/apt.conf.d/` | Automatic reboot after security updates that need one |
| [modprobe.d/blacklist-failed-nic.conf](modprobe.d/blacklist-failed-nic.conf) | `/etc/modprobe.d/` | Pattern for blocking a failed device's driver (illustrative) |

Also part of the host baseline, recorded but not published as files: root login disabled (use
`sudo`); the operator outside the `docker` group; time sync on; network configured with
`ifupdown` and `wpa_supplicant` (mode 600), wireless power saving off, the wired port preferred
whenever it is connected. The network files are not published because they contain hardware
addresses and network credentials.
