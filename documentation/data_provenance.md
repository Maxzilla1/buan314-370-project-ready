# Data Provenance

This file is written by hand, except the **File facts** block in section 6, which `scripts/01_get_raw_data.R` rewrites on every run. Each statement points to the page or file that supports it. **UNVERIFIED** marks anything a publisher page could not confirm. Those items are for the student to settle.

Pages read on 2026-12-07:
- [T] Sports Reference Terms of Use: https://www.sports-reference.com/termsofuse.html
- [D] SR and Data Use: https://www.sports-reference.com/data_use.html
- [H] Sports Reference home page: https://www.sports-reference.com/
- [K1] Knowledge Base, "How to Download Data": https://faq.sports-reference.com/portal/en/kb/articles/how-to-download-data
- [K2] Knowledge Base, "How to Share Data": https://faq.sports-reference.com/portal/en/kb/articles/how-to-share-data
- [K3] Knowledge Base, "Football Data": https://faq.sports-reference.com/portal/en/kb/articles/football-d
- [R] The raw files themselves: column definitions (header tooltips) inside each `data/raw/<year> NFL Draft.xls`
- [S] Pro Football Reference data sources page: https://www.pro-football-reference.com/about/sources.htm. The student opened it and pasted its text on 2026-12-07.
- [C] Pro Football Reference data coverage page: https://www.pro-football-reference.com/about/coverage.htm. The student opened it and pasted its text on 2026-12-07.
- [A] Pro Football Reference Approximate Value page: https://www.pro-football-reference.com/about/approximate_value.htm. The student opened it and pasted its text on 2026-12-07.

Claude could not read the pages on pro-football-reference.com directly. They showed a bot-verification page to Claude's browser, which was not bypassed. Their content here comes from what the student read and pasted.

## 1. Source and publisher

| Item | Record | Support |
|---|---|---|
| Data set | NFL draft tables, one page per draft year, 2009–2019, from Pro Football Reference | Page addresses in section 2 |
| Publisher | Sports Reference LLC, which runs Pro-Football-Reference.com | [H] lists Pro Football Reference under "Also from Sports Reference". [T] opening paragraph: the terms cover all websites owned or operated by Sports Reference LLC. [A] footer: Pro-Football-Reference.com pages are copyright Sports Reference LLC. |
| Who collected the data | The publisher credits most of its data to the work of Pete Palmer, Ken Pullis and Gary Gillette. The page names other contributors only for specific data (comebacks, training camps, Vegas lines, pre-1982 sacks, awards voting, pre-1970 participation, pre-1994 play-by-play, pre-1960 box scores, pre-1932 statistics). None of them is named for draft data. | [S], first sentence (pasted by the student on 2026-12-07); [K3], section "Sources" |
| How the data were collected | **Not stated by the publisher.** [S] names sources but describes no collection methods, and it names no source for draft data specifically. The student confirmed on 2026-12-07 that the publisher does not say how the data were collected. Listed as a known limit in section 8. | [S]; [C]; [K3]; student's check (2026-12-07) |

## 2. Address and date

| Item | Record | Support |
|---|---|---|
| Page addresses | `https://www.pro-football-reference.com/years/<year>/draft.htm`, 2009 to 2019 (each file's address is in section 6) | macOS download record on each file ("Where from") |
| File address | None. Each file is generated in the browser from the page's table, so it has no address of its own. | [K1] step 2: "Get as Excel Workbook" downloads the table straight to a spreadsheet |
| Download date and time | 2026-11-18, 23:42–23:43 UTC (3:42–3:43 pm Pacific); exact time per file in section 6 | macOS download record on each file |
| Data dictionary | Text from https://www.pro-football-reference.com/about/glossary.htm, copied by the student on 2026-11-18 and saved as a .txt file on 2026-11-18 23:33 UTC | Student's statements (2026-12-07) for the page and the copy date; macOS download record for the save time |

## 3. Version

| Item | Record | Support |
|---|---|---|
| Release or "last updated" date | The publisher gives no release or version for the draft tables, only a site-wide "Site last updated" time. On 2026-12-07 every draft page (2009–2019) showed "Site last updated: Monday, December 7, 2:32PM" (no time zone shown). That stamp describes the site on the day it was read, not the files downloaded on 2026-11-18. | The student's check of all 11 draft pages, 2026-12-07 |
| Version used in this project | The site as it stood when the files were downloaded: **2026-11-18, 23:42–23:43 UTC**. The SHA-256 checksums in section 6 identify the exact files. | Section 2 (download times); [T] clause 4 (the publisher may update information at any time without notice); the exported files carry no date of their own (checked 2026-12-07). Not a publisher statement: active players show a "To" (last year) of 2026, so career totals run into the 2026 season. |

## 4. License and citation

| Item | Record | Support |
|---|---|---|
| Terms of use | Using and publishing data from individual pages is welcomed, if Sports Reference is credited as the source; the restrictions in clause 5 still apply. | [T] clause 5, "Permitted Use", the "guiding principles" paragraph: use should "explicitly credit SRL as the source of the data to the maximum extent possible". |
| Restrictions that matter here | No automated access (scripts, bots, scrapers) without written permission. No building a competing database. No use of site content to prompt or instruct AI models. | [T] clause 5, bullet list after "you may not". [D] repeats these bullets. |
| Teaching use | Teachers may print pages for students if the page's address is credited. | [T] clause 6, "Teachers and Search Engines", first paragraph |
| Redistribution | Some of the publisher's data licenses rule out any redistribution; the page does not say which data sets. Facts themselves cannot be copyrighted. | [D], paragraphs after the bullet list ("additional mitigating factors"; "copyright law is clear…") |
| AI use for this project | The student raised the AI clause with the course instructor and reported the instructor's go-ahead on 2026-12-07. | Student's statement; prompt log, 2026-12-07 |
| Raw files in the public repository | Committed on 2026-12-07 at the student's decision, after the redistribution and player-name concerns were raised | Prompt log, 2026-12-07 |
| Publisher's preferred citation | The share tool on the 2009 draft page produced this line at the bottom of the table: "Provided by Pro-Football-Reference.com: View Original Table", with "View Original Table" linking to the page's draft table, then "Generated 12/7/2026." | [K2], last paragraph, asks users to include this citation. The wording was copied by the student from the 2009 draft page (Export Data → Modify, Export & Share Table) on 2026-12-07. |
| Suggested citation (publisher's form, adapted) | Provided by Pro-Football-Reference.com: View Original Table, https://www.pro-football-reference.com/years/2009/draft.htm#drafts (and the same address for each draft year 2009–2019). Generated 11/18/2026. | The publisher's form above, with two changes: the date is when these files were downloaded, not when the share tool was opened; and the link drops the share tool's tracking tags (`?sr&utm_…`) but keeps the table anchor `#drafts`. |

## 5. How obtained

Manual download, because it could not be scripted. The export is made in the browser ([K1]), and [T] clause 5 forbids automated access without written permission.

1. Open the draft page for the year in a web browser, for example https://www.pro-football-reference.com/years/2009/draft.htm.
2. Click **Export Data** just above the draft table, then choose **Get as Excel Workbook** ([K1], steps 1–2).
3. The browser saves the file. The student then renamed each file to `<year> NFL Draft.xls` (confirmed by the student on 2026-12-07). The name the browser originally gave it was not recorded. Renaming does not change a file's contents or its checksum.
4. Copy the file into `data/raw/` unchanged. (On 2026-12-07 the student copied the 2026-11-18 downloads from `Desktop/BUAN 314`; they are byte-for-byte identical.)
5. Data dictionary: the student copied the column definitions from https://www.pro-football-reference.com/about/glossary.htm into a Google Doc, downloaded it as plain text (.txt), and copied it into `data/raw/` unchanged. Its definitions match, word for word, the header tooltips inside the exported files [R].

## 6. File facts

<!-- FILE FACTS START: written by scripts/01_get_raw_data.R, do not edit inside this block -->
| File | Source address | Downloaded (macOS record) | Size (bytes) | First recorded | SHA-256 | Player rows x columns |
|---|---|---|---|---|---|---|
| 2009 NFL Draft.xls | https://www.pro-football-reference.com/years/2009/draft.htm | 2026-11-18 23:43:14 +0000 | 399,428 | 2026-12-07 15:19:34 PST | `471d934a7c73eaab50a026734cd3130fa89d0eb531ea11003afa266a4d9825a7` | 256 x 29 |
| 2010 NFL Draft.xls | https://www.pro-football-reference.com/years/2010/draft.htm | 2026-11-18 23:43:07 +0000 | 397,720 | 2026-12-07 15:19:34 PST | `946f4e70a7279948ff79f49d0ca13b26f29db678329d9f68f1b0b73aa24b02b2` | 255 x 29 |
| 2011 NFL Draft.xls | https://www.pro-football-reference.com/years/2011/draft.htm | 2026-11-18 23:43:01 +0000 | 396,473 | 2026-12-07 15:19:34 PST | `688c456a195ebdfbe398e8176f1b1e19934bc2e99c84c0462782545d1c065bc6` | 254 x 29 |
| 2012 NFL Draft.xls | https://www.pro-football-reference.com/years/2012/draft.htm | 2026-11-18 23:42:57 +0000 | 395,191 | 2026-12-07 15:19:34 PST | `aa9773488039e897893992199f2b42687d81bb16079c8455c499154e6053ffad` | 253 x 29 |
| 2013 NFL Draft.xls | https://www.pro-football-reference.com/years/2013/draft.htm | 2026-11-18 23:42:50 +0000 | 396,622 | 2026-12-07 15:19:34 PST | `73e069bb0161a14599ff4d88d6362dc1e390216eacde507ae7c4f29302f9789e` | 254 x 29 |
| 2014 NFL Draft.xls | https://www.pro-football-reference.com/years/2014/draft.htm | 2026-11-18 23:42:45 +0000 | 399,815 | 2026-12-07 15:19:34 PST | `478fafb3fc8feda92ffd38ed5116a1ddadb1a98d18bacec8c9d8e63f6547c239` | 256 x 29 |
| 2015 NFL Draft.xls | https://www.pro-football-reference.com/years/2015/draft.htm | 2026-11-18 23:42:40 +0000 | 399,867 | 2026-12-07 15:19:34 PST | `5c509424a944d9f45f1a62d572f6e9e19b1201c9e4d9af3b105f53a98fad404d` | 256 x 29 |
| 2016 NFL Draft.xls | https://www.pro-football-reference.com/years/2016/draft.htm | 2026-11-18 23:42:33 +0000 | 395,478 | 2026-12-07 15:19:34 PST | `428ba9f16ccd15081231c520b0f6cee96263d5886648a7db6edb3f46d0527800` | 253 x 29 |
| 2017 NFL Draft.xls | https://www.pro-football-reference.com/years/2017/draft.htm | 2026-11-18 23:42:27 +0000 | 395,298 | 2026-12-07 15:19:34 PST | `c4dcdb5266694baba7ed61f46bca167610802cff2eeaddeb2fa5f0950ed9065f` | 253 x 29 |
| 2018 NFL Draft.xls | https://www.pro-football-reference.com/years/2018/draft.htm | 2026-11-18 23:42:21 +0000 | 400,040 | 2026-12-07 15:19:34 PST | `ed70d42f2202b9805c014042441419c8704a26fb62331ecd8c837d5dfab5ce69` | 256 x 29 |
| 2019 NFL Draft.xls | https://www.pro-football-reference.com/years/2019/draft.htm | 2026-11-18 23:42:08 +0000 | 397,594 | 2026-12-07 15:19:34 PST | `f2951d8b92af4172235a7ed8f494f6e0ce45a9d3bb1a1f5ccf7abbc665d27150` | 254 x 29 |
| NFL Draft List Glossary.txt | https://www.pro-football-reference.com/about/glossary.htm (text copied by the student into a Google Doc and exported as .txt) | 2026-11-18 23:33:03 +0000 |   1,503 | 2026-12-07 15:19:34 PST | `a7c636f0f0482fbc73d9f886d8582975c5e7bc34872858843a8b055cc36dc231` | not a data table |

**Total player rows:** 2800 across 11 files. Facts last changed: 2026-12-20 20:08:26 PST.
<!-- FILE FACTS END -->

## 7. What it covers

| Item | Record | Support |
|---|---|---|
| One row | One player selected in the NFL draft (one pick) | [R] tooltip for Pick: "Overall Selection in Draft". Script 01 check: each year's picks run from 1 to the last pick with no gaps or duplicates. |
| Period | Draft classes 2009–2019. Career columns (games, AV, starts) run from the draft to the player's last season ("To"), as of the download. | Page addresses; [R] tooltip for To: "Last Year" |
| Place and population | NFL draft picks, rounds 1–7; the files hold no supplemental-draft picks | [R] tooltip for Rnd says supplemental picks are marked "S"; none appear in the 2,800 rows (counted 2026-12-07) |
| How the publisher collected it | **Not stated by the publisher** (who is credited is in section 1) | Section 1 |

## 8. Known limits

| Limit | Support |
|---|---|
| The publisher gives no guarantee that the data are complete or accurate, and may correct or update them at any time without notice. A new download may differ from these files; the checksums in section 6 identify the exact version used. | [T] clause 4, "Inaccuracies" |
| Tackles are unofficial. They are recorded consistently from 1994, which covers this whole period. | [R] tooltip for Solo |
| Rushing yards and attempts exclude sacks. | [R] tooltips for rushing Att and Yds |
| wAV is a weighted career total: 100% of the best season's AV, 95% of the second best, 90% of the third, 85% of the fourth, and so on. It is not the same as "career AV", which is the plain unweighted sum. | [R] tooltip for wAV; [A], section "Weighted Career Approximate Value" |
| AV is a rough measure. Its creator, PFR founder Doug Drinen, says it is "not meant to be a be-all end-all metric". He says a small gap between two players (for example 16 vs 14) says little about those two individuals, though it does separate groups of players. | [A], opening section (Drinen's description of the intent) |
| AV is built from other columns in the files. For linemen and defensive players it uses games played, games started, and All-Pro or Pro Bowl status. So wAV and DrAV overlap by construction with G, AP1 and PB, and with starting (St). | [A], "Full Approximate Value Methodology", sections "Offensive line" and "Defense" |
| AV depends on team results. Each team's offensive and defensive points are shared among its players, so players on stronger teams tend to get more AV. | [A], "Full Approximate Value Methodology", opening formulas for "Offense" and "Defense" |
| DrAV counts only the value a player produced for the team that drafted him. | [R] tooltip for DrAV |
| St counts years as the primary starter for his team at his position. **The publisher does not define "primary starter"**: the student found no definition on 2026-12-07. How many starts make a season count is unknown, and that matters because St is the basis of the yes/no target (starter for 3 or more seasons). | [R] tooltip for St; student's search, 2026-12-07 |
| The publisher does not say how the data were collected, and it names no source for draft data, so the collection method cannot be checked. | Section 1; [S]; [C] |
| Who is missing: players who were not drafted. This follows from the row definition; it is not a publisher statement. | Section 7, "One row" |
| Coverage over time: every statistic column in these files is complete well before the 2009 draft class, so coverage does not change within 2009–2019. The coverage page gives player season stats since 1920, rushing attempts since 1933, interceptions since 1940, sacks since 1960 and tackles since 1994. The page does not mention draft data, Approximate Value (wAV, DrAV), All-Pro or Pro Bowl selections, or years as primary starter (St). | [C], the general list and the "complete from a certain year onwards" list |
| Changes in definitions over time: **UNVERIFIED**. The coverage page lists when each statistic starts, not whether its definition changed. The AV page describes its kicking and punting methods as current ("At the moment", "Right now"), so the method can change, but it gives no history of changes. The student checked the four archived development posts linked from [A] on 2026-12-07: they present the current version as the best approximation and give no change history. Left open by the student's decision; on 2026-12-20 the student decided to keep it open and state it in the report's limitations. | [C]; [A], sections "Kickers" and "Punters" and the footnote's archive links; student's review, 2026-12-07 |
