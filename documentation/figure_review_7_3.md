# Prompt 7.3: review of each report figure before changing it

*Written 2026-12-20 by Claude Code. Nothing has been changed.*

**What I checked against:** the course's figure standards and the four mapping questions in Part 7 of the project instructions.
**What I looked at:** each saved image in `output/figures/`, read as a critical reader.
**Intended comparison:** for each figure, the comparison you named when you asked for it. You didn't name one for the correlation heat map.

When you choose which problems to fix, the old and new versions will be shown side by side (Prompt 7.3, Verify).

---

## Correlation heat map (`correlation_heatmap`)

**Four questions**
1. **Axes:**
   - The same 32 variables run along both axes, in codebook order. This keeps related blocks together (passing, rushing, receiving, defense).
   - Neither axis is an outcome; this is suitable for a correlation matrix.
2. **Color, size, shape:**
   - Color carries the correlation, on a scale diverging from 0, which suits a numeric value from −1 to 1.
   - Size and shape aren't used.
3. **Panels or overlay:** one panel; suitable.
4. **Types:**
   - The 0/1 variables are coded as numbers, and the subtitle says so.
   - `round` is treated as a number. This is acceptable for an ordered count of rounds, but it is a category stored as a number.

**Problems, most serious first**
1. **Illegible at report size.** The figure is saved at 19 × 17 inches. At the report's 6.5-inch width, the printed values and axis labels shrink to about a third of their size. The reader can't read any cell value in the report or on a slide.
2. **The title names the variables, not a finding.** It breaks the first standard, and the reader isn't told what to look for. The title needs your own words.
3. **Pairs where one variable is calculated from the other aren't marked:**
   - `round`–`pick` (0.99)
   - the passing block (0.96–1.00)
   - `group_avg_wav`–`round` (−0.88)
   - `wav_vs_group`–`wav` (0.82)

   These are the darkest cells. A reader may take them as relationships found in the data, when they come from how the columns were built. The pairs file marks them; the figure doesn't.
4. **Grey "NA" cells aren't explained** in the legend or the caption. There are 4, for example `played_nfl_game` with `solo_tackles`. A reader may think data are missing, when the correlation can't be computed because one variable doesn't vary in the rows both share.
5. **Every pair appears twice** (above and below the diagonal), and the diagonal is all 1.00. This doubles the ink and the number of labels without adding information.

**Different chart form?** For the report, yes.
- A lower-triangle heat map limited to the variables used in your models would be legible at 6.5 inches.
- Alternatively, a sorted bar or dot chart of each variable's correlation with your two targets (`wav`, `starter_3plus`) would make "which variables go with the target" readable at a glance.
- The full matrix suits the interactive page better, where hovering gives the details.

---

## Figure 2 (`fig02_players_by_round_and_group`)

*Intended comparison: the total players in a round against the players in a position group in that round.*

**Four questions**
1. **Axes:** round (an ordered category) on x and count on y; suitable.
2. **Color, size, shape:**
   - Color repeats round, which is already on x, so it adds no variable. It does keep each round's color the same as in the other figures.
   - Size and shape aren't used.
3. **Panels or overlay:** position groups are wrapped into 9 panels, which suits 9 groups. The round totals get their own panel and scale.
4. **Types:** round keeps its order. The groups are in descending total order; that is a meaningful order.

**Problems, most serious first**
1. **The intended comparison isn't drawn.** The round total (0–500 scale, top panel) and each group's count (0–100 scale, separate panels) sit on different scales in different panels. To compare a group with its round total, the reader has to divide in their head; the figure never shows a group's share of a round.
2. **The group bars have no value labels,** and the gridlines are 50 players apart. The reader can't read exact counts (for example DL round 1 = 82 or QB round 1 = 33) from the picture, only estimate them.
3. **Side of the ball is missing.** Sub-question 2 asks about it, and your EDA plan lists it. The reader of this figure misses the offense, defense and special teams counts (1,343 / 1,411 / 46).
4. **The special teams panel is nearly empty** (0, 1, 1, 2 players in rounds 1–4). On the shared 0–100 scale those bars are invisible, so the reader can't tell 0 from 2.
5. **Dark-to-light round colors on a count chart** may be read as "darker = more players", which they don't mean.

**Different chart form?** Yes, for the comparison you named.
- **Option A:** a table-like heat map of counts (rounds × groups), with each cell labelled with its count and its % of the round, and the round totals as a margin row. This shows group-against-round directly.
- **Option B:** one stacked bar per round, split by position group. This needs a 9-color group palette, which is hard to keep readable under color-vision deficiency.
- **Different from your EDA plan:** the plan named "three bar charts (horizontal for position group, sorted by count)"; the figure differs from that.

---

## Figure 3 (`fig03_wav_by_round`)

*Intended comparison: the difference in wAV between each round.*

**Four questions**
1. **Axes:** round (an ordered category) on x and wAV, the outcome, on y; suitable.
2. **Color, size, shape:**
   - Color repeats round, as in figure 2.
   - Shape is fixed: a diamond marks the mean and dots mark players beyond the whiskers. No variable is mapped to shape.
   - Size isn't used.
3. **Panels or overlay:** one panel, with all rounds on one scale. That suits a direct round-to-round comparison.
4. **Types:** suitable. wAV is numeric on a continuous axis, and round keeps its order.

**Problems, most serious first**
1. **The number of players behind each box isn't shown.** The caption gives only the total (2,558). Your EDA plan says "n printed under each box", and your project rules require the count behind every average. The reader can't see that round 7's mean rests on 356 players and 109 missing.
2. **The "change in the mean" numbers sit inside the plot area at about 128 AV points.** A reader can mistake "−15.21" for a value on the wAV axis, or not connect it to the two rounds it compares.
3. **The y-axis runs to 140 because of a few players.** Most players are between 0 and 60, so the boxes for rounds 4–7 are squashed into the bottom sixth. The round-to-round differences you want seen are hardest to see exactly where they're smallest.
4. **The title says 35.69.** From the unrounded means, round 1 minus round 7 is 35.68; 35.69 comes from subtracting the rounded means. A reader checking against the labels (42.73 − 7.04 = 35.69) won't notice, but one checking against the table may.
5. **Values below 0 aren't explained.** The round 6 and 7 whiskers go below 0 (−4 and −1), and nothing explains that wAV can be negative. A reader may think it's an error.

**Different chart form?** Partly.
- For "the difference between rounds", a dot plot of each round's mean and median, with the round-to-round change printed between neighbouring dots, makes the step sizes the main thing seen.
- The box plot shows the spread, which that dot plot would lose. If the box plot stays, adding n under each box and moving the change labels outside the data area addresses problems 1 and 2.

---

## Figure 6 (`fig06_group_avg_wav_heatmap`)

*Intended comparison: the average wAV of each position group against the round.*

**Four questions**
1. **Axes:**
   - Round (ordered) runs along the top (x).
   - Position group is on y, in the order of your finding: offense groups, then defense, then special teams.
   - Both axes are categories; suitable for a heat map.
2. **Color, size, shape:**
   - Color carries `group_avg_wav` on a light-to-dark scale; suitable for a numeric amount.
   - Size and shape aren't used. The under-30 flag is a small asterisk in the text.
3. **Panels or overlay:** one panel; suitable for a 9 × 7 lookup.
4. **Types:** suitable. Round keeps its order, the amount is continuous, and the group order is the one you chose.

**Problems, most serious first**
1. **Every tile gets the same visual weight, however few players are behind it.** For example, special teams round 3 is 25.00 from **1** player and is drawn as red as OL round 3 (26.21 from 47). The asterisk is small. A reader scanning the colors will treat 1-player and 60-player averages alike.
2. **The title is 9 lines of numbers.** On a slide, or at 6.5 inches, it takes nearly a quarter of the figure's height, and the reader may not reach the tiles. Several of the numbers in it (all QB and TE values, special teams round 4 = 8 from 1 player) are among those under 30. This needs your own words if you shorten it.
3. **Color is poor at showing small steps.** The comparison asks for each group's change along its row, but neighbouring tiles that differ by a few points (for example WR 9.92 → 15.61, DL 19.50 → 21.07) look much alike. The reader relies on the printed numbers, not the color.
4. **Offense and defense aren't marked.** The rows are ordered offense then defense, but nothing marks where one ends, so the reader misses the grouping by side.
5. **The flag threshold differs from your EDA plan:** the plan says flag cells under 10 players; the figure flags under 30, as all the project tables do. Not wrong, but the two documents disagree.

**Different chart form?** For "each group against the round", a line chart would show the shape of each group's decline more directly than color. That would be round on x and the average on y, one small panel per group (or groups overlaid), with under-30 points drawn hollow. The heat map remains better for looking up one cell.

---

## Figure 9 (`fig09_spread_and_cv_by_round`)

*Intended comparison: the mean wAV by round compared with the coefficient of variation.*

**Four questions**
1. **Axes:** round on x in both panels. On y: `wav_vs_group` (top) and the coefficient of variation (bottom). Suitable.
2. **Color, size, shape:**
   - Color repeats round.
   - Shape is fixed (dots for players beyond the whiskers).
   - Size isn't used.
3. **Panels or overlay:** two stacked panels for two different measures; suitable, since they have different units.
4. **Types:** suitable. The coefficient is a per-round ratio, drawn as bars from 0.

**Problems, most serious first**
1. **The title names the wrong rounds twice.** It says "round 5 with 0.97" and "round 6 with 0.77"; 0.97 is round 3 and 0.77 is round 2. A reader trusting the title gets two rounds wrong.
2. **The intended comparison isn't drawn.** Mean wAV appears only as small text under the round numbers, so the eye can't compare it with the coefficient bars. One of the two quantities you want compared isn't plotted.
3. **The coefficient here isn't the usual one.** It is the standard deviation of `wav_vs_group` divided by the mean of `wav`; the usual coefficient of variation uses one variable for both. The subtitle says how it's computed, but a reader who knows the usual definition may misread it.
4. **The two panels move in opposite directions without explanation.** The top panel's spread shrinks from round 1 to round 7 (SD 26.15 → 10.58) while the coefficient bars grow (0.61 → 1.50). Without a note that the coefficient divides by a mean that shrinks faster, a reader may think the figure contradicts itself.
5. **The SD labels sit inside the plot area at about 122 AV points.** As in figure 3, they can be read as values on the axis.

**Different chart form?** Yes, for "mean wAV compared to the coefficient":
- **Option A:** a scatter plot with mean wAV on x and the coefficient on y, one labelled point per round, connected in round order. This puts both quantities on axes.
- **Option B:** two aligned bar panels (mean wAV, then coefficient).
- **Separate from either:** the spread panel (boxes) answers sub-question 9's own wording ("spread around the similar-player average"), and could stay as a separate figure.

---

## Figure 10 (`fig10_round_to_round_change_by_group`)

*Intended comparison: each round's average minus the later round's, by position group.*

**Four questions**
1. **Axes:** the pair of rounds (ordered) on x and the difference on y; suitable.
2. **Color, size, shape:**
   - Size carries the smaller `group_n` (numeric; suitable).
   - Shape carries filled versus hollow (fewer than 30 players; a yes/no, suitable).
   - Color repeats the earlier round, already on x, and has no legend; the subtitle explains it.
3. **Panels or overlay:** 9 groups wrapped into panels; suitable, because overlaid they cross heavily (seen in the Prompt 7.4 trial).
4. **Types:** suitable. The pairs keep their order, size is used for a count, and the flag is a two-way shape.

**Problems, most serious first**
1. **No finding in the title.** The title is a placeholder (the sub-question), which breaks the first standard. It needs your own sentence.
2. **The sign is easy to misread.** "Earlier minus later" means a positive dot is a **drop** from one round to the next. Most readers see a dot above 0 as a gain. The subtitle says "above 0 = the later round's average is lower", but the eye reads the picture first.
3. **The shared y-scale (−31 to 25) is set by special teams' −25.00 and 17.00,** each from **1** player. Every other group fits within about −6 to 19, so their differences of a few points are compressed. The eye goes to the two most extreme dots, which rest on the fewest players.
4. **The legends are incomplete.** The size legend shows only filled dots. The hollow-dot meaning and the color meaning are only in the subtitle, so a reader who skips it misses both.
5. **It differs from your EDA plan.** The plan described one row per group with one dot per round's average, connected in round order. That shows each round's level, which this figure leaves out; it shows only the steps between levels.

**Different chart form?** Possibly.
- **Option A:** the EDA plan's form, with the averages connected in round order per group. It would show both the levels and the steps, with each step readable as the slope of a segment. Down = lower, which matches how readers see it.
- **Option B:** plot later minus earlier (negative = a drop) so the sign matches intuition.
- **Either way:** drawing the under-30 points lighter or hollow, and giving special teams its own scale or a note, addresses problem 3.

---

## Summary: the most serious problem in each figure

| Figure | Most serious problem | Needs your own words? |
|---|---|---|
| Correlation heat map | Illegible at 6.5 inches | Yes, the title must state a finding |
| 2 | Your intended comparison (group against round total) isn't drawn on one scale | No |
| 3 | No n under each box | No |
| 6 | 1-player tiles look as solid as 60-player tiles | Yes, if you shorten the 9-line title |
| 9 | The title names the wrong rounds (5 and 6 for 3 and 2) | Yes, the corrected sentence |
| 10 | No finding in the title | Yes, the title sentence |
