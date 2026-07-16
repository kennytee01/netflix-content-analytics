# netflix-content-analytics
Data cleaning, EDA, and an interactive Power BI dashboard analyzing 8,800+ Netflix titles — covering content mix, ratings distribution, country-level catalog breakdown, and content growth trends. Built as an internship deliverable for AnalystLab Africa using SQL Server and Power BI.

# Online Content Analytics Dashboard — Netflix Titles Analysis

**Internship Deliverable — AnalystLab Africa**
**Author:** Timothy Kehinde Promise
**Tools:** SQL Server, Power BI

---

## Business Problem

Leadership needed a clear view into Netflix's content catalog — how much content exists, how it splits between Movies and TV Shows, which countries and content ratings dominate the library, and how the catalog has grown over time. This analysis turns raw title-level data into a stakeholder-ready view supporting content strategy and catalog planning decisions.

## Data Source

Netflix Titles Dataset. Data as of May 19, 2024.
Source: [Netflix Movies and TV Shows — Kaggle](https://www.kaggle.com/datasets/shivamb/netflix-shows)

Cleaned Dataset; Netflix Cleaned - [`/csv/netflix_clean.csv`](./netflix_clean.csv).

- Raw records: 8,807
- Columns: 12 (plus 1 derived column added during cleaning)

## Data Dictionary

| Column | Description |
|---|---|
| `show_id` | Unique identifier for each title (primary key, no missing values) |
| `type` | Content format — `Movie` or `TV Show` |
| `title` | Name of the title. Not guaranteed unique — some titles are reused across different years/versions, so `show_id` is the reliable unique key, not `title` |
| `director` | Director(s) of the title. Missing for 2,634 rows, labeled `Unknown` |
| `cast` | Cast members. Missing for 825 rows, labeled `Unknown` |
| `country` | Country/countries of production. Missing for 830 rows, labeled `Unknown`. Titles with multiple countries are stored as a comma-separated string in the source data and were split into individual rows for country-level analysis |
| `date_added` | Date the title was added to the platform. Missing for 98 rows |
| `date_added_status` | **Derived column**, added during cleaning. Flags each row as `Available` or `Unknown` based on whether `date_added` exists, so missing dates are visible rather than silently dropped |
| `release_year` | Year the title was originally released |
| `rating` | Content rating (see Rating Definitions below). 4 rows had ratings misclassified as duration values (e.g. "90 min") during data entry — corrected during cleaning |
| `duration` | Length of the content — minutes for Movies, number of seasons for TV Shows |
| `listed_in` | Genre(s)/category tags for the title |
| `description` | Short synopsis of the title |

## Rating Definitions

| Rating | Meaning |
|---|---|
| `G` | General Audience — suitable for all ages |
| `PG` | Parental Guidance Suggested |
| `PG-13` | Parents Strongly Cautioned — some material may be unsuitable for children under 13 |
| `R` | Restricted — under 17 requires an accompanying parent or guardian |
| `NC-17` | No one 17 and under admitted |
| `TV-Y` | Suitable for all children |
| `TV-Y7` | Directed to older children (age 7+) |
| `TV-G` | General audience, suitable for all ages |
| `TV-PG` | Parental Guidance Suggested |
| `TV-14` | Parents strongly cautioned — unsuitable for children under 14 |
| `TV-MA` | Mature Audience Only — not suitable for viewers under 17 |
| `UR` | Unrated. Used in this dataset to correct rows where duration values had been mistakenly entered into the rating field |

## Data Cleaning

Cleaning logic was built and executed in SQL Server.

- Checked every column individually for nulls before deciding how to handle each one, rather than applying one blanket rule
- Replaced missing `director`, `cast`, `country`, `rating`, and `duration` with `Unknown` (or `Not_Rated` for rating) rather than deleting rows — preserves the title record since the missing field doesn't affect the title's identity
- **Kept** rows with missing `date_added` rather than deleting them; added a derived `date_added_status` column flagging each row as `Available` or `Unknown`, so the gap is visible in reporting instead of silently dropped
- Found and corrected 4 rows where duration values ("90 min") had been mistakenly entered into the `rating` column — reassigned duration correctly and set rating to `UR` (Unrated)
- Checked for and removed duplicate titles using a partition-based approach across all descriptive fields (title, type, director, cast, country, date_added, release_year, rating, duration, listed_in, description) — 8 true duplicates found and removed, keeping the earliest `show_id`
- Verified `show_id` had zero missing values, confirming it as a reliable primary key

Full logic: [`/sql/01_data_cleaning.sql`](./Netflix_Data_Cleaning.sql)

## Data Modeling — Country Field Correction

The `country` column originally stored co-produced titles as a single comma-separated string (e.g. `"United States, India, France"`). Counting this field directly returned **749 distinct values** — this was counting unique *combinations* of countries, not actual countries.

**Fix applied in Power Query:** split the `country` column by delimiter (comma) into rows, so each title-country pair became its own row, then trimmed whitespace and re-checked for blanks introduced by leading/trailing commas in the source data. Blank values were labeled `Unknown` rather than removed, consistent with how missing data was handled elsewhere in this project.

**Corrected distinct country count: 123** — the `Unknown` category was intentionally kept visible in the Top Countries visual rather than filtered out, to keep the data gap transparent rather than hidden.

## Analysis Approach

- **SQL (SQL Server)** — data cleaning and exploratory analysis, answering 10 core business questions (content mix, top countries, top ratings, top genres, top directors, content growth over time, etc.)
- **Power BI** — interactive dashboard summarizing catalog composition, geographic distribution, ratings mix, and content growth over time

## Key Insights

- The catalog contains **8,801 unique titles** (by `show_id`), split **69.6% Movies / 30.4% TV Shows**
- **United States dominates content volume** (3.7K titles), followed by India (1.0K) and United Kingdom (0.8K)
- **TV-MA is the most common content rating** (3.8K titles), followed by TV-14 (2.4K) — the catalog skews toward mature/teen content rather than younger audiences
- **Content additions grew sharply after 2015**, peaking around 2019–2020, reflecting Netflix's major content expansion period before leveling off
- **123 distinct countries** are represented in the catalog once co-production strings were correctly split — a materially different (and more accurate) figure than the uncorrected 749

## Business Recommendations

**1. Content strategy should account for the ratings skew toward mature audiences**
With TV-MA and TV-14 combined representing the majority of the catalog, any initiative aimed at growing younger-audience engagement (TV-Y, TV-G, PG) would be starting from a small existing base — recommend auditing whether this matches current subscriber demographics or represents a content gap.

**2. Treat the US, India, and UK as core content markets, not equal peers**
The US alone accounts for roughly 3x the content volume of the next-largest market (India). Recommend distinguishing "content depth" markets (US) from "content growth" markets (India, UK) when planning regional investment, rather than applying a uniform strategy.

**3. Investigate the post-2020 plateau in content additions**
Growth in new titles slowed after peaking around 2019–2020. Recommend a follow-up analysis into whether this reflects a deliberate strategy shift (quality over quantity), licensing cost changes, or reduced original production — this dataset alone can show the trend but not the cause.

**4. Standardize data entry to prevent rating/duration field mix-ups**
Several rows had duration values entered into the rating field, suggesting a form or manual-entry issue upstream. Recommend flagging this to whoever owns the source data pipeline, since it's a repeatable error pattern, not a one-off.

## Dashboard

![Online Content Analytics Dashboard](./screenshots01_dashboard_overview.png)

## Limitations

- Country and genre fields store multiple values as a single comma-separated string in the source data; multi-value fields were split for country-level analysis but the same correction was not yet applied everywhere the source field is used, so any other visual referencing raw `country` or `listed_in` values should be checked for the same issue
- `date_added` is missing for 98 titles; these are flagged as `Unknown` rather than excluded, but content-growth-over-time analysis inherently excludes them since there's no date to plot
- Data reflects a single snapshot (as of May 19, 2024) — no ability to track catalog changes over time beyond what `date_added` captures retrospectively

## Repository Structure

```
netflix-content-analytics/
├── README.md
├── sql/
│   ├── 01_data_cleaning.sql
│   └── 02_eda_queries.sql
├── dashboard/
│   └── Netflix_Data_project.pbix
└── screenshots/
    └── 01_dashboard_overview.png
```
