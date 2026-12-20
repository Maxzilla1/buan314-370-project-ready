# EDA Plan

*Written 2026-12-09. No analysis has been run. The last two columns are for the student.*

**Problem statement (descriptive):**

> An NFL general manager who has to decide whether to trade up or down needs to know how the weighted career Approximate Value (wAV, in AV points) differs based on draft round, position group, and side of the ball (offense or defense). Each player's wAV is compared with the average points for similar players who were drafted in 2009-2016. The unit is one drafted player.

**Data:**
- **File:** `data/processed/draft_clean.csv`, 2,800 drafted players (2009–2019).
- **Variables:** names follow `documentation/codebook.md`.
- **Similar players:** "similar players" = same round and position group (cleaning plan step 18). Their average is `group_avg_wav`, based on `group_n` players drafted 2009–2016.
- **Counts:** every average and percentage will be reported with the count behind it (CLAUDE.md).

**Kind:**
- **1-var:** one variable on its own.
- **2-var:** wAV (or its comparison) against one grouping.
- **3-var:** wAV against two groupings at once.
- **Time:** change across draft years.

**Place:** the problem statement names no place, so no sub-question uses `team` or `college`.

| # | Sub-question | Part of the problem statement it serves | Kind | Variables involved | Summary or comparison that would answer it | Chart form | What I expect | What I found |
|---|---|---|---|---|---|---|---|---|
| 2 | How many drafted players are in each round, position group and side of the ball? | "draft round, position group, and side of the ball (offense or defense)" | 1-var | `round`, `position_group`, `side` | Count and % of 2,800 for each value | Three bar charts (horizontal for position group, sorted by count) |I expect there to be roughly an equal number of players for offense and defense and only a small number of people on special teams. | |
| 3 | How does wAV differ by draft round? | "how … wAV … differs based on draft round" | 2-var | `wav`, `round` | Per round: n, median, quartiles, mean; difference in median and mean between rounds 1 and 7 | Box plot of `wav` by round (1–7), n printed under each box |I expect the earlier rounds to have higher wAVs by draft round than the later ones. | |
| 6 | Does the drop in wAV from early to late rounds differ by position group? | "draft round, position group"; "average points for similar players" | 3-var | `wav`, `round`, `position_group`, `group_avg_wav`, `group_n` | Mean wAV of 2009–2016 players for each round × position group cell, i.e. `group_avg_wav`, with `group_n`; flag cells under 10 players | Heat map (rounds × position groups), each cell labelled with its mean and n |I do not expect the drop in wAV between early and late rounds to differ by position group. | |
| 9 | Is the outcome of a pick less certain in some rounds than others, i.e. does the spread around the similar-player average change by round? | "compared with the average points for similar players"; "draft round"; "decide whether to trade up or down" | 2-var | `wav_vs_group`, `round` | Per round: n, standard deviation, interquartile range, % above 0 | Box plot of `wav_vs_group` by round, with a line at 0 and n under each box |I expect that the later rounds will have a larger spread around the similar-player average. | |
| 10 | What does moving up or down one round change in expected wAV, for each position group? | "decide whether to trade up or down"; "draft round, position group" | 3-var | `group_avg_wav`, `group_n`, `round`, `position_group` | Difference in `group_avg_wav` between each round and the next (1→2, 2→3, …, 6→7) within each position group, with the n on both sides of each difference | Dot plot: one row per position group, one dot per round, connected in round order |I expect that moving up a round will increase wAV and moving down a round to decrease wAV in roughly the same way for each position group. | |
| 11 | How many players in each round and position group never recorded an NFL game (no wAV), and are those players left out of the averages above? | "wAV … differs based on draft round, position group"; "average points for similar players" | 3-var | `played_nfl_game`, `round`, `position_group`, `wav` | Count and % with `played_nfl_game` = FALSE by round and by position group, with n; the number of such players missing from each similar-player average | Stacked bar chart by round (played / did not play), with counts |I expect 243 players to have no wAV due to not playing in an NFL game and those players are not left out of the average. | |
| 12 | Did average wAV by round change across the draft years 2009–2016, and how much lower is it for 2017–2019 players whose careers are shorter or still going? | "similar players who were drafted in 2009-2016"; "differs based on draft round" | Time | `wav`, `draft_year`, `round`, `comparison_period`, `played_in_2026` | Mean and median wAV by draft year (all rounds, and rounds 1, 4, 7), with n; number of players still active in 2026 per draft year | Line chart: mean wAV by draft year, one line per round shown, with 2017–2019 shaded as outside the comparison period |I do not expect the average wAV by round in 2009-2016 to have varied between draft years significantly and I expect that the 2017-2019 drafts to show a similar pattern as I expect that not many players from these drafts are still playing. | |

**Not covered, because the problem statement does not name them:**
- DrAV (`drav`)
- Pick number within a round (`pick`)
- Team (`team`)
- College (`college`)
- Age (`age`)
- The game statistics (passing, rushing, receiving, tackles, sacks)
- Honors (`all_pro_first_team`, `pro_bowls`, `starter_years`)

Any of them can be added if the problem statement changes.
