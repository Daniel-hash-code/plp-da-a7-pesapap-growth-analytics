# PesaPap Growth Analytics

## Overview
A reproducible analysis of synthetic PesaPap users, payments and an onboarding A/B experiment.

## Files
- `generate_data.py`: supplied seed-77 data generator, preserved unchanged.
- `pesapap_analysis.ipynb`: validation, SQLite database creation, SQL execution, KPI scorecard, RFM, cohorts and experiment analysis.
- `sql/queries.sql`: validation query and eight analyst-developed business questions.
- `reports/growth_memo.md`: one-page decision memo.
- `requirements.txt`: Python dependencies.

## Data model and keys
- `users`: `user_id` primary key.
- `transactions`: `txn_id` primary key; `user_id` foreign key to `users.user_id`.
- `experiment`: `user_id` primary key and foreign key to `users.user_id`.

The notebook creates local `pesapap.db` from the three generated CSV files using SQLite and pandas.

## Run
Python 3.10+ recommended.

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements.txt
python generate_data.py
jupyter notebook pesapap_analysis.ipynb
```
Restart the kernel and run all cells. Every SQL block in `sql/queries.sql` is run with `pandas.read_sql_query`.

## Data validation finding
The supplied generator creates **3,737 of 12,000 transactions (31.14%)** before the associated signup date, affecting **1,749 distinct users**. Signup dates parse correctly; this is a temporal inconsistency between signup and transaction dates, not malformed signup-date values.

Raw CSVs are preserved. Pre-signup transactions are excluded from post-signup behavioural analysis, RFM and cohort retention. Raw transaction totals are reported separately. Incomplete future cohort periods are flagged as incomplete rather than interpreted as zero.

## SQL question wording
The assignment copy available for this work did not include the original wording for questions a–h. Therefore, the eight SQL questions are clearly labelled **analyst-developed** and should not be described as verbatim assignment prompts. Queries g and h each use CTE, `CASE WHEN` and `LAG`.

## Headline recommendation
Use the observed experiment conversion difference, chi-square p-value and 95% confidence interval in the notebook and memo. Do not roll out group B based on a higher raw conversion rate alone; require evidence of a statistically and practically meaningful improvement, alongside product guardrails.

## Reproducibility
The generator is deterministic (seed 77). Run it to recreate CSVs. Generated CSVs and `pesapap.db` are excluded from Git; source code and analysis are retained.
