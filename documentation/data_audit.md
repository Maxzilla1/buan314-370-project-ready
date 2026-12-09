# Data Audit (raw data before cleaning)

*Written by scripts/03_audit_raw_data.R. Report only: nothing was fixed, dropped or saved as data.*

Source: the 11 files in `data/raw` (2009–2019 NFL Draft.xls), stacked for profiling only. **2,800 rows**, 29 columns from the files plus the draft year taken from each file name. Missing means a blank cell. Example rows are identified by draft year and pick; player names are left out of this file (CLAUDE.md: no personal information) and can be looked up in the raw files.

## Numeric columns

| Column | Type stored | Missing (n) | Missing (%) | Distinct | Min | Median | Mean | Max |
|---|---|---|---|---|---|---|---|---|
| draft_year (from file name) | text (numbers) |    0 | 0.0% |  11 | 2009.0 | 2014.0 | 2014.00 | 2019.0 |
| Rnd | text (numbers) |    0 | 0.0% |   7 | 1.0 | 4.0 | 4.18 | 7.0 |
| Pick | text (numbers) |    0 | 0.0% | 256 | 1.0 | 128.0 | 127.78 | 256.0 |
| Age | text (numbers) |   23 | 0.8% |   9 | 20.0 | 22.0 | 22.45 | 28.0 |
| To | text (numbers) |  242 | 8.6% |  18 | 2009.0 | 2019.0 | 2019.19 | 2026.0 |
| AP1 | text (numbers) |    0 | 0.0% |   9 | 0.0 | 0.0 | 0.09 | 8.0 |
| PB | text (numbers) |    0 | 0.0% |  13 | 0.0 | 0.0 | 0.37 | 12.0 |
| St | text (numbers) |    0 | 0.0% |  17 | 0.0 | 1.0 | 2.17 | 16.0 |
| wAV | text (numbers) |  242 | 8.6% | 114 | -4.0 | 11.0 | 18.92 | 140.0 |
| DrAV | text (numbers) |  422 | 15.1% | 103 | -4.0 | 7.0 | 13.88 | 125.0 |
| G | text (numbers) |  242 | 8.6% | 210 | 0.0 | 61.0 | 68.81 | 274.0 |
| Cmp | text (numbers) |  242 | 8.6% |  98 | 0.0 | 0.0 | 36.07 | 5,810.0 |
| Att (Passing) | text (numbers) |  242 | 8.6% | 101 | 0.0 | 0.0 | 57.37 | 9,135.0 |
| Yds (Passing) | text (numbers) |  242 | 8.6% | 141 | -8.0 | 0.0 | 407.96 | 67,139.0 |
| TD (Passing) | text (numbers) |  242 | 8.6% |  60 | 0.0 | 0.0 | 2.54 | 442.0 |
| Int (Passing) | text (numbers) |  242 | 8.6% |  56 | 0.0 | 0.0 | 1.41 | 206.0 |
| Att (Rushing) | text (numbers) |  242 | 8.6% | 246 | 0.0 | 0.0 | 46.51 | 2,847.0 |
| Yds (Rushing) | text (numbers) |  242 | 8.6% | 372 | -19.0 | 0.0 | 201.41 | 13,717.0 |
| TD (Rushing) | text (numbers) |  242 | 8.6% |  57 | 0.0 | 0.0 | 1.52 | 132.0 |
| Rec | text (numbers) |  242 | 8.6% | 291 | 0.0 | 0.0 | 37.91 | 1,115.0 |
| Yds (Receiving) | text (numbers) |  242 | 8.6% | 582 | -16.0 | 0.0 | 430.70 | 13,703.0 |
| TD (Receiving) | text (numbers) |  242 | 8.6% |  70 | 0.0 | 0.0 | 2.72 | 121.0 |
| Solo | text (numbers) |  960 | 34.3% | 422 | 1.0 | 34.0 | 104.86 | 1,172.0 |
| Int (defense) | text (numbers) | 2169 | 77.5% |  36 | 1.0 | 3.0 | 5.94 | 41.0 |
| Sk | text (numbers) | 1954 | 69.8% | 134 | 0.5 | 5.5 | 13.96 | 139.5 |

## Categorical columns

| Column | Type stored | Missing (n) | Missing (%) | Distinct | Most common values (count) |
|---|---|---|---|---|---|
| Tm | text |   0 | 0.0% |   34 | CIN (104), SEA (104), SFO (103), MIN (101), NWE (99) |
| Player | text |   0 | 0.0% | 2782 | (names not shown) |
| Pos | text |   0 | 0.0% |   22 | WR (348), DB (326), LB (255), DE (249), RB (243) |
| College/Univ | text |   2 | 0.1% |  256 | Alabama (87), Ohio St. (69), LSU (68), Florida (63), Oklahoma (60) |
| (blank header) | text | 325 | 11.6% |    1 | College Stats (2475) |

## Problems found

Each problem shows its count, what it means, and three example rows from the raw files.

### 1. Duplicated identifier: the same player name on more than one row

**Count:** 17 names appear on more than one row (35 rows). 1 of those names appear within one draft year (2 rows); 16 span different draft years (33 rows).

Names cannot identify a row. The pair draft year + Pick has no duplicates (0 of 2,800).

| draft_year (from file name) | Pick | Rnd | Tm | Pos | Same name as |
|---|---|---|---|---|---|
| 2019 | 79 | 3 | LAR | CB | Name A |
| 2019 | 188 | 6 | TEN | LB | Name A |
| 2009 | 192 | 6 | DET | RB | Name B |
| 2012 | 209 | 7 | STL | LB | Name B |

### 2. DrAV (value for drafting team) greater than wAV (whole career)

**Count:** 2 rows.

Implausible if both use the same weighting; the dictionary does not say.

| draft_year (from file name) | Pick | Rnd | Tm | Pos | wAV | DrAV |
|---|---|---|---|---|---|---|
| 2011 | 120 | 4 | PHI | K | 8 | 9 |
| 2013 | 73 | 3 | TAM | QB | 9 | 11 |

### 3. Negative Approximate Value (wAV or DrAV below 0)

**Count:** 3 rows.

Not explained by the dictionary. The AV methodology page (pasted 2026-12-07) says kicker and punter AV is adjusted up or down from league average; it does not say whether AV can fall below 0.

| draft_year (from file name) | Pick | Rnd | Tm | Pos | G | wAV | DrAV |
|---|---|---|---|---|---|---|---|
| 2012 | 185 | 6 | ARI | QB | 10 | -4 | -4 |
| 2014 | 229 | 7 | DET | K | 3 | -1 | -1 |
| 2018 | 167 | 5 | MIN | K | 136 | 23 | -1 |

### 4. Negative yards (passing, rushing or receiving)

**Count:** 60 rows.

Possible in football (plays that lose yards), listed for awareness.

| draft_year (from file name) | Pick | Rnd | Tm | Pos | Yds (Passing) | Yds (Rushing) | Yds (Receiving) |
|---|---|---|---|---|---|---|---|
| 2009 | 1 | 1 | DET | QB | 67139 | 1374 | -3 |
| 2009 | 17 | 1 | TAM | QB | 13873 | 946 | -3 |
| 2009 | 23 | 1 | BAL | T | 0 | 0 | -8 |

### 5. wAV present but DrAV blank

**Count:** 180 rows.

Blank DrAV for players with career AV: probably no value for the drafting team, but the dictionary does not say whether blank means 0.

| draft_year (from file name) | Pick | Rnd | Tm | Pos | G | wAV | DrAV |
|---|---|---|---|---|---|---|---|
| 2009 | 79 | 3 | PIT | T | 100 | 27 | (blank) |
| 2009 | 97 | 3 | NWE | LB | 19 | 1 | (blank) |
| 2009 | 116 | 4 | NOR | DB | 3 | 0 | (blank) |

### 6. Solo: blank cells but no zeros recorded

**Count:** 718 rows.

Among players with games, 718 are blank and 0 are 0. Blank probably means none, but the dictionary does not say.

| draft_year (from file name) | Pick | Rnd | Tm | Pos | G | Solo |
|---|---|---|---|---|---|---|
| 2009 | 2 | 1 | STL | T | 45 | (blank) |
| 2009 | 5 | 1 | NYJ | QB | 79 | (blank) |
| 2009 | 6 | 1 | CIN | T | 121 | (blank) |

### 7. Int (defense): blank cells but no zeros recorded

**Count:** 1927 rows.

Among players with games, 1927 are blank and 0 are 0. Blank probably means none, but the dictionary does not say.

| draft_year (from file name) | Pick | Rnd | Tm | Pos | G | Int (defense) |
|---|---|---|---|---|---|---|
| 2009 | 1 | 1 | DET | QB | 249 | (blank) |
| 2009 | 2 | 1 | STL | T | 45 | (blank) |
| 2009 | 3 | 1 | KAN | DE | 122 | (blank) |

### 8. Sk: blank cells but no zeros recorded

**Count:** 1712 rows.

Among players with games, 1712 are blank and 0 are 0. Blank probably means none, but the dictionary does not say.

| draft_year (from file name) | Pick | Rnd | Tm | Pos | G | Sk |
|---|---|---|---|---|---|---|
| 2009 | 1 | 1 | DET | QB | 249 | (blank) |
| 2009 | 2 | 1 | STL | T | 45 | (blank) |
| 2009 | 5 | 1 | NYJ | QB | 79 | (blank) |

### 9. Age blank

**Count:** 23 rows.

The dictionary defines Age but gives no reason for blanks.

| draft_year (from file name) | Pick | Rnd | Tm | Pos | Age | G |
|---|---|---|---|---|---|---|
| 2009 | 136 | 4 | IND | DT | (blank) | (blank) |
| 2009 | 154 | 5 | CHI | LB | (blank) | (blank) |
| 2009 | 199 | 6 | OAK | DE | (blank) | (blank) |

### 10. Tm: team codes that appear in only some draft years (possible renamed or relocated team)

**Count:** 4 codes, 171 rows.

LAC (2017–2019), LAR (2016–2019), SDG (2009–2016), STL (2009–2015)

| draft_year (from file name) | Pick | Rnd | Tm | Pos |
|---|---|---|---|---|
| 2017 | 7 | 1 | LAC | WR |
| 2016 | 1 | 1 | LAR | QB |
| 2009 | 16 | 1 | SDG | LB |
| 2009 | 2 | 1 | STL | T |

### 11. Pos: position labels at different levels of detail

**Count:** 22 different labels.

All labels (count, draft years used): WR (348, 2009–2019), DB (326, 2009–2017), LB (255, 2009–2019), DE (249, 2009–2019), RB (243, 2009–2019), DT (220, 2009–2019), T (200, 2009–2019), TE (164, 2009–2019), CB (147, 2015–2019), G (141, 2009–2019), QB (128, 2009–2019), S (94, 2015–2019), OLB (69, 2015–2018), C (66, 2009–2019), OL (40, 2011–2017), ILB (34, 2015–2018), K (21, 2009–2019), P (20, 2009–2019), FB (13, 2013–2017), NT (11, 2012–2017), DL (6, 2011–2017), LS (5, 2015–2019). Some may describe the same players at different detail (for example a general label beside specific ones); the dictionary only says 'Position'.

| draft_year (from file name) | Pick | Rnd | Tm | Pos |
|---|---|---|---|---|
| 2009 | 14 | 1 | NOR | DB |
| 2015 | 11 | 1 | MIN | CB |
| 2015 | 30 | 1 | GNB | S |

### 12. Every column is stored as text

**Count:** 24 of 29 columns hold only numbers but are stored as text.

The .xls files are web pages (HTML tables), so every value is text. Numeric columns: Rnd, Pick, Age, To, AP1, PB, St, wAV, DrAV, G, Cmp, Att (Passing), Yds (Passing), TD (Passing), Int (Passing), Att (Rushing), Yds (Rushing), TD (Rushing), Rec, Yds (Receiving), TD (Receiving), Solo, Int (defense), Sk.

| draft_year (from file name) | Pick | Rnd | Tm | Pos | Age | wAV | G |
|---|---|---|---|---|---|---|---|
| 2009 | 1 | 1 | DET | QB | 21 | 133 | 249 |
| 2009 | 2 | 1 | STL | T | 23 | 10 | 45 |
| 2009 | 3 | 1 | KAN | DE | 23 | 34 | 122 |

### 13. (blank header) column holds link text, not data

**Count:** 2475 rows say 'College Stats', 325 are blank.

This is the text of a link on the publisher's page.

| draft_year (from file name) | Pick | Rnd | Tm | Pos | (blank header) |
|---|---|---|---|---|---|
| 2009 | 1 | 1 | DET | QB | College Stats |
| 2009 | 2 | 1 | STL | T | College Stats |
| 2009 | 3 | 1 | KAN | DE | College Stats |

### 14. Columns the data dictionary does not define

**Count:** 4 columns.

Tm, Player, College/Univ, (blank header). Also: St is defined, but 'primary starter' is not (data_provenance.md, section 8).

| draft_year (from file name) | Pick | Rnd | Tm | Pos | College/Univ | (blank header) |
|---|---|---|---|---|---|---|
| 2009 | 1 | 1 | DET | QB | Georgia | College Stats |
| 2009 | 2 | 1 | STL | T | Baylor | College Stats |
| 2009 | 3 | 1 | KAN | DE | LSU | College Stats |

## Checks that found no problems

- Last year (To) earlier than the draft year: 0 rows. Impossible: a player cannot finish before he is drafted.
- Years as starter (St) more than the seasons from draft to last year: 0 rows. Implausible: St should not exceed To - draft year + 1. Players with a blank To are not counted.
- Starter years (St) recorded for players with no games (G blank): 0 rows. Implausible: a player with no recorded games is listed as a starter.
- Pro Bowls (PB) more than seasons played: 0 rows. Implausible.
- Completions greater than pass attempts: 0 rows. Impossible.
- Receiving TDs greater than receptions: 0 rows. Impossible.
- Age outside 20 to 30 at the draft: 0 rows. Implausible for a draft pick (checked range 20 to 30).
- Tm: same text spelled more than one way (ignoring case, spaces, punctuation): 0 groups, 0 rows.
- Pos: same text spelled more than one way (ignoring case, spaces, punctuation): 0 groups, 0 rows.
- College/Univ: same text spelled more than one way (ignoring case, spaces, punctuation): 0 groups, 0 rows. None found. Style varies but no school appears twice: 63 names abbreviate 'St.', 4 spell out 'State' (Missouri State, Colorado State-Pueblo, NE State (OK), Albany State (GA)).
- Draft year outside 2009–2019: 0 rows. From the file names.
- Last year (To) after the download year (2026): 0 rows. Impossible: data downloaded 2026-11-18.
