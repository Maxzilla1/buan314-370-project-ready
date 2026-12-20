# Prompt 7.4 drafts: try out an interaction before building it

*Filled in 2026-12-20 by Claude Code from `documentation/proposal.md`, `documentation/eda_plan.md`, `documentation/codebook.md` and the saved figures. Nothing here is an interpretation.*

**Still to be written by the student:**
- In each draft, the part marked **[YOUR CHOICE]**: what a reader exploring the figure would want to do. This is your judgment, and none of the three documents says it. The course offers four options. Each draft lists which ones the figure's variables allow, as a fact about the variables, not a recommendation.
- Which figure, or figures, to try. Prompt 7.4 is one figure at a time, so one draft is given per figure.

**Filled from the sources:**
- **Figure number and what it shows:** from the figure files and the EDA plan's variables and chart forms. Labels and units are from the codebook.
- **Language:** R, from the project rules in `CLAUDE.md` ("R for all data work, analysis, models and figures").

---

## Correlation heat map (Part 6, `output/figures/correlation_heatmap.png`)

> **Context** Figure correlation heat map shows the Pearson correlation between every pair of the 32 numeric and 0/1 variables in the processed data (2,800 drafted players; 482 to 2,800 rows per pair), with each value printed and a color scale centered on zero. I think a reader exploring it would want to **[YOUR CHOICE]**. I want to find out whether that interaction is worth building before I build it into my HTML report.
>
> **Ask** Make a quick trial version with whatever interactive plotting library is fastest in R, and open it for me.
>
> **Constraints** This is a trial, not a deliverable: save it in the scratch folder that Git ignores, and do not polish it. Tell me in two sentences what the interaction lets a reader learn that the static figure does not.
>
> **Verify** Name one question from my exploration plan that the interaction answers faster than the static figure. If you cannot, say so.

Options the variables allow:
- Possible: see which point (cell) is which; zoom into a region (32 × 32 = 1,024 cells).
- Not possible from this figure: compare chosen groups (it has no grouping variable); step through time (no `draft_year`).

## Figure 2 (`output/figures/fig02_players_by_round_and_group.png`)

> **Context** Figure 2 shows the number of drafted players in each draft round for all position groups, and in each round for each of the nine position groups (QB, RB, WR, TE, OL, DL, LB, DB, special teams), as bar charts (2,800 drafted players, 2009–2019). I think a reader exploring it would want to **[YOUR CHOICE]**. I want to find out whether that interaction is worth building before I build it into my HTML report.
>
> **Ask** Make a quick trial version with whatever interactive plotting library is fastest in R, and open it for me.
>
> **Constraints** This is a trial, not a deliverable: save it in the scratch folder that Git ignores, and do not polish it. Tell me in two sentences what the interaction lets a reader learn that the static figure does not.
>
> **Verify** Name one question from my exploration plan that the interaction answers faster than the static figure. If you cannot, say so.

Options the variables allow:
- Possible: see which point (bar) is which; compare chosen groups (`position_group`; side of the ball is in the data but not in this figure).
- Not useful: zoom into a region, because there are only 7 + 63 bars.
- Not possible from this figure: step through time (no `draft_year`).

## Figure 3 (`output/figures/fig03_wav_by_round.png`)

> **Context** Figure 3 shows weighted career Approximate Value (wAV, in AV points) by draft round as a box plot per round, with each round's mean and the change in the mean from the round before (all drafts 2009–2019, 2,558 players with a wAV). I think a reader exploring it would want to **[YOUR CHOICE]**. I want to find out whether that interaction is worth building before I build it into my HTML report.
>
> **Ask** Make a quick trial version with whatever interactive plotting library is fastest in R, and open it for me.
>
> **Constraints** This is a trial, not a deliverable: save it in the scratch folder that Git ignores, and do not polish it. Tell me in two sentences what the interaction lets a reader learn that the static figure does not.
>
> **Verify** Name one question from my exploration plan that the interaction answers faster than the static figure. If you cannot, say so.

Options the variables allow:
- Possible: see which point is which (the dots beyond the whiskers are single players); zoom into a region (most boxes sit between 0 and 60 AV points).
- Possible only by adding a variable that is in the data but not in this figure: compare chosen groups (`position_group` or `comparison_period`); step through time (`draft_year`).

## Figure 6 (`output/figures/fig06_group_avg_wav_heatmap.png`)

> **Context** Figure 6 shows the average wAV of similar players (same round and position group, drafted 2009–2016; AV points) for each position group and draft round as a heat map, each tile labelled with the average and the number of players behind it (1,852 players drafted 2009–2016 with a wAV). I think a reader exploring it would want to **[YOUR CHOICE]**. I want to find out whether that interaction is worth building before I build it into my HTML report.
>
> **Ask** Make a quick trial version with whatever interactive plotting library is fastest in R, and open it for me.
>
> **Constraints** This is a trial, not a deliverable: save it in the scratch folder that Git ignores, and do not polish it. Tell me in two sentences what the interaction lets a reader learn that the static figure does not.
>
> **Verify** Name one question from my exploration plan that the interaction answers faster than the static figure. If you cannot, say so.

Options the variables allow:
- Possible: see which point (tile) is which; compare chosen groups (`position_group`).
- Not useful: zoom into a region, because there are only 63 tiles.
- Not possible from this figure: step through time (the averages cover 2009–2016 as one block).

## Figure 9 (`output/figures/fig09_spread_and_cv_by_round.png`)

> **Context** Figure 9 shows wAV minus the similar-player average (AV points) by draft round as a box plot per round, with each round's standard deviation, its coefficient of variation (standard deviation ÷ mean wAV) and its mean wAV (all drafts 2009–2019, 2,558 players with a wAV). I think a reader exploring it would want to **[YOUR CHOICE]**. I want to find out whether that interaction is worth building before I build it into my HTML report.
>
> **Ask** Make a quick trial version with whatever interactive plotting library is fastest in R, and open it for me.
>
> **Constraints** This is a trial, not a deliverable: save it in the scratch folder that Git ignores, and do not polish it. Tell me in two sentences what the interaction lets a reader learn that the static figure does not.
>
> **Verify** Name one question from my exploration plan that the interaction answers faster than the static figure. If you cannot, say so.

Options the variables allow:
- Possible: see which point is which (the dots beyond the whiskers are single players); zoom into a region (the boxes sit between about −20 and +15 AV points).
- Possible only by adding a variable that is in the data but not in this figure: compare chosen groups (`position_group` or `comparison_period`); step through time (`draft_year`).

## Figure 10 (`output/figures/fig10_round_to_round_change_by_group.png`)

> **Context** Figure 10 shows, for each position group, the average wAV of similar players (drafted 2009–2016) in each round minus the average in the next round (AV points), as a dot plot with one panel per position group and dots sized by the number of players behind the smaller of the two averages. I think a reader exploring it would want to **[YOUR CHOICE]**. I want to find out whether that interaction is worth building before I build it into my HTML report.
>
> **Ask** Make a quick trial version with whatever interactive plotting library is fastest in R, and open it for me.
>
> **Constraints** This is a trial, not a deliverable: save it in the scratch folder that Git ignores, and do not polish it. Tell me in two sentences what the interaction lets a reader learn that the static figure does not.
>
> **Verify** Name one question from my exploration plan that the interaction answers faster than the static figure. If you cannot, say so.

Options the variables allow:
- Possible: see which point is which; compare chosen groups (`position_group`, for example two groups overlaid on one scale).
- Not useful: zoom into a region, because there are only 53 dots.
- Not possible from this figure: step through time (the averages cover 2009–2016 as one block).

---

## Notes on these drafts

- **Placeholder title:** figure 10's title is still a placeholder; it needs your finding sentence. This doesn't change the prompt.
- **Prompt 7.5:**
  - **Can be filled from the proposal:** [ROLE] is "NFL general manager (GM)".
  - **Can't be filled yet:** [LIST] needs the interactions you decide are worth building after trying them with Prompt 7.4.
