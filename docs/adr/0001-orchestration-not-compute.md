# ADR 0001: Orchestration, not compute

**Status:** accepted · **Decided:** October 2026

## Context
The host is a repurposed laptop: a Celeron N3060 with 4 GB of RAM (3.7 GiB usable) and a
spinning disk. The workloads it serves move data between services and use language models.

## Decision
The platform orchestrates and never computes. It calls external AI APIs and runs no models,
and no bulk embeddings, locally. RAM is treated as the governing budget: nothing is added
without a demonstrated need and a memory measurement.

## Alternatives
- *Run small local models.* Not viable on this CPU and RAM; noted here, not trialled.
- *Buy hardware first.* Deferred; see [ADR 0013](0013-scale-on-demonstrated-need.md).

## Consequences
- Idle memory stayed between about 1.0 and 1.25 GiB used across every measurement, with four
  containers ([evidence](../../evidence/resource-utilisation.md)).
- Every AI feature depends on a third-party processor. The risk moves from compute capacity to
  vendor governance: key scoping, spend caps and the provider's data-use terms
  ([third-party risk](../governance/third-party-risk.md)).
- Heavy jobs must be scheduled apart and batched ([resource governance](../governance/resource-and-cost.md)).
