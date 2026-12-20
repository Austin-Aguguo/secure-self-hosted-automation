# Architecture diagrams

| Diagram | For | Source | Light | Dark |
|---|---|---|---|---|
| System overview | Anyone; readable in seconds | [system-overview.mmd](system-overview.mmd) | [svg](system-overview.svg) | [svg](system-overview-dark.svg) |
| Network topology | Technical reviewers | [network-topology.mmd](network-topology.mmd) | [svg](network-topology.svg) | [svg](network-topology-dark.svg) |
| Backup and disaster recovery | Technical and risk reviewers | [disaster-recovery.mmd](disaster-recovery.mmd) | [svg](disaster-recovery.svg) | [svg](disaster-recovery-dark.svg) |

The `.mmd` files hold structure only. Colours come from [themes/](themes/), so one source renders
for both GitHub light and dark mode. Every element is drawn from the platform's build record, and
every blocked path in the topology diagram was tested ([evidence](../evidence/access-and-isolation.md)).

## Re-render

```bash
npm install -g @mermaid-js/mermaid-cli@12.2.0
bash architecture/render.sh
```

The script renders each diagram twice and stamps each SVG with its real pixel size, so GitHub
shows it at natural size or scaled down to the column, never stretched. Labels are plain SVG text,
not embedded HTML, so they render inside an image tag.

## Readability check (20 Dec 2026)
Each SVG was loaded through an `<img>` tag at an 880-pixel README column on GitHub's light and dark
page colours. Smallest effective label size: system overview 15 px (shown at natural size),
disaster recovery about 12 px, network topology about 11 px. The two detailed diagrams open at
full size when selected.
