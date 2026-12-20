# ADR 0011: An alerting path independent of every tenant

**Status:** accepted · **Decided:** October 2026 · **Tested:** 7 October 2026

## Context
Failures must reach the owner even when a tenant's own integrations are broken or being
changed. A flood of alerts during a monitoring outage would train the owner to ignore them.

## Decision
- **Dead-man's switch:** a scheduled heartbeat pings an external uptime monitor every five
  minutes; silence produces an alert. The backup job pings its own check at start, success and
  failure. Scheduled tenant jobs each ping their own check.
- **Failure alerts:** a dedicated error workflow sends failures to a messaging bot used for
  nothing else, with its own credential, separate from any tenant's bot.
- The error workflow is attached to tenant workflows but **not** to the heartbeat. If the monitor
  or the connection blipped, the heartbeat would fail every five minutes and flood the channel;
  the dead-man's switch already reports that case.
- The error workflow must stay published, or every workflow that points at it loses alerts silently.

## Consequences
- Tested: stopping the orchestrator produced a down alert after about ten minutes and a recovery
  message on restart; a deliberately failing published workflow raised an alert within seconds
  ([evidence](../../evidence/reboot-recovery.md)).
- Alerts include the failing step's error text, which could carry data; recorded in the
  [risk register](../governance/risk-register.md).
- Error workflows fire only for runs started by a trigger, never for manual runs; tests must use
  a published throwaway workflow.
