# Server-down alert

The uptime monitor alerts when the heartbeat has been missing for about ten minutes. Since the
faulty wireless card was replaced, an alert means the host lost power or network, or the
orchestrator stopped.

1. **Check the router's device list.** Is the host connected?
2. **Not listed:** the host is off or has lost its network.
   - Check power. The laptop battery rides through short cuts; a long cut drains it.
   - If it is on but not connected, plug in the wired port: it is the emergency route and is
     preferred automatically when connected.
3. **Listed but unreachable over SSH:** log in on the host's own keyboard and screen.
   - `sudo docker compose -f /opt/platform/compose.yml ps` to see which service is down.
   - `sudo journalctl -b -p warning` for the reason.
4. **Reachable and every container running:** check the overlay network (`tailscale status`) and
   the monitor itself.
5. After recovery, run [tests/gates/06-after-reboot.sh](../../tests/gates/06-after-reboot.sh) and
   confirm the monitor shows the heartbeat again.

Testing the public route from the home PC: turn the overlay network off first, or the name
resolves to the private address. On Windows PowerShell use `curl.exe`, not `curl`.
