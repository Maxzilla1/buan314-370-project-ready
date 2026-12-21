# Proposal: Problem Statements and Viability Scorecard

## Problem statements

Final statements, chosen by Maxwell Ready on 2026-12-20: the **descriptive** statement is the revised wording in `documentation/eda_plan.md` (2026-12-09), copied word for word. The EDA plan holds only a descriptive statement, so the **predictive** and **prescriptive** statements stay as draft 2 (2026-11-18; see the prompt log, "Prompt 1.4 (critique, draft 2)"), copied word for word, except that on 2026-12-20 the student changed "a starter for the team" to "a starter for any team" in the predictive statement. The last three columns quote the part of each statement they come from.

| Type | Problem statement | Decision-maker | Outcome variable (units) | Unit of observation |
|---|---|---|---|---|
| Descriptive | An NFL general manager who has to decide whether to trade up or down needs to know how the weighted career Approximate Value (wAV, in AV points) differs based on draft round, position group, and side of the ball (offense or defense). Each player's wAV is compared with the average points for similar players who were drafted in 2009-2016. The unit is one drafted player. | NFL general manager | wAV (AV points) | One drafted player |
| Predictive | For each pick, a GM wants two estimates from what is known on the day of the draft: the player's predicted weighted career AV in AV points, and whether or not the player will be a starter for any team for three or more seasons (yes/no). | GM | Predicted weighted career AV (AV points); starter for three or more seasons (yes/no) | Each pick |
| Prescriptive | Given those predictions, which picks should a GM trade away to maximize the expected total weighted AV of the team's draft class while still drafting at least the minimum number of players? | GM | Expected total weighted AV of the team's draft class | The team's draft class |

**Earlier descriptive statement (draft 2, 2026-11-18), replaced on 2026-12-20:**

> An NFL GM needs to know whether to trade up or down based on how a player's Approximate Value differs from their actual AV relative to similar players, given the round they were drafted in and their position, to maximize the total predicted AV. The outcome variable I will compare is weighted career AV (in AV points), and the dimensions I will compare across are round, position group, and offense vs. defense. The unit of observation is single players drafted from 2009-2019.

## Viability scorecard

The criteria come from the course instructions (Part 2). Score each one **pass**, **concern** or **fail**, with evidence. One fail means the source is not viable as it stands, and every concern must say what would resolve it. Scores are filled in with Prompt 2.4, after the file has been inspected (Prompt 2.2) and screened for correlation (Prompt 2.3).

Data source: the 11 yearly NFL draft tables for 2009–2019, saved as `data/raw/<year> NFL Draft.xls` from Pro-Football-Reference (Sports Reference LLC), `https://www.pro-football-reference.com/years/<year>/draft.htm` (see `documentation/data_provenance.md`).

**Where this scorecard comes from:** copied on 2026-12-20, word for word, from the Prompt 2.4 reply in Claude Code session a0790b2c (2026-11-30, run before the project folder existed; see the prompt log). The scores and evidence were written by the assistant and reflect the data and documents **as of 2026-11-30**. They have not been re-scored. Some of the evidence predates later decisions, for example: player names were removed (wrangling log step 3), `position_group` and `side` were built (wrangling log rows 19–20), `team` and `college` were removed (row 23), the starter target now reads "for any team", the provenance record was written, and the 2017–2019 classes were kept and marked with `comparison_period` rather than dropped as Version 1 below proposed (the processed file has all 2,800 rows). Updating the scores is the student's decision.

**Result on 2026-11-30:** no fails; 5 pass, 6 concerns.

| Criterion | Score (pass / concern / fail) | Evidence | What would resolve a concern |
|---|---|---|---|
| Access | **Pass** | Your 11 `.xls` files (dated Nov 18) are the site's own free table exports, stored as HTML. Their row counts match your combined file exactly (2,800). No payment or login was needed. |  |
| License | **Concern** | Academic use is allowed. Sports Reference's sharing page lets you re-use individual tables with a citation ([sharing.html](https://www.sports-reference.com/sharing.html)). However, its data-use page says some provider licenses forbid redistribution, without naming which data, so reposting is uncertain ([data_use.html](https://www.sports-reference.com/data_use.html)). Your Part 4 fallback, a download script, is also a problem: the site blocks automated requests with a bot check (all my fetches got HTTP 403), and its terms restrict automated access ([termsofuse.html](https://www.sports-reference.com/termsofuse.html), sec. 5). | Ask your instructor whether written manual download steps (11 URLs, then Share & Export → Get as Excel) can replace a script. Or confirm with Sports Reference that reposting these draft tables with a citation is allowed. |
| Relevance | **Concern** | The descriptive outcome and the numeric target (`wAV`) are present. The yes/no target is only a stand-in: the dictionary defines `St` as years as starter "for his team", not necessarily the drafting team. Few draft-day drivers exist: `Pick` (r = −0.50 with wAV, −0.47 with the starter flag), `Age` (−0.22 / −0.19), plus the text columns `Pos`, `Tm` and `College`. Position group and offense/defense are absent. 443 players are probably still active (`To` ≥ 2025), so their career totals are unfinished. Median wAV by class doesn't show this yet (2009: 9, 2019: 11), but the top of the range is cut short. | Reword the starter target to "for any team", or switch to a target the file can measure (see rescope). Build position group and offense/defense from `Pos` with a written mapping. Optionally join combine measurements for more draft-day drivers. |
| Granularity | **Pass** | One row is one drafted player in one draft. (`Draft_Year`, `Pick`) has 0 duplicates in 2,800 rows. |  |
| Size | **Pass** | 2,800 rows, 2,558 with `wAV`. The file is 382 KB. |  |
| Variable mix | **Pass** | Numeric variables you'd use: `wAV`, `Pick`, `Age`, `St`, `Draft_Year`. Categorical: `Rnd`, `Pos`, `Tm`, `College`. No column has exactly two categories, but `St` can be reduced to yes/no (`St` ≥ 3: 904 yes, 1,896 no). |  |
| Correlation | **Pass** | Using only variables known on draft day, `wAV` vs. `Pick` is r = −0.50 (n = 2,558) and the starter flag vs. `Pick` is r = −0.47 (n = 2,800). Both are well above 0.2. |  |
| Documentation | **Concern** | The publisher's glossary defines the main stat columns. The same text appears as tooltips in the raw exports (e.g. "Round selected in draft"). Not documented: `Draft_Year`, `Tm`, `Player`, `College`, `College_Link`, and why 242 rows have no `wAV`, `G` or `To`. The glossary sends you to a separate page for how AV is computed, and that page blocked me with a 403. | Open [the AV method page](https://www.pro-football-reference.com/about/approximate_value.htm) in your browser and cite it. Write down your own definitions for the columns you added. State how you'll treat the 242 blank rows (for example, never played, so AV = 0), labelled as your assumption. |
| Provenance | **Concern** | Who: Sports Reference LLC ([about.html](https://www.sports-reference.com/about.html)). How: the site says most of its data is bought from third-party providers, which it doesn't name for football ([bot-traffic.html](https://www.sports-reference.com/bot-traffic.html)). AV is Pro-Football-Reference's own calculation. Your combined file is traced back through `Source_File` and the `row_counts` sheet. The original collector is still unnamed. | Read [the sources page](https://www.pro-football-reference.com/about/sources.htm) in your browser (blocked for me) and cite the provider it names. |
| Privacy and ethics | **Concern** | `Player` holds real names. They are public figures' professional records, but the criterion says no names. Collection itself followed the terms: 11 manual exports through the site's own tool. Separately, the terms of use restrict using site data for "prompting… AI models" (sec. 5). This session passed rows of the data to me, an AI. | Leave `Player` and `PFR_Player_ID` out of your analysis copy; (`Draft_Year`, `Pick`) is the key. Ask your instructor how the AI clause applies to course work. |
| Room to grow | **Concern** (acceptable) | The decision lever, which picks to keep or trade, appears only as the picks each team actually used (`Tm`, `Pick`, `Rnd`). Absent: a pick trade-value chart, the picks each team held before trades, and any minimum-roster rule. | Join a published draft trade-value chart by `Pick`. Set the minimum number of draftees as an explicit assumption in the model. |

**License and provenance quote (from the 2026-11-30 reply):**

I can quote only one short passage, so I used it for the license line. From https://www.sports-reference.com/sharing.html:

> "You are free to use this data anywhere"

The page then asks that you include the citation shown under each table. For provenance I've put my wording in place of a quote: https://www.sports-reference.com/bot-traffic.html says most of the site's data is bought from third-party providers.

A helper agent read these pages and passed the wording back to me, so open both URLs and confirm the exact words before you cite them. I couldn't read the draft pages themselves or the AV and sources pages (bot check / 403).

**Recommendation (go / rescope / no-go):** rescope (the assistant's recommendation on 2026-11-30). The reason given: there is no fail, so the source is viable, but the predictive statement asks for a starter "for the team", which the file can't measure.

**Student's decision (2026-11-30):** Version 1, typed in chat as "Version 1" (see the prompt log). Version 2 (value to the drafting team, `DrAV`) was also offered and not chosen. Version 1 as proposed on 2026-11-30:

**Version 1: starter for any team, older draft classes only**
- **Descriptive:** For players drafted 2009–2016, how does weighted career AV (`wAV`) differ across round, position group (built from `Pos`) and offense vs. defense?
- **Predictive:** From draft-day information (`Pick`, `Rnd`, position group, `Age`, `Tm`, `Draft_Year`), predict `wAV`, and whether the player was a primary starter for any team for 3+ seasons (`St` ≥ 3).
- **Gives up:**
  - "For the drafting team" becomes "for any team".
  - The 2017–2019 classes (763 rows) are dropped. 2,037 rows remain, 1,852 of them with `wAV`.
  - Correlations stay about the same (wAV vs. Pick −0.49, starter flag vs. Pick −0.47).
