# PesaPap Growth Memo

## Result
The synthetic dataset contains 3,000 users and 12,000 transactions. Group A conversion was **10.46%** and group B conversion was **13.81%**. The absolute difference (B−A) was **3.34%**, with relative lift of **31.96%**. The two-sided chi-square test returned **p = 0.0052**. The Newcombe 95% confidence interval for B−A was **[1.00%, 5.67%]**.

## Impact
The difference is statistically significant at the 5% level, although commercial value and operational risk still matter. Data validation also identified 3,737 pre-signup transactions (31.14%), affecting 1,749 users. They were excluded from post-signup behavioural, RFM and cohort analyses.

## Recommendation
Consider a controlled, monitored rollout of B, subject to business guardrails. Avoid stopping early solely because an interim p-value appears favourable.

## Caveats
The data are synthetic and do not establish production performance. The generator's temporal inconsistency is material; source files remain unchanged and derived analyses filter pre-signup activity. Cohort periods beyond the observed transaction horizon are right-censored and shown as incomplete, not zero. RFM labels are custom descriptive segments. Statistical significance alone does not establish commercial value.
