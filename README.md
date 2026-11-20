# ⚽ FOOTBALL HISTORY — International Football Data Intelligence

> Data warehouse and Power BI dashboard covering **150 years of international football** (1872 → 2026):
> results, goalscorers, penalty shootouts, World Cups, FIFA ranking and data quality.

![DuckDB](https://img.shields.io/badge/DuckDB-embedded%20OLAP-FFF000?logo=duckdb&logoColor=black)
![dbt](https://img.shields.io/badge/dbt-1.9.4-FF694B?logo=dbt&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Desktop-F2C811?logo=powerbi&logoColor=black)
![Python](https://img.shields.io/badge/Python-3.x-3776AB?logo=python&logoColor=white)
![Tests](https://img.shields.io/badge/dbt%20tests-~310-13A58A)

---

## Table of Contents

1. [Problem Statement and Target Audience](#1-problem-statement-and-target-audience)
2. [Technologies](#2-technologies)
3. [Data Sources](#3-data-sources)
4. [Architecture](#4-architecture)
5. [dbt Models](#5-dbt-models)
6. [Data Quality and Tests](#6-data-quality-and-tests)
7. [Star Schema](#7-star-schema)
8. [KPIs, Metrics and Analyses](#8-kpis-metrics-and-analyses)
9. [Power BI Dashboard](#9-power-bi-dashboard)
10. [Key Results](#10-key-results)
11. [Problems Encountered and Solutions](#11-problems-encountered-and-solutions)
12. [Limitations and Open Points](#12-limitations-and-open-points)
13. [Installation and Execution](#13-installation-and-execution)
14. [Improvement Ideas](#14-improvement-ideas)
15. [Credits](#15-credits)

---

## 1. Problem Statement and Target Audience

**Problem statement.** How has international football evolved since 1872? Are teams scoring more or fewer goals, does home advantage exist, who are the best scorers, what do penalty shootouts and World Cups tell us, does the FIFA ranking help predict results — and **can we trust the data?**

**Target audience:** sports analysts, federations and sports managers, journalists and fans, decision-makers looking for summary indicators.

**Questions the project answers:**

- Is football becoming more or less offensive?
- Is home advantage real, and does it disappear on neutral ground?
- When, how and by whom are goals scored?
- Who wins penalty shootouts? Does shooting first help?
- How have the World Cups evolved (goals, attendance, honours list)?
- Does the FIFA ranking predict the result of a match?
- What is the coverage and reliability of the goalscorer data?

---

## 2. Technologies

| Layer | Tool | Role |
|---|---|---|
| Language | **Python 3** (venv) | export scripts, analysis notebooks |
| Exploration | **Jupyter Notebooks** (pandas, DuckDB, seaborn) | profiling and quality control of the sources |
| Database | **DuckDB** (`dev.duckdb`) | local storage, analytical SQL |
| Transformation | **dbt Core 1.9.4** + **dbt-duckdb 1.9.2** | staging → intermediate → marts, tests |
| dbt packages | **dbt_utils** | surrogate keys, combination tests |
| Export | **pandas + openpyxl** | generation of `marts.xlsx` |
| BI | **Power BI Desktop** (DAX, DAX query view, Power Query) | model, measures, visuals |
| Versioning | Git (recommended) | tracking of models and tests |

---

## 3. Data Sources

Data from **Kaggle**, loaded into DuckDB (`raw_*` tables).

| Source | Grain | Volume | Content |
|---|---|---|---|
| `results` | 1 match | **49,945** matches (1872-11-30 → 2026-10-06) | date, teams, scores, tournament, city, country, neutral ground |
| `goalscorers` | 1 goal | **47,914** raw rows → **47,904** after cleaning | date, teams, credited team, scorer, minute, penalty, own goal |
| `shootouts` | 1 penalty shootout | **700** shootouts (1967 → 2026) | winner, first shooter |
| `former_names` | 1 former team name | **36** rows, **28** renamed teams | former name, current name, period |
| `world_cups` | 1 edition | **20** editions (1930 → 2014) | host, podium, goals, matches, attendance |
| `FIFA ranking` | 1 team × 1 date | **67,472** rows, **333** editions (1992-12-31 → 2024-06-20) | rank, points, confederation |

> ℹ️ The scores in `results` **do not include** penalty shootouts. `home_team` does not mean "playing at home": the `neutral` flag is essential.

---

## 4. Architecture

```mermaid
flowchart LR
  A[CSV Kaggle] --> B[(DuckDB<br/>raw_*)]
  B --> C[dbt staging<br/>stg_*]
  C --> D[dbt intermediate<br/>int_*]
  D --> E[dbt marts<br/>dim_* / fct_*]
  E --> F[export<br/>marts.xlsx]
  F --> G[Power BI<br/>model + DAX measures]
  E -.tests.-> H{{dbt tests<br/>~310}}
```

Indicative folder structure:

```text
projet_BI/
├── dev.duckdb                  # DuckDB database (raw_* tables + dbt models)
├── dbt_project.yml
├── packages.yml                # dbt_utils
├── models/
│   ├── staging/                # source.yml + stg_*.sql
│   ├── intermediate/           # int_*.sql (+ sub-folders by theme)
│   └── marts/                  # dim_*.sql, fct_*.sql + yml
├── tests/                      # singular tests (goalscorers, results, fifa…)
├── notebooks/                  # 01 to 04: profiling and checks
├── export_marts.py             # DuckDB → marts.xlsx
├── marts.xlsx                  # source of the Power BI report
└── README.md
```

---

## 5. dbt Models

### 5.1 Staging (cleaning)

| Model | Main operations |
|---|---|
| `stg_results` | typed dates and scores, cleaned text, **`match_key`** with sequence number (`daily_match_seq`) |
| `stg_goalscorers` | `'NA'` → `NULL`, minute as integer, **10 exact duplicates removed**, 69 identical rows with NA kept, team validation ∈ {home, away} |
| `stg_shootouts` | one shootout per match, winner and first shooter checked |
| `stg_former_names` | valid periods only |
| `stg_world_cups` | loaded as text then typed, attendance `1.045.246` → `1045246` |
| `stg_fifa_ranking` | typing, deduplication (team, date), points validation |

### 5.2 Intermediate (calculations)

| Model | Grain | Role |
|---|---|---|
| `int_match_results` | 1 match | tournament category (≈ 30 categories), stadium, result flags |
| `int_team_match_performance` | 1 team × 1 match | 2 rows per match: goals for/against, win, draw, clean sheet |
| `int_team_statistics` | 1 team | historical totals, points, percentages |
| `int_goals_enriched` | 1 goal | link to the match, credited team, period, goal type, `player_key` |
| `int_match_goals` | 1 match | aggregated goals, **`goal_data_status`** (Complete / Partial / Over-recorded / No goalscorer data / No goals (0-0) / Score attribution mismatch) |
| `int_team_goals` | 1 team × 1 match | official vs recorded goals |
| `int_player_goals` | 1 scorer | individual statistics (excluding own goals) |
| `int_unmatched_goals` | 1 unmatched goal | cause: ambiguous match, home/away swapped, shifted date, not found |
| `int_shootouts`, `int_team_shootouts` | 1 shootout / 1 team | link to results, consistency status |
| `int_team_name_history`, `int_world_cups`, `int_team_name_map` | — | name alignment (Germany FR → Germany, USA → United States…) |
| `int_fifa_ranking` | 1 team × 1 date | final rank, recalculated changes, 2018 method break |
| `int_team_fifa_summary` | 1 team | best rank, editions at No. 1, latest ranking |
| `int_match_fifa_context` | 1 match | ranking of both teams **just before** the match (ASOF join), favourite, upset |

### 5.3 Marts (star schema)

- **Dimensions:** `dim_date`, `dim_team`, `dim_tournament`, `dim_location`, `dim_player`, `dim_goal_type`, `dim_world_cup`.
- **Facts:** `fct_matches`, `fct_team_match_performance`, `fct_team_statistics`, `fct_goals`, `fct_match_goals`, `fct_team_match_goals`, `fct_player_statistics`, `fct_shootouts`, `fct_team_shootouts`, `fct_world_cups`, `fct_world_cup_podium`, `fct_fifa_ranking`, `fct_match_fifa_context`.

---

## 6. Data Quality and Tests

About **310 dbt tests**:

- **Generic (YAML)**: `unique`, `not_null`, `relationships` (facts → dimensions), `accepted_values`, `dbt_utils.unique_combination_of_columns`.
- **Singular (`tests/`)**: return the faulty rows; some are set to `warn`.
  - *goalscorers*: raw data quality, staging business rules, raw → staging reconciliation, integrity of `int_goals_enriched`, rate of unmatched goals, **recorded goals ≤ official score**, team names present in results, team/player consistency, marts reconciliation.
  - *results*: staging quality, integrity of `int_match_results`, symmetry of the 2 rows per match, statistics totals, marts reconciliation, unclassified tournaments.
  - *fifa / shootouts*: FIFA names missing from results, quality of the shootout matching.

**Intentional warnings (`warn`)**: Tahiti – New Caledonia pair in 1974, anomalies in the raw goalscorers data, shootouts following a non-drawn match (37), remaining unaligned FIFA names.

Run the tests:

```bash
dbt test                                   # all tests
dbt test --select path:tests/goalscorers   # one folder
dbt test --select int_fifa_ranking+        # a model and its dependants
```

---

## 7. Star Schema

```mermaid
erDiagram
  DIM_DATE       ||--o{ FCT_MATCHES : date_key
  DIM_TEAM       ||--o{ FCT_MATCHES : "home_team_key (active) / away_team_key"
  DIM_TOURNAMENT ||--o{ FCT_MATCHES : tournament_key
  DIM_LOCATION   ||--o{ FCT_MATCHES : location_key
  DIM_DATE       ||--o{ FCT_GOALS : date_key
  DIM_TEAM       ||--o{ FCT_GOALS : "scoring_team_key"
  DIM_PLAYER     ||--o{ FCT_GOALS : player_key
  DIM_GOAL_TYPE  ||--o{ FCT_GOALS : goal_type_key
  DIM_TEAM       ||--o{ FCT_TEAM_MATCH_PERFORMANCE : team_key
  DIM_TEAM       ||--o{ FCT_FIFA_RANKING : team_key
  DIM_DATE       ||--o{ FCT_FIFA_RANKING : date_key
  DIM_WORLD_CUP  ||--o{ FCT_WORLD_CUPS : world_cup_key
```

**Design rules**

- Keys are **surrogate keys** (`dbt_utils.generate_surrogate_key`); `date_key` is an integer `YYYYMMDD`.
- **Facts are never linked to each other.** They are related through a shared dimension (decade, team, tournament).
- `dim_team` plays several roles (home, away, scoring team, opponent, winner): **one active relationship** per fact, the others **inactive** (`USERELATIONSHIP`).
- Goals not matched to a match are not in `fct_goals`: they remain in `int_unmatched_goals`.

**Hierarchies:** Date → Month → Year → Decade · Confederation → Team · Category → Tournament · Country → City · Half → 15-min band → Minute · Decade → Edition.

---

## 8. KPIs, Metrics and Analyses

> A **metric** is a total or a count. A **KPI** is a rate, an average or an index. An **analysis** is a question asked of the KPIs.

**Base metrics:** number of matches, official goals, recorded goals, wins/draws/losses, penalty shootouts, FIFA points and rank, goals/matches/attendance of an edition.

**16 KPIs**

| # | KPI | Formula |
|---|---|---|
| 1 | Goals per match | official goals / matches |
| 2 | Win rate (home advantage) | wins / matches played |
| 3 | Points per match | (3 × W + D) / matches |
| 4 | Share of second-half goals | goals after the 45th minute / goals with a minute |
| 5 | Share of goals after the 75th minute | goals ≥ 75th minute / goals with a minute |
| 6 | Penalty rate | penalties / goals |
| 7 | Own-goal rate | own goals / goals |
| 8 | Goals per scoring match | player's goals / matches in which he scores |
| 9 | Team goal concentration | top scorer's goals / team's goals |
| 10 | Penalty shootout win rate | shootouts won / shootouts played |
| 11 | First-shooter advantage | shootouts won by the 1st shooter / shootouts with a known 1st shooter |
| 12 | Goals per match at the World Cup | goals / matches played |
| 13 | Average attendance per match | attendance / matches played |
| 14 | FIFA favourite win rate | wins by the higher-ranked team / ranked matches with different ranks |
| 15 | Rank change | previous rank − current rank |
| 16 | Goalscorer coverage rate | matches with recorded goals / matches in results |

**Analyses:** goal trends by decade · home advantage (neutral or not) · decisive moments (15-min bands) · top scorers and hat-tricks · reliance on penalties or on a single player · penalty shootouts · World Cup honours list · does the FIFA ranking predict results · data reliability · where football is played (host cities and countries).

---

## 9. Power BI Dashboard

### 9.1 Pages

| Page | Question | Main visuals |
|---|---|---|
| **01 Overview** | How has football evolved? | goals-per-match KPI, combo of matches + goals by decade, home advantage (neutral vs regular), score heat map, biggest margins, host cities and countries |
| **02 National Teams** | Who dominates? | **Team A vs Team B** comparison, head-to-head (H2H), decade curve, Home/Away/Neutral, Top 10, bubble chart |
| **03 Goals & Players** | Who scores, when, how? | histogram by 15-min band, top scorers, goal types, decade × minute heat map, reliance on penalties |
| **04 Competitions** | World Cups and penalty shootouts | *World Cup* view / *Shootouts* view (bookmarks) |
| **05 FIFA & Data Quality** | Does the ranking predict? Can the data be trusted? | favourite vs rank gap, rank evolution, editions at No. 1, goalscorer coverage |
| **06 Team Profile** *(drill-through)* | Team sheet | cards, win rate by decade, Home/Away/Neutral breakdown |

### 9.2 Getting started

1. `dbt run` then `python export_marts.py` → `marts.xlsx`.
2. Power BI: **Get data → Excel** → tick all sheets → *Transform data* → check the types.
3. Create the empty `_Mesures` table, the disconnected `Team A` / `Team B` tables, then the calculated columns (`Venue Type`, `Has Records`, `Venue Match`, `Score Label`, `Margin`, `Rank Gap Band`).
4. Paste the measures into the **DAX query view**, then **Update model with changes**.
5. Dark theme: background `#101C2C`, cards `#183047`, teal accent `#13A58A`, gold `#E9B95B`, text `#F3F4F1`.

### 9.3 DAX measure families

`Total Matches`, `Goals per Match`, `Home/Draw/Away Win %`, `Goal Coverage %` · `Matches Played`, `Wins`, `Win Rate`, `Points per Match`, `Goal Difference` · `…A` / `…B` (comparison via `TREATAS`) · `H2H …` · `Recorded Goals`, `Penalty Rate`, `Own Goal Rate`, `Second Half Rate`, `Hat-tricks`, `Top Scorer Share` · `WC Goals per Match`, `WC Avg Attendance`, `Titres` · `Shootouts`, `First Shooter Advantage`, `Shootout Win %` · `Favorite Won %`, `Upset %`, `Editions at No.1` · automatic texts (`Insight …`).

### 9.4 Rules to follow

- Relationships **dimension → fact only**, *Single* filter direction, *one-to-many* cardinality.
- Only one active relationship per (dimension, fact) pair; the secondary roles of `dim_team` are **inactive**.
- For page 2, use `fct_team_match_performance` (one team key) and not `fct_matches`.
- Never put `dim_team[team_name]` on an axis with a `…A` / `…B` measure.

---

## 10. Key Results

- **49,945** matches; goals per match: **4.5 to 5.6** in the 1870s-1890s, **2.53** in the 1980s, about **2.7-2.8** since 1990.
- **Home advantage:** on regular ground, home win **50.73%**, draw 22.82%, away win 26.44%; on neutral ground, **44.22%**, 22.39% and 33.40%. Overall: 24,473 home wins, 11,341 draws, 14,131 away wins.
- **Most frequent scores:** 1-0 (5,144), 1-1 (4,953), 0-0 (4,004), 2-0 (3,885), 2-1 (3,810); biggest margin: **Australia 31-0 American Samoa** (2001).
- **Teams:** Brazil 1,067 matches, 677 wins (63.4%); England 634 wins; Argentina and Germany 602.
- **Recorded goals:** 47,904; **936** own goals (1.95%); **3,266** penalties (6.82%); **55.58%** in the second half; **23.41%** after the 75th minute; 76-90 min band: **10,235** goals. Top scorer: **Cristiano Ronaldo (124 goals, 10 hat-tricks)**.
- **Coverage:** only **15,540** matches out of 49,945 (**31.11%**) have recorded goals.
- **Penalty shootouts:** 700 shootouts (41 in the 1970s → 157 in the 2010s); the first shooter is known for only **38.4%** of shootouts; he wins **52.42%** (141/269): difference **inconclusive**.
- **World Cups (1930-2014):** Brazil 5 titles, Germany 4, Italy 4, Argentina 2, Uruguay 2, England 1, France 1, Spain 1; record of **5.38 goals per match in 1954**.
- **FIFA:** 67,472 rows; Brazil was No. 1 in **148 editions**, ahead of Spain (64) and Argentina (36).
- **Former names:** 28 teams out of 337 changed name; `results` already uses current names (0 former names found).

---

## 11. Problems Encountered and Solutions

### 11.1 Data and dbt

| Problem | Cause | Solution |
|---|---|---|
| 894 matches with more goals than the official score | the team of an **own goal** was wrongly inverted: `team` is already the beneficiary team | `credited_team = team` (variable `own_goal_team_is_beneficiary`, default value `true`); *goals ≤ official score* test |
| Duplicates in goalscorers | 79 identical rows | 10 removed (scorer and minute known), **69 kept** (distinct goals with NA) |
| `'NA'` values | text in scorer and minute | `NULL`, goal kept |
| Two matches with the same key (Tahiti – New Caledonia, 1974) | same date, same teams, opposite scores | `daily_match_seq` in `match_key` + `warn` test |
| Goals not matched to matches | ambiguous match, home/away swapped, shifted date | `QUALIFY` + `int_unmatched_goals` with the cause |
| 69% of matches without scorers (0 recorded goals, 0% coverage) | goalscorers only covers a third of the matches | `goal_data_status` (Complete, Partial, No goalscorer data…) |
| Inconsistent `player_key` (46,924 relationship failures, 47 case duplicates) | key computed in two different ways | single key `MD5(LOWER(TRIM(scorer)))` computed **only once** in `int_goals_enriched` |
| `match_decade` as a decimal (1990.0) | floating-point division | `CAST(... AS INTEGER)` |
| 18 unclassified tournaments; "Afro-Asian" classified as Asia | incomplete `LIKE` rules and rule order | new rules, `afro-asian` before `asian` |
| FIFA names ≠ results (USA, IR Iran, Korea Republic…) | different conventions | `int_team_name_map` table (manual + former_names) |
| FIFA duplicate (Serbia and Montenegro / Serbia) | two names mapped to the same name on the same date | `QUALIFY` deduplication (results name first, then points) |
| 9 missing FIFA ranks; source `rank_change` wrong at first appearance | null values and initialisation value | rank recalculated from points; change recalculated |
| FIFA points not comparable before/after 2018 | change in calculation method | `ranking_method` column, separate comparisons |
| Attendance `1.045.246` | thousands separator in text | `regexp_replace` then cast |
| World Cup: names "Germany FR", "Soviet Union" | former names | mapping table + `stg_former_names` |
| 37 penalty shootouts after a non-drawn match | double ties from the 1970s-80s | kept and flagged (`warn`) |
| `fct_shootouts` = 699 instead of 700 | 1 shootout with no match in results | intended behaviour, documented |
| Invalid `arguments:` in test | syntax reserved for recent dbt versions | direct syntax (dbt 1.9.4) |
| Different figures across documents (49,944 / 49,945, 47,835 / 47,904) | data versions and distinct rows vs events | **49,945** matches and **47,904** goals retained |

### 11.2 Power BI

| Problem | Cause | Solution |
|---|---|---|
| `Column1/2/3` columns in `dim_location` | all columns as text: header not detected | *Transform data → Use first row as headers* |
| "50K" card instead of 49,945 | automatic abbreviation | *Callout value → Display units = None* |
| `date_key` type | numeric key read as a date | keep as *Whole number* |
| Fact → fact relationships created automatically | shared `match_key` | **delete** them; keep only dimension → fact |
| `dim_team` has several keys (home, away, opponent…) | multiple roles | 1 active relationship, the others inactive, `USERELATIONSHIP` |
| `Wins` = `Losses` and `Goals Scored` = `Goals Conceded` | 2 rows per match: without a team in context, everything cancels out | always filter or group by `dim_team[team_name]` |
| Identical attack vs defence | measures not filtered by `Team A` / `Team B` | `…A` / `…B` versions per match (`TREATAS`) |
| `Team A` / `Team B` | disconnected tables | `TREATAS(VALUES('Team A'[Team A]), dim_team[team_name])` |
| "Cannot find table 'Team A'" | table not created before the script | create `Team A` and `Team B` first (*Modeling → New table*) |
| Measures are not created | script executed (*Run*) but not saved | click **Update model with changes** |
| "Syntax for MEASURE is incorrect" | invisible characters or pasted code blocks | clear the editor, paste via Notepad, one measure per line |
| `USERELATIONSHIP` rejected | no relationship between the two columns | create the relationship (inactive) or use `TREATAS` |
| `RELATED(dim_team…)` in error | no active `fct_matches` → `dim_team` relationship | create the relationship or use `LOOKUPVALUE` |
| Identical shootouts for all decades | `fct_team_shootouts` has no date | use `fct_shootouts` (date_key) for decades |
| `rank_change_calc` displayed as **−6 instead of 6** | sign = previous rank − current rank; sum per team = net change | dedicated measures (places lost as a positive value, total movement) — see § 11.3 |

### 11.3 FIFA rank change (`rank_change_calc`)

- Convention: `rank_change_calc = previous rank − current rank` → **positive = places gained, negative = places lost**.
- A `team_name × rank_change_calc` chart sums all editions: the result is the **net change** over the period, with a sign.
- To display **places lost or gained as a positive value**, use dedicated measures:

```DAX
Biggest Rise (places) = MAX(0, MAX(fct_fifa_ranking[rank_change_calc]))
Biggest Drop (places) = -MIN(0, MIN(fct_fifa_ranking[rank_change_calc]))
Total Rank Movement   = SUMX(fct_fifa_ranking, ABS(fct_fifa_ranking[rank_change_calc]))
```

---

## 12. Limitations and Open Points

- goalscorers only covers **about a third** of the matches: a match without scorers is not a match without goals.
- A player is identified by their **recorded name**: two namesakes are merged, a different spelling splits a single player.
- Team points use 3 points per win for the whole history (2 points before 1995): they are meant for comparison, not for reproducing an official ranking.
- The FIFA ranking stops in **June 2024**; more recent matches have no up-to-date ranking (`has_recent_ranking`).
- World Cup data stops at **2014**.
- The first shooter is known for only 38.4% of shootouts: the first-shooter advantage analysis remains fragile.
- To check after each run: the `assert_team_statistics_integrity` test (team statistics totals) and the FIFA names still unaligned.

---

## 13. Installation and Execution

```bash
# 1. Environment
python -m venv venv
venv\Scripts\activate                 # Windows  (source venv/bin/activate on Linux/macOS)
pip install dbt-duckdb pandas openpyxl duckdb jupyter seaborn

# 2. dbt dependencies
dbt deps

# 3. Build the model
dbt run
dbt test

# 4. Optional variable (default behaviour recommended)
dbt run --vars "{own_goal_team_is_beneficiary: true}"

# 5. Export for Power BI
python export_marts.py                # produces marts.xlsx (close the file in Excel first)
```

Export script (excerpt):

```python
import duckdb, pandas as pd
con = duckdb.connect("dev.duckdb", read_only=True)
tables = [t for (t,) in con.execute(
    "select table_name from information_schema.tables "
    "where table_name like 'dim_%' or table_name like 'fct_%'").fetchall()]
with pd.ExcelWriter("marts.xlsx", engine="openpyxl") as w:
    for t in tables:
        con.execute(f"select * from main.{t}").df().to_excel(w, sheet_name=t, index=False)
con.close()
```

Then in Power BI: **Get data → Excel** (or **Refresh** if the report already exists), then check relationships and measures.

---

## 14. Improvement Ideas

- Add a `dim_match` dimension (one row per match) to filter goals by match attribute without linking facts to each other.
- Complete `dim_player` with a main team and handle namesakes.
- Extend the World Cup data beyond 2014 and the FIFA ranking beyond 2024.
- Automate the export and refresh (scheduling, CI).
- Add a simple result-prediction model based on the FIFA rank gap.

---

## 15. Credits

- Data: Kaggle datasets on international results (`results`, `goalscorers`, `shootouts`, `former_names`), the World Cup and the FIFA ranking — *to be completed with the exact links of the datasets used*.
- Tools: DuckDB, dbt, dbt_utils, Power BI.
- Author: *to be completed* — project carried out as part of a Master's in Business Intelligence.