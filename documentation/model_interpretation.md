# Model interpretation (Part 8)

*The student's slope sentences, corrected by Claude Code on 2026-12-20 at the student's request ("Fix my interpretations"). Only the problems listed in the second Prompt 8.5 check were changed. The student's wording, order and rounding are otherwise kept. Estimates: `output/tables/model_wav_estimates.csv` (2,558 rows) and `output/tables/model_starter_estimates.csv` (2,777 rows).*

## Corrected sentences

**wAV model (predicted wAV, in AV points)**

For the predicted wAV model, for every year older a player is when drafted, their predicted wAV decreases by 5.82 AV points, holding position group fixed. Being a DL increases predicted wAV by 7.1 AV points. Being a LB increases predicted wAV by 5.35 AV points. Being OL increases predicted wAV by 11 AV points. Being a QB increases predicted wAV by 13.79 AV points. Being a RB decreases predicted wAV by 0.8 AV points. Being special teams increases predicted wAV by 0.89 AV points. Being a TE decreases predicted wAV by 3.06 AV points. Being a WR increases predicted wAV by 1.02 AV points. Each position-group change is compared to a DB, holding age fixed.

**Starter model (predicted probability of being a primary starter in 3 or more seasons)**

For the starter model, the predicted probability of being a primary starter in 3 or more seasons decreases by 11.22 percentage points for every year older a player is when drafted, holding position group fixed. Being DL increases the predicted probability of being a primary starter in 3 or more seasons by 5.81 percentage points. Being a LB increases it by 4.1 percentage points. Being OL increases it by 14.2 percentage points. Being a QB increases it by 2.7 percentage points. Being a RB decreases it by 14.78 percentage points. Being special teams increases it by 5.93 percentage points. Being a TE increases it by 5.29 percentage points. Being a WR decreases it by 4.54 percentage points. Each position-group change is compared to a DB, holding age fixed.

## What was changed, and why

| Sentence | Change | Estimate |
|---|---|---|
| Age, wAV model | "for every year a player ages" → "for every year older a player is when drafted" (the slope compares players of different draft ages, not one player getting older); added "AV points" and "holding position group fixed"; 5.8179 → 5.82 | −5.8179 |
| LB, wAV model | Added the amount: "by 5.35 AV points" | 5.3492 |
| QB, wAV model | "predicted AV points" → "predicted wAV … AV points", to match the other sentences | 13.7908 |
| Special teams, wAV model | Added "AV points"; 0.8894 → 0.89 | 0.8894 |
| Age, starter model | "the probability of being a starter" → "the predicted probability of being a primary starter in 3 or more seasons"; "11.218%" → "11.22 percentage points"; same draft-age wording and "holding position group fixed" as the wAV model | −0.11218 |
| 8 position groups, starter model | "the chances/probability of being a starter" → "the predicted probability of being a primary starter in 3 or more seasons" (shortened to "it" after the first); every "%" → "percentage points"; "compared to a DB" moved into one closing sentence | 0.05805, 0.04096, 0.14198, 0.02696, −0.14784, 0.05933, 0.05289, −0.04543 |
| Closing sentence | Was one sentence after both paragraphs saying all predictions are compared to DB, which does not fit the age slope. Now each paragraph ends with "Each position-group change is compared to a DB, holding age fixed," and each age sentence says "holding position group fixed" | — |

## The student's original sentences (2026-12-20)

> For the predicted wAV model is that for every year a player ages, their predicted wAV decreases by 5.8179. Being a DL increases predicted wAV by 7.1 AV points. Being a LB increases predicted wAV. Being OL increases predicted wAV by 11 AV points. Being a QB increases predicted AV points by 13.79. Being a RB decreases predicted wAV by 0.8 AV points. Being special teams increases predicted wAV by 0.8894. Being a TE decreases predicted wAV by 3.06 AV points. Being a WR increases predicted wAV by 1.02 AV points. For the starter model, the probability of being a starter decreases by 11.218% for every year a player ages. Being DL increases the chances of being a starter by 5.81%. Being a LB increases the chances of being a starter by 4.1%. Being OL increases the chances of being a starter by 14.2%. Being a QB increases the chances of being a starter by 2.7%. Being a RB decreases the probability of being a starter by 14.78%, compared to a DB. Being special teams increases the chances of being a starter by 5.93%. Being a TE increases the chances of being a starter by 5.29%, compared to a DB. Being a WR decreases the chances of being a starter by 4.54%, compared to a DB. These predictions are compared to the DB group, holding the other predictor (age or group) fixed.
