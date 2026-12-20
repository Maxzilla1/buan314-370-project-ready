# Interactive plan for the HTML report (`docs/index.html`)

*Written 2026-12-20 with Prompt 7.5. This is a plan only; nothing has been built.*

## Inputs

- **Decision-maker:** an NFL general manager (proposal).
- **Interactions worth building, from the student's Prompt 7.4 trials:**
  - figure 6: see which tile is which
  - figure 9: zoom
  - figure 10: compare chosen groups and see which is which

  The trials are in `scratch/` (git-ignored).
- **Report figures:** the six figures saved by the scripts (table below). `style_sample` and `style_palette_cvd_check` only check the palette and are not report figures.
- **How figures are drawn:** every figure is redrawn in the page's own CSS and JavaScript, with no libraries from the web (CLAUDE.md). Colors come from `output/figure_colors.css`.
- **How data reach the page:** a future numbered script would write the rows and summaries listed below into the page as embedded JSON. Every summary table named here already exists in `output/tables/`.

## Plan

| View | Sub-question it serves | Static or interactive in the page | What the reader can do | What changes on screen | Rows or summary tables it needs (data points) |
|---|---|---|---|---|---|
| Correlation heat map | Part 6 correlation screen (not one of the EDA plan's sub-questions) | Static | Read the printed values | Nothing | `output/tables/correlation_matrix.csv` (32 × 32 = 1,024 cells; 496 distinct pairs) and `correlation_rows_used.csv` for the caption's range of rows (482–2,800) |
| Figure 2: players by round and position group | 2 | Static | Read the bars and their labels | Nothing | `output/tables/fig02_players_by_round_and_group.csv`: 9 groups × 7 rounds plus 7 round totals = 70 bars, counted from all 2,800 rows |
| Figure 3: wAV by draft round | 3 | Static | Read the boxes, means and round-to-round changes | Nothing | `output/tables/fig03_wav_by_round.csv` (7 rows: quartiles, whisker ends, mean, change from the round before) plus the 117 players beyond the whiskers (`round`, `wav` only). That's 7 boxes + 117 points instead of all 2,558 values; nothing drawn is lost, because the box plot shows only these. |
| Figure 6: average wAV of similar players by group and round | 6 (the extra hover details also serve 11 and 10) | Interactive: hover | Point at a tile | A tooltip shows group and round, average and median wAV, players behind the average (with the under-30 flag), players drafted 2009–2016 in that cell and how many have no wAV and are left out, and the change from the round before | `output/tables/fig06_group_avg_wav_heatmap.csv` (63 tiles: average, players, flag) and `q06_wav_by_round_and_group.csv` (players drafted, missing, median for the same 63 cells). 63 tiles. |
| Figure 9: spread around the similar-player average, and coefficient of variation | 9 | Interactive: zoom, plus hover | Drag a rectangle to zoom into chosen rounds, double-click to zoom out, point at a box or bar | The box panel and the coefficient panel zoom to the same rounds; a tooltip shows a box's quartiles, median and whisker ends, or a bar's coefficient (4 decimals) with its standard deviation, mean wAV and players | `output/tables/fig09_spread_and_cv_by_round.csv` (7 rows) plus the 122 players beyond the whiskers (`round`, `wav_vs_group` only). That's 7 boxes + 122 points + 7 bars instead of all 2,558 values; nothing drawn is lost. |
| Figure 10: change in the similar-player average from round to round | 10 | Interactive: show and hide groups, plus hover | Click position groups on or off (all nine shown at the start), point at a dot | Only the chosen groups are drawn, overlaid on one scale that rescales to them; a tooltip shows the group, the pair of rounds, the change, and both averages with their players | `output/tables/fig10_round_to_round_change_by_group.csv`: 53 dots (9 groups × 6 pairs, less special teams 1–2, which has no round 1 players) |
| **Explorer:** one round and position group at a time | 6, 9 and 10 together (the similar-player average, the spread around it, and the change from moving up or down one round) | Interactive: two controls | Choose a position group and a draft round | A strip chart of each chosen player's wAV, with the similar-player average marked, plus a summary table (below) | The 2,037 rows with `comparison_period` = TRUE (players drafted 2009–2016), columns `round`, `position_group`, `wav`, `wav_vs_group`, `group_avg_wav`, `group_n`. 2,037 rows, under 5,000, so no sample is needed; each chart shows at most 70 players (DB, round 7). |

### Explorer details

**Two controls:**
1. **Position group:** a drop-down with the nine groups in the order of figures 6 and 10 (QB, RB, WR, TE, OL, DL, LB, DB, Special teams). Starting value: **QB**, the first in that order.
2. **Draft round:** buttons 1 to 7. Starting value: **Round 1**.

**What updates when either control changes:**

- **Chart:** one dot per player drafted 2009–2016 in that round and position group, at their wAV, with a line at the similar-player average (`group_avg_wav`). Players with no wAV are counted in the table but not drawn.
- **Summary table**, for the chosen round and the rounds just above and below it:

| Summary row | Comes from |
|---|---|
| Players drafted 2009–2016 (n) | count of rows |
| Players with a wAV (n), and with no wAV (n) | `wav` present or missing |
| Average wAV of similar players (AV points), with the under-30 flag | `group_avg_wav`, `group_n` |
| Median wAV | `wav` |
| Standard deviation of wAV minus the similar-player average | `wav_vs_group` |
| Players above the average (n and % of players with a wAV) | `wav_vs_group` > 0 |
| Change in the average from one round earlier and to one round later (AV points) | `group_avg_wav` of the neighbouring rounds, as in figure 10 |

**Checks for the explorer:**

- With QB and round 1 chosen, the table must match figure 6's tile: 47.27 from 22 players.
- With QB and rounds 1 to 2 chosen, the change must match figure 10's dot: 3.27.
- Special teams in round 1 has no players; the explorer must say so instead of showing an empty chart.

## Reason for each interaction (one sentence each)

- **Figure 6, hover:** the reader can see, for any one of 63 tiles, the median, the players left out for having no wAV and the change from the round before, without printing four more numbers in every tile.
- **Figure 9, zoom:** the later rounds' boxes are squashed near 0 at full scale, and zooming spreads them out so their quartiles and medians can be read, with the coefficient bars following the same rounds.
- **Figure 10, show and hide groups:** a general manager weighing one position against another can put just those groups on one scale, instead of comparing dots across separate panels.
- **Explorer:** a general manager deciding whether to trade up or down can pick the round and position of a pick and see, in one place, the average and spread for similar players and how both compare with the round above and below.

## Flags: views that could be shown as well without the interaction

- **Figure 9, zoom: flagged.** Most of what the zoom reveals is the quartiles and medians of rounds 4–7. A small static table of quartiles and interquartile range per round, which is already in `fig09_spread_and_cv_by_round.csv`, would show this as well. The zoom mainly saves reading a table.
- **Figure 6, hover: partly flagged.** The extra numbers could go in a static table under the heat map, as `q06_wav_by_round_and_group.csv` already holds them. The hover keeps them tied to the tile, but a 63-row table would carry the same information.
- **Figure 10, show and hide groups: not flagged.** The static figure keeps groups in separate panels on a shared scale, so overlaying two chosen groups has no static equivalent short of drawing every pair.
- **Explorer: not flagged.** It combines three summaries for any one of 62 round-and-group cells. A static version would need 62 tables.

## Coverage check

| Report figure (`output/figures/`) | In the plan |
|---|---|
| `correlation_heatmap` | Yes, static |
| `fig02_players_by_round_and_group` | Yes, static |
| `fig03_wav_by_round` | Yes, static |
| `fig06_group_avg_wav_heatmap` | Yes, interactive |
| `fig09_spread_and_cv_by_round` | Yes, interactive |
| `fig10_round_to_round_change_by_group` | Yes, interactive |

No report figure is missing from the plan: 6 of 6 are listed, and 3 are interactive.

## Open items, all for the student to decide

- **Sub-questions 11 and 12 have no figure yet.** The EDA plan names chart forms for them (a stacked bar chart and a line chart). If they're added to the report, they need rows here.
- **Figure 10 needs position-group colors.** The project style has no fixed colors for the nine position groups, so building figure 10's show-and-hide view needs a nine-color palette, checked for color-vision deficiency like the others.
- **Titles:**
  - Figure 10's title is still a placeholder.
  - Figure 9's title has two round numbers that don't match the table ("round 5 with 0.97", "round 6 with 0.77").
  - The HTML titles should match the final static titles.
- **Sign of the change:** figure 6's hover trial showed the change as later round minus earlier round, the opposite sign from figure 10 and the q10 table. The plan above uses earlier minus later throughout, as in figure 10.
