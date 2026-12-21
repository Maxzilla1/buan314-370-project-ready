# Prompt drafts for Parts 8–11 and 13

*Filled in 2026-12-20 by Claude Code from `documentation/proposal.md`, `documentation/eda_plan.md`, `documentation/codebook.md`, `documentation/interactive_plan.md` and the course instructions. Part 12 (presentation) is left out at the student's request. Nothing has been run.*

**How to read this file:**
- **Filled in from the sources:** wording from the proposal, EDA plan or codebook (marked with its source), or facts from the project folder.
- **[YOURS: …]:** you must write this in your own words or decide it yourself. None of the three documents says it, and filling it would be interpretation.
- **Prompts with no brackets** are copied as they are and marked "ready as written".

---

## Project-wide items to settle first

These are checklist or rubric items in the instructions that the project folder doesn't yet meet. Each one needs your decision.

| # | Item | What the instructions require | What the project has now | Needs you because |
|---|---|---|---|---|
| 1 | **Correlation heat map: settled, it stays** | Part 7: at least six figures, with the correlation heat map counting as one. Part 10, section 4 "ends with the correlation matrix". Part 11 lists it among the page's figures. | You decided on 2026-12-20 to use it, so the report has **six** figures: the heat map plus 2, 3, 6, 9 and 10. Two Prompt 7.3 problems are still open (`figure_review_7_3.md`): its title names the variables rather than a finding, and at 19 × 17 inches its values can't be read at the report's 6.5-inch width. | The title must be your finding sentence. Whether to fix the size, and how, is your call (the review lists a lower-triangle map of the model variables, or a bar chart of each variable's correlation with the two targets). |
| 2 | **Viability scorecard: copied in, not re-scored** | Checklist: "Viability scorecard with no fails, in documentation/proposal.md". | On 2026-12-20 the 2026-11-30 scorecard (session a0790b2c) was copied into `proposal.md` word for word: no fails, 5 pass, 6 concerns, recommendation rescope, your choice Version 1. Its evidence is as of 2026-11-30. | Whether to re-score the six concerns in light of later work is your judgment. |
| 3 | **Codebook UNDOCUMENTED labels: settled** | Checklist: "Codebook with one row per variable and nothing marked UNDOCUMENTED". | You removed `team` and `college` on 2026-12-20 (cleaning script step 20, wrangling log row 23). No variable row is marked UNDOCUMENTED now. The word still appears in the codebook's list of raw columns that are *not* in the processed file (`Player`, the "College Stats" column, `Tm`, `College/Univ`). | Nothing, unless you read the checklist as covering that list too. |
| 4 | **Provenance UNVERIFIED item: settled, kept open** | Checklist: "Provenance record complete, with nothing marked UNVERIFIED". | `data_provenance.md`, "Changes in definitions over time", stays UNVERIFIED. You decided on 2026-12-20 to keep it open and state it in the report's limitations (section 7). The provenance record now says so. | The limitation sentence itself, in your words. |
| 5 | **Problem statements: settled** | Checklist: the three statements "in the README and both reports". | On 2026-12-20 you chose the EDA plan's descriptive statement; it is now in `proposal.md`, with draft 2 kept below the table for the record. The predictive and prescriptive statements are draft 2 (the EDA plan has none). Fact: the predictive statement still says "a starter for the team", while the scorecard's Version 1, which you chose, reads "for any team" and the codebook's `starter_years` comes from the dictionary's "for his team". | Whether to change "for the team" in the predictive statement. The README doesn't hold the statements yet (Prompt 9.1 adds them). |
| 6 | **Postmortem template doesn't match Part 13** | Part 13: one row per **fifteen named tasks**, with columns Task, Rating (three fixed choices), Evidence, and What I had to supply or catch. Then six short answers. | `postmortem.md` has a different table (Area / What worked / What went wrong / Example / Lesson). | Its content is yours; the template just needs to match the required columns. |
| 7 | **README links empty** | Links to every deliverable at the top of the README. | Six "[ADD LINK]" cells. The repository link can be filled now: https://github.com/Maxzilla1/buan314-370-project-ready | The other links don't exist yet. |
| 8 | **Problem statements say "AV"; codebook says "wAV"** | The same terms throughout. | The proposal says "weighted career AV (in AV points)". The codebook label is "Weighted career Approximate Value", with units "AV points". | Wording choice only; no number is affected. |

---

## Part 8. Predict

### Prompt 8.1 · Plan the two models

> **Context** My predictive problem statement is: "For each pick, a GM wants two estimates from what is known on the day of the draft: the player's predicted weighted career AV in AV points, and whether or not the player will be a starter for the team for three or more seasons (yes/no)." The prediction is made at this moment: the day of the draft. My numeric target is `wav` (Weighted career Approximate Value, AV points). My yes-or-no target is `starter_3plus` (Primary starter in 3 or more seasons), with 1 = primary starter for 3 or more seasons counted as yes. The correlation matrix is in output/tables.
>
> **Ask** For each target, propose up to six candidate predictors from the processed data, with the correlation or the difference in group averages that supports each. Flag any candidate that would not be known at the moment of prediction, any that is another version of the target, and any two candidates correlated with each other above 0.8.
>
> **Constraints** Fit nothing yet. Include categorical candidates as well as numeric ones. The choice of predictors is mine.
>
> **Verify** Show the evidence for each candidate as a number, with the count of rows behind it.

**Where the fills come from:**
- **Problem statement:** proposal, word for word.
- **"The day of the draft":** proposal ("from what is known on the day of the draft").
- **Targets and coding:** codebook.
- **Matches the dictionary:** the codebook's source definition of `starter_years`, "Number of years as primary starter for his team at his position", matches the proposal's "starter for the team".

**After the prompt runs, yours to do ("Do this"):**
- Choose the predictors for each model: **[YOURS]**.
- Write one sentence per predictor on why you expect it to matter and in which direction, before fitting: **[YOURS]**.

**Facts that may help your choice, from the codebook (not a recommendation):**
- **Known on draft day:** `draft_year`, `round`, `pick`, `age`, `position`, `position_group`, `side`.
- **Recorded after the draft:** every game statistic, the honors, `starter_years`, `games`, `drav`, `last_year`, `played_in_2026` and `played_nfl_game`. Prompt 8.1's own check will flag these.
- **Built from the target:** `wav_vs_group` is `wav` minus the group average, and `starter_3plus` is built from `starter_years`. Both count as "another version of the target".

### Prompt 8.2 · Regression problem: fit the model for the numeric target

> **Context** My numeric target is `wav` (Weighted career Approximate Value), in AV points. The predictors I chose are **[YOURS: the list from 8.1]**. The processed data are in data/processed.
>
> **Ask** Add a modeling script that fits a linear regression of the target on those predictors, using all rows of the processed data. Save the table of estimates in output/tables. Write out the fitted equation with the estimated numbers. Report R-squared, the root mean squared error in the target's units, and the number of rows used. Save two figures in the project style: predicted against actual with a 45-degree line, and prediction errors against predicted values.
>
> **Constraints** Ordinary linear regression only. Do not split the data, add or drop predictors, or transform variables unless I ask. Say how many rows were left out for missing values and which variable caused it. For each categorical predictor, name the category the others are compared with. Do not interpret the results.
>
> **Verify** Pick three rows of the processed data. For each, show the predictor values, the prediction worked out step by step from the fitted equation, and the actual value.

**Fact to know before running it:** 242 of 2,800 rows have no `wav` (players with no games recorded; codebook and wrangling log). The model will leave those rows out, and the prompt's constraint makes that be reported.

### Prompt 8.3 · Classification problem: fit the linear probability model

> **Context** My yes-or-no target is `starter_3plus`, coded 1 for primary starter in 3 or more seasons (`starter_years` 3 or more) and 0 otherwise. The predictors I chose are **[YOURS: the list from 8.1]**.
>
> **Ask** In the modeling script, create the 0 and 1 target and record its coding in the codebook. Fit a linear regression of it on those predictors using all rows: a linear probability model. Save the table of estimates and write out the fitted equation. Report R-squared; the smallest and largest predicted probability; and the number and share of predictions below 0 or above 1. Then, calling a prediction of 0.5 or more a yes, give the two-by-two table of predicted against actual and the share classified correctly, next to the share that would be correct by always guessing the more common category. Save a figure of predicted probability for the actual yes rows and the actual no rows.
>
> **Constraints** Linear regression only; no other kind of model. Do not trim, round or cap the predicted probabilities. Keep the cutoff at 0.5. The rules on rows and predictors are the same as for the numeric model.
>
> **Verify** Show the share of yes rows in the data next to the average predicted probability. In a linear regression the two should be equal.

**Facts from the codebook and wrangling log:**
- **The target already exists:** `starter_3plus` was created by `scripts/04_clean_draft_data.R` (wrangling log row 22: 904 yes, 1,896 no, 0 missing) and is recorded in the codebook. So "create the 0 and 1 target" is already done. The prompt can be run as written; the script should reuse the column, not make a second one.
- **Always-guess share:** 1,896 of 2,800 = 67.7% are "no", so always guessing "no" is right 67.7% of the time on all rows. The share on the rows the model actually uses depends on your predictors.

### Prompt 8.4 · Predict the cases that matter

> **Context** Both models are fitted. Three cases my decision-maker would ask about, each with a value for every predictor: **[YOURS: CASE 1]**, **[YOURS: CASE 2]**, **[YOURS: CASE 3]**.
>
> **Ask** Give the prediction from each model for each case in one table: the numeric target in its units, and the yes-or-no target as a probability. Save the table in output/tables.
>
> **Constraints** Flag any case in which a predictor value lies outside the range seen in the data; that prediction reaches beyond the data. Do not adjust any prediction.
>
> **Verify** For one case, show the arithmetic from the fitted equation.

**Yours:** the three cases depend on your predictors and on what a GM would ask. The problem statement is about trading up or down, but which picks to use as cases is your choice.

### Prompt 8.5 · Check my reading of the models

> **Context** The estimates for both models are in output/tables. My interpretation is: **[YOURS: your sentences, one per slope, in your own words]**.
>
> **Ask** Check each of my sentences against the estimates. List every place where I state a slope in the wrong units, read a percentage-point change as a percent change, forget "holding the other predictors fixed," treat an association as a cause, or claim the model will predict new cases as well as it fits these.
>
> **Constraints** List problems only. Do not rewrite my sentences.
>
> **Verify** Quote the estimate each of my sentences depends on.

---

## Part 9. Build the replication package

### Prompt 9.1 · Master script and README

> **Context** The analysis is complete. A reader who has never seen this project must be able to reproduce it.
>
> **Ask** Write a master script that runs every numbered script in order from a clean session and reports each step as it finishes. Then rewrite the README with: the project title and my name; my three problem statements; links to the static report, the interactive report and the recording; the data source, license and how to obtain the data; software needed and versions; how to run everything; a map of the folders; the script table; the expected run time; and my AI-use statement.
>
> **Constraints** The run instructions must fit in five steps and assume the reader has only R and RStudio installed. Build the script table by reading the scripts, not from memory.
>
> **Verify** Run the master script from a clean session and show me the time it took and the list of files it wrote.

**Fills and what's still yours:**
- **R and RStudio:** the "R" comes from the project rules (`CLAUDE.md`). Whether to name RStudio is your choice; the option is offered as "R AND RSTUDIO".
- **Yours before running:** the **AI-use statement** (your words), the **problem statements** are settled in `proposal.md` (item 5), and the links that don't exist yet.

### Prompt 9.2 · Record the software versions

> **Context** Package updates can change results. A reader needs the versions I used.
>
> **Ask** Record the version of R and of every package the scripts load, in a form that can be used to reinstall the same versions, and save a plain-text copy in the documentation folder.
>
> **Constraints** Include only packages the project uses. Explain in two sentences how a reader would restore them.
>
> **Verify** List any package the scripts load that is missing from the record.

**Fact:** `renv` is installed on this computer. It's the usual R tool for this record.

### Prompt 9.3 · The fresh-copy test

Ready as written; there are no brackets. Fact: the repository is https://github.com/Maxzilla1/buan314-370-project-ready, branch `main`.

**Yours (from the Part 9 checkpoint):** have a classmate try the README.

---

## Part 10. Static report in Overleaf

**Who writes what (from the instructions):** you write the interpretation, meaning what each figure and model shows, the findings, the recommendations and the limitations. The assistant typesets your words and builds tables from output files.

### Your draft, section by section: what exists and what is yours

| Report section | Material already in the project (facts) | Yours |
|---|---|---|
| Title page | Title "NFL Trading Picks and Draft Value" (README), course BUAN 314-370, repository address | Name and date as you want them; links to the interactive report and recording once they exist |
| Executive summary (≤ 250 words) | Numbers in output/tables | **All of it:** three main findings, what the models can and can't predict, the recommendation |
| 1. Business problem | Three problem statements (proposal), decision-maker NFL GM (proposal) | Which two statements this report takes up (descriptive and predictive are the ones with analysis so far) |
| 2. Data | `data_provenance.md`; one row = one drafted player (EDA plan); 2,800 players, 2009–2019 drafts; codebook for the key-variable table | The paragraph's wording |
| 3. Preparing the data | `cleaning_plan.md` (your decisions, with reasons) and `wrangling_log.md` (row counts per step) | Which decisions "matter" enough to include |
| 4. Exploratory analysis | Sub-questions 2–12 and your "What I found" text (EDA plan), figures 2, 3, 6, 9, 10, tables; for the closing correlation part, `correlation_heatmap.png`, `correlation_matrix.csv` and `correlation_pairs_0.2_or_more.csv` | **What each figure shows**, in your words, including what the correlation matrix shows |
| 5. Predictive models | Will come from Part 8 outputs | **Why you chose the predictors; what each slope means** |
| 6. Findings and recommendations | none | **All of it** |
| 7. Limitations | Facts: 242 players with no wAV; 2017–2019 careers still going (`played_in_2026`); both models judged on the rows they were fitted to; the UNVERIFIED provenance item, "Changes in definitions over time" (your decision of 2026-12-20: it goes here) | **The wording and what you count as a limitation** |
| 8. Next steps | Prescriptive statement (proposal) | How predictions could be tested in BUAN 381; what further data the prescriptive problem needs |
| References | Data citation in `data_provenance.md` | none |
| Appendices | A: `codebook.md`; B: `wrangling_log.md` | C: **AI-use statement** |

**A note on your EDA plan's "What I found" text before it goes in a report:** sub-question 12 says "20017-2019" once (a typo for 2017–2019).

### Prompt 10.1 · Typeset my draft

> **Context** My draft of the report text is in **[YOURS: the file you write, e.g. report/draft.md]**, with a heading for each required section. The figures are in output/figures and the tables in output/tables.
>
> **Ask** Build a LaTeX project in report/static: a main file, one file per section, a bibliography file with the data citation, and copies of the figures it uses. Number and caption every figure and table and refer to each one in the text where I mention it. Build the tables directly from the files in output/tables. Put the codebook and wrangling log in the appendices.
>
> **Constraints** Use my sentences as written. Mark anything you think is unclear with a comment for me; do not rewrite it. Type no number by hand. Use only packages available on Overleaf. No code listings anywhere in the report.
>
> **Verify** List every figure and table with the place in the text that refers to it, and anything in my draft you could not place.

### Prompts 10.2 and 10.3

Ready as written; there are no brackets. Fact: `report/static/` exists and is empty.

### Prompt 10.4 · Fix a compile error

Only if Overleaf fails. **[YOURS: paste the first error and the lines around it]**.

**Yours (from "Do this"):** upload the zip to Overleaf, press Recompile, download the PDF into `report/`.

---

## Part 11. Interactive HTML report

### Prompt 11.1 · Export the data the page needs

> **Context** documentation/interactive_plan.md lists every figure and view the page will show and the data each one needs. The processed data and the summary tables are in this project.
>
> **Ask** Write a numbered script in R that builds, from the processed data, exactly the data each view needs and saves them as one data file for the page. Add it to the master script. Run it and report the size of the file and the number of records for each view.
>
> **Constraints** Only what the views need. Use the codebook labels. No identifiers of people. Where you summarize, sample or round, record how in the wrangling log.
>
> **Verify** For each view, show one total or average from the data file next to the same number in output/tables.

**Fact:** `interactive_plan.md` already lists the correlation heat map, as a static view built from `correlation_matrix.csv` (32 × 32 cells), so no change to the plan is needed.

### Prompt 11.2 · Write the page: text, layout and style

> **Context** My static report text is in report/static. My course requires the interactive report to be one hand-written HTML file with its own CSS and JavaScript: "One file. The styling sits in the file, the JavaScript sits in the file, and the data the figures need sit in the file. Nothing else has to travel with it. Self-sufficient. It opens by double-clicking and works with no internet connection: no libraries, fonts or images loaded from the web, and no server behind it. The same visualizations. Every figure in the static report … appears in the page, rebuilt with the page's own CSS and JavaScript. No image files exported from R or Python. Interactive for a reason. At least three of those figures are interactive, and the page includes the explorer, as you planned in Part 7. Consistent. Same findings, same numbers, same colors as the static report. The figure standards from Part 7 apply. Reproducible. The data inside the page are written there by a script from your processed data, never typed or pasted by hand. Readable. It works on a phone-sized screen, and it shows no analysis code to the reader."
>
> **Ask** Write docs/index.html by hand. Put in the sections, my wording, a table of contents, and an empty, labeled placeholder where each figure and the explorer will go. Put the styling in the file. Make the script that exports the page data also write those data into a marked block inside the file, so the page is rebuilt whenever the data change.
>
> **Constraints** One file. No page generator, no template, no library, font or image loaded from the web. Use my wording from the static report, shortened only where I mark it. Use the project's colors. It must read well at phone width.
>
> **Verify** Open the file in my browser. List every address the page tries to load from the internet; the list should be empty.

**Yours:** run this after the static report text exists, because the page uses your wording from it. Mark any passages you want shortened.

### Prompt 11.3 · Rebuild one figure in the page (one draft per report figure)

The Ask, Constraints and Verify are the same for every figure:

> **Ask** Rebuild this figure in its placeholder using the page's own CSS and JavaScript, so that it shows the same data in the same form as the prototype, and add the interaction if one is planned. Give it a title that states my finding: [SENTENCE], with labeled axes, units, a legend and a caption with the source and the number of rows.
>
> **Constraints** No charting library and no image file. Any text shown on hover uses the codebook labels and units with sensibly rounded numbers, never raw variable names. Same colors as the prototype. Change nothing else on the page.
>
> **Verify** Show the prototype and the page version side by side. Tell me three values to read off the page version and what each should be, taken from the processed data and not from the page.

The Context and [SENTENCE] for each figure come from the figure files and `interactive_plan.md`. Each [SENTENCE] is the title you chose for the static figure.

| Figure | Context: "Figure [N] of my report shows [WHAT] … In the page it will be [STATIC / INTERACTIVE: …]" | [SENTENCE] (your current title) |
|---|---|---|
| Correlation heat map | The correlation heat map shows the Pearson correlation between every pair of the 32 numeric and 0/1 variables, each pair using the rows where both values are present. In the page it will be static. | **[YOURS: a finding sentence; the current title, "Correlation matrix: every numeric and 0/1 variable", names the variables]** |
| 2 | Figure 2 shows the number of drafted players in each draft round for all position groups, and in each round for each of the nine position groups, as bar charts (2,800 drafted players, 2009–2019). In the page it will be static. | "There are 351 players in the first round, 349 in the second, 393 in the third, 407 in the fourth, 403 in the fifth, 432 in the sixth, and 465 in the seventh. There are 567 DBs, 486 defensive linemen, 447 offensive linemen, 358 LBs, 348 WRs, 256 RBs, 164 TEs, 128 QBs, and 46 special teams players." |
| 3 | Figure 3 shows weighted career Approximate Value (wAV, AV points) by draft round as a box plot per round, with each round's mean and the change in the mean from the round before (all drafts 2009–2019, 2,558 players with a wAV). In the page it will be static. | "The mean wAV for round 1 is 42.73, 27.52 for round 2, 21.26 for round 3, 14.39 for round 4, 12.27 for round 5, 8.51 for round 6, and 7.04 for round 7. The difference between the round 1 average wAV and the round 7 average wAV is 35.69 using all 2009-2019 drafts." |
| 6 | Figure 6 shows the average wAV of similar players (same round and position group, drafted 2009–2016; AV points) for each position group and draft round as a heat map, each tile labelled with the average and the number of players behind it (1,852 players drafted 2009–2016 with a wAV). In the page it will be interactive: the reader can point at a tile to see the median wAV, the players drafted and left out for having no wAV, and the change from the round before. | "Higher average wAV of similar players in early rounds vs. later rounds" |
| 9 | Figure 9 shows wAV minus the similar-player average (AV points) by draft round as a box plot per round, with each round's standard deviation, its coefficient of variation and its mean wAV (2,558 players with a wAV). In the page it will be interactive: the reader can drag to zoom into chosen rounds (both panels follow) and point at a box or bar for its values. | "Round 7 has the largest variation with a coefficient of 1.5, round 6 is second with a coefficient of 1.47, round 5 with 1.25, round 4 with 1.09, round 3 with 0.97, round 2 with 0.77, and the most predictable round is round 1 with a coefficient of 0.61." |
| 10 | Figure 10 shows, for each position group, the average wAV of similar players (drafted 2009–2016) in each round minus the average in the next round (AV points), as a dot plot sized by the players behind the smaller average. In the page it will be interactive: the reader can show or hide position groups to compare chosen ones on one scale, and point at a dot for both averages and their player counts. | "Decreases in average wAV of similar players between rounds" |

**Facts to know before building:**
- **Figure 10 needs position-group colors.** The page needs a fixed nine-color palette for the position groups, which the project style doesn't have yet (see `interactive_plan.md`).

### Prompt 11.4 · Build the explorer

> **Context** My decision-maker is an NFL general manager. With the explorer they should be able to answer **[YOURS: the question]** by choosing a position group (drop-down, starting at QB) and a draft round (buttons 1–7, starting at round 1).
>
> **Ask** Build the explorer in its placeholder: those two controls, one chart that responds to them, and a small table that updates with it. Add a one-sentence instruction above it.
>
> **Constraints** The page's own JavaScript only. Sensible starting values for every control. If a selection leaves no rows, show a message, not an error or an empty chart. The controls must work by touch and by keyboard.
>
> **Verify** Give me three combinations of settings and the summary I should see for each, computed by a script from the processed data and not by the page.

**Where the fills come from:**
- **"NFL general manager":** proposal.
- **Controls, starting values and "a small table":** `interactive_plan.md`.

**The question is yours.** The problem statement's decision is "whether to trade up or down". How you phrase what the GM asks the explorer is your wording.

### Prompt 11.5 · Audit the page

Ready as written; there are no brackets.

**Yours (from "Do this"):** turn on GitHub Pages in the repository's settings (main branch, `/docs` folder).

### Prompt 11.6 · Test the published page

> **Context** My interactive report is published at https://maxzilla1.github.io/buan314-370-project-ready/.

**Where the fill comes from:** the GitHub Pages address pattern in the instructions, applied to your repository name. It will work only after you turn Pages on. The Ask, Constraints and Verify are ready as written.

---

## Part 13. Postmortem

### Prompt 13.1 · Tally the evidence

> **Context** The project is finished. I am writing a postmortem on how well you worked as a partner on each of these tasks: brainstorming research questions · refining the problem statements · searching for data · checking data viability · collecting data and recording provenance · cleaning and preprocessing · building the codebook · exploratory analysis · prototyping the visualizations · the interactive HTML report · regression models · version control and GitHub · the replication package · the static report in LaTeX · preparing the presentation. The record is in documentation/prompt_log.md, the wrangling log and the commit history.
>
> **Ask** For each task, count from the record: the prompts I gave; the times I had to ask again or correct you; the checkpoints that failed on the first try; the errors of yours that I caught, each with its log entry quoted; and the times the task sent me back to an earlier part. Save the result as a table in documentation/postmortem_evidence.md.
>
> **Constraints** Report from the record only. Where the record is silent, write "no record." Do not rate yourself, do not explain anything away, and do not draft any part of my postmortem.
>
> **Verify** Give the date of every log entry behind each count, so I can check three of them myself.

**Where the fill comes from:** the fifteen tasks are copied from Part 13. Fact: "preparing the presentation" is one of the fifteen, even though you asked me to skip Part 12. The tally will say "no record" for it unless the presentation is prepared in this project.

### Prompt 13.2 · Test my assessment against the record

Ready as written; there are no brackets.

**All of Part 13 except the two prompts is yours:**
- the task table (ratings, evidence, what you supplied or caught)
- the six short answers, which the instructions say to write "without the assistant open"
- `documentation/postmortem.md`

---

## Summary: what needs your own words or decisions

| Where | What |
|---|---|
| Items 1–8 above | Heat map title (a finding sentence) and whether to fix its size; whether to re-score the scorecard; the limitation sentence for the UNVERIFIED item; whether to reword "for the team" in the predictive statement; postmortem template; links; AV/wAV wording |
| 8.1 "Do this" | Predictor choice and one expected-direction sentence per predictor |
| 8.2, 8.3 | The predictor lists |
| 8.4 | Three GM cases |
| 8.5 | Your interpretation sentences |
| 9.1 | AI-use statement; RStudio or not |
| 10.1 | The whole draft text: executive summary, what each figure shows, model reading, findings, recommendations, limitations, next steps, AI-use statement |
| EDA plan | The "20017" typo in sub-question 12 |
| 11.4 | The explorer's question |
| 11.5 | Turning on GitHub Pages |
| 13 | The postmortem table and six answers |
