# Deployment

| File | Pattern | Provenance |
|---|---|---|
| [guarded-deploy.sh](guarded-deploy.sh) | A workload that runs from a read-only Git clone: verify the approved commit, refuse anything that needs review, force-recreate, verify | reconstructed |
| [versioned-swap.sh](versioned-swap.sh) | A workload deployed as files: keep the running version beside the new one, swap, restart, one-command rollback | reconstructed |

Both are generalised from the scripts used on the live platform; the checks and their order match
the record, the text is new. Neither has been run in this exact form.

What the guard has caught on the live platform: [evidence/release-assurance.md](../evidence/release-assurance.md).
How to use them: [deploy-a-workload-release runbook](../docs/runbooks/deploy-a-workload-release.md).
