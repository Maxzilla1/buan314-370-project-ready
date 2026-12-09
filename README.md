# NFL Trading Picks and Draft Value

**Author:** Maxwell Ready
**Course:** BUAN 314-370, Final Project

An exploratory data analysis, written in R, of whether NFL draft picks deliver the value their slot implies, and what that means for trading picks up or down. Every number, table and figure can be rebuilt from the raw data by running one master script.

## Deliverables

| Deliverable | Link |
|---|---|
| Interactive report (GitHub Pages) | [ADD LINK] |
| Static report (PDF) | [ADD LINK] |
| Static report source (Overleaf) | [ADD LINK] |
| Presentation slides | [ADD LINK] |
| Presentation video recording | [ADD LINK] |
| Code repository (GitHub) | [ADD LINK] |

## Documentation

| File | What it holds |
|---|---|
| [Proposal](documentation/proposal.md) | Three problem statements and the viability scorecard |
| [Data provenance](documentation/data_provenance.md) | Where the data came from |
| [Data audit](documentation/data_audit.md) | What the raw data looked like before cleaning |
| [Codebook](documentation/codebook.md) | One row per variable |
| [Cleaning plan](documentation/cleaning_plan.md) | Proposed cleaning steps, options and the student's decisions |
| [EDA plan](documentation/eda_plan.md) | Sub-questions, summaries and charts planned for the analysis |
| [Wrangling log](documentation/wrangling_log.md) | One row per cleaning step |
| [Prompt log](documentation/prompt_log.md) | What was asked of the AI assistant and what came back |
| [Postmortem](documentation/postmortem.md) | Assessment of the AI assistant as a partner |

## Folder layout

```
├── README.md          this file
├── CLAUDE.md          standing rules for Claude Code
├── data/raw/          files exactly as downloaded; never edited
├── data/processed/    analysis-ready files written by the scripts
├── documentation/     proposal, provenance, audit, codebook, logs, postmortem
├── scripts/           numbered R scripts, run in order by one master script
├── output/tables/     summary tables
├── output/figures/    figures for the reports
├── report/static/     LaTeX source for Overleaf, and the compiled PDF
├── presentation/      slides and the link to the recording
└── docs/index.html    the interactive report (served by GitHub Pages)
```

## How to run it

[TO BE COMPLETED once the scripts exist.]

1. Install R and RStudio.
2. Open this folder in RStudio.
3. Run the master script in `scripts/`. It runs every numbered script in order and rebuilds `data/processed/`, `output/tables/` and `output/figures/`.
