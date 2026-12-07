# Data Provenance

*Written by scripts/01_get_raw_data.R. Do not edit by hand; rerun the script.*

## Source

- **Publisher:** Pro Football Reference, part of Sports Reference LLC
- **Dataset:** NFL draft pages, one per draft year, 2009-2019 (table "Drafted Players")
- **Terms of use:** https://www.sports-reference.com/data_use.html and https://www.sports-reference.com/termsofuse.html (clause 5)
- **AI use:** the terms bar using site content to prompt or instruct AI models. The student raised this with the course instructor and reported the instructor's go-ahead on 2026-12-07.

## How the files were obtained (by hand, not by script)

The files cannot be downloaded by a script: each one is generated in the browser by the page's export menu, and the publisher's terms forbid automated access without written permission.

1. Open the draft page for the year in a web browser, e.g. https://www.pro-football-reference.com/years/2009/draft.htm.
2. Above the "Drafted Players" table, open **Share & Export** and choose **Get as Excel Workbook**.
3. Save the file as `<year> NFL Draft.xls` and place it in `data/raw/` unchanged.
4. The data dictionary (`NFL Draft List Glossary.txt`): the student copied the column definitions from https://www.pro-football-reference.com/about/glossary.htm into a Google Doc, downloaded it as plain text (.txt), and placed it in `data/raw/` unchanged.

## Files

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

**Total player rows:** 2800 across 11 files. Last checked: 2026-12-07 15:20:08 PST.
