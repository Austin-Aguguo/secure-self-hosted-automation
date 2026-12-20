# ADR 0013: Scale up only on a demonstrated bottleneck

**Status:** accepted · **Decided:** October 2026

## Decision
The upgrade path is fixed in advance and unfunded until needed: RAM to 8 GB first, then an SSD.
Neither is bought until a measured bottleneck appears. Each new container must state its need
and have its memory measured after deployment; the memory-heavy jobs are scheduled apart.

## Consequences
- No capacity upgrade has been made. The one hardware change recorded is a USB wireless
  adapter that replaced a faulty built-in card: a repair, not added capacity.
- Memory is measured at each change ([evidence](../../evidence/resource-utilisation.md)).
- The trigger for an upgrade is evidence, not anticipation; see
  [resource and cost governance](../governance/resource-and-cost.md).
