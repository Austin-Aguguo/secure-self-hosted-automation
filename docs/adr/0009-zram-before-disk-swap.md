# ADR 0009: Compressed RAM swap first, disk swap as a last resort

**Status:** accepted · **Decided:** October 2026

## Context
Short memory spikes are likely on 4 GB. The only disk is a spinning HDD; swapping to it on a
low-power CPU stalls the whole system.

## Decision
Use zram: compressed swap in RAM (zstd, sized at half of RAM, priority 100). Keep the installer's
4 GB disk swap at a lower priority (−2), so it is used only if zram is exhausted.

## Consequences
- Spikes are absorbed at the cost of some CPU for compression, which is cheap next to HDD latency.
- The disk swap remains as a safety net rather than being removed.
- Per-container memory caps ([ADR 0010](0010-pinned-stock-images-dependency-free.md)) keep a
  single workload from consuming the headroom. Configuration: [host/zramswap](../../host/zramswap).
