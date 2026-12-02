<div align="center">

# Chinook Music Store

### SQL project · data-driven analysis · commercial recommendations

<img src="assets/chinook-cover.png" alt="Chinook Music Store SQL project cover" width="100%" />

**A MySQL 8 analysis of catalog demand, customer value, regional performance, retention risk, and product affinity.**

[View the presentation](docs/Rayan_Chinook_Presentation.pptx) · [View the SQL](sql/chinook_template.sql) · [View the task workbook](docs/Tasks-Chinook.docx)

</div>

---

## The executive story

Chinook is not simply a catalogue-sales problem. It is a decision problem across **acquisition, retention, and monetization**. This project turns the Chinook relational database into an actionable commercial view: where demand is concentrated, which products deserve promotion, which customers are cooling, and how recommendations can increase basket size.

The analysis uses **MySQL 8.0 / MySQL Workbench**, combining data-quality checks, multi-table joins, CTEs, window functions, date logic, customer segmentation, and market-basket analysis.

## At a glance

| 59 customers | 24 countries | 614 invoices | 3,503 tracks |
|:---:|:---:|:---:|:---:|
| customer profiles | global footprint | four-year transactions | 347 albums · 25 genres |

**Coverage:** January 2017 – December 2020  ·  **Core lens:** acquisition · retention · monetization

## What the analysis says

### 01 — Focus the domestic engine

The USA is the largest customer market, with **13 customers** and approximately **USD 523.06** in analysed revenue. **Rock contributes roughly 53.4% of USA sales**, making it the clearest starting point for advertising and catalogue merchandising. Alternative releases provide a strong adjacent opportunity.

### 02 — Localize international growth

Outside the USA, Rock remains the broadest revenue driver, while **Latin, Metal, and Alternative** reveal opportunities for regional campaigns and genre bundles. The commercial implication is straightforward: use the global catalogue, but do not use one global offer.

### 03 — Protect valuable customers early

Using a 180-day inactivity boundary, the analysis identifies a **37.3% churn rate**. A practical response is to trigger a “We Miss You” intervention around day 90, while recency is still recoverable, rather than waiting until the customer is fully inactive.

### 04 — Grow the basket, not only the customer count

Invoice-line self-joins uncover genres and albums that are purchased together. This supports checkout recommendations, multi-genre bundles, and album-level promotion designed to move customers beyond the observed basket-size benchmark of approximately **7.8 tracks**.

## Recommended commercial actions

| Priority | Action | Why it matters |
|---|---|---|
| **01** | Promote the USA Rock catalogue and adjacent Alternative releases | Concentrate spend where conversion potential is clearest. |
| **02** | Launch automated 90-day win-back journeys | Re-engage customers before the 180-day churn boundary. |
| **03** | Build Rock + Metal and Rock + Alternative bundles | Turn product affinity into higher basket size. |
| **04** | Curate country-specific catalogues | Match regional demand instead of pushing one universal offer. |
| **05** | Segment customers by recency, frequency, monetary value, and tenure | Protect high-LTV customers and prioritize recovery spend. |

## Analytical workflow

**Schema exploration → data audit → descriptive modelling → ranking and segmentation → affinity analysis → churn and CLV recommendations**

The SQL answers objective and subjective questions across customer geography, country and city revenue, top customers, top tracks, genre share, customer purchasing behaviour, churn, international markets, recommended albums, product affinity, regional risk, and one-year customer lifetime value.

### Techniques demonstrated

- CTEs and modular multi-stage queries
- `DENSE_RANK()` and `ROW_NUMBER()` for within-market ranking
- Multi-table joins across customers, invoices, invoice lines, tracks, albums, artists, and genres
- Self-joins for product-affinity and market-basket analysis
- `COALESCE()`, `CASE WHEN`, `COUNT(DISTINCT)`, and revenue-share calculations
- `DATEDIFF()`, `DATE_SUB()`, and dynamic date anchors for recency and churn
- RFM-style customer profiles and projected one-year CLV
- Primary-key, duplicate, and NULL-value validation

## Data model

The original relational schema is included for reference below. It maps the 11-table Chinook model used throughout the analysis.

<p align="center">
  <img src="assets/database_schema.jpeg" alt="Chinook relational database schema" width="85%" />
</p>

## Repository contents

```text
├── assets/
│   ├── chinook-cover.png          # Rendered front page from the project presentation
│   └── database_schema.jpeg       # Chinook relational schema
├── docs/
│   ├── Rayan_Chinook_Presentation.pptx
│   └── Tasks-Chinook.docx         # Full task sheet and SQL answers
├── sql/
│   └── chinook_template.sql       # Completed SQL analysis template
└── README.md                      # Project landing page
```

## Important limitations

The supplied `customer` table does not include age or gender, so demographic analysis is limited to geography and available customer attributes. NULL values in fields such as company, state, postal code, fax, composer, and track metadata should be handled contextually rather than automatically discarded. Churn and CLV thresholds are explicit analytical assumptions and should be recalibrated as newer transactions arrive.

## Author

**Rayan Dutt Sahu**  
*Aspiring Data Analyst · Bachelors in Computer Applications in Data Science*

[LinkedIn](https://linkedin.com/in/r-ds-05071216r/) · [GitHub](https://github.com/r-DS16)
