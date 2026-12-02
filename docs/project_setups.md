# Project Brief: Marketing A/B Test Analysis

## 1. Business Context
A company ran an experiment comparing users who saw a real advertisement against users who saw a public service announcement (PSA).

## 2. Business Problem
Does showing the ad actually increase purchases? Is it significant enough to justify the ad spend?

## 3. Objective
Measure whether the ad improves conversion rate versus the PSA, and recommend whether to roll out the ad.

## 4. Experiment Design
- Unit of analysis: user (user id)
- Control: psa group
- Treatment: ad group
- Data: ~588k users, one row per user

## 5. Hypotheses
- H0: Conversion rate (ad) = Conversion rate (psa)
- H1: Conversion rate (ad) > Conversion rate (psa)
- Significance level: α = 0.05, two-sided (because the conversion can be good or bad. need to identify/analyze in both case)

## 6. Metrics
| Type | Metric | Definition |
|---|---|---|
| Primary | Conversion rate | Converted users / total users per group |
| Secondary | Avg ads seen | Mean of `total_ads` per group |
| Secondary | Conversion by day / hour | Conversion rate segmented by `most_ads_day` / `most_ads_hour` |
| Experiment diagnostic | Group allocation | Number and proportion of users in each group |
| Guardrail | None available | No revenue, cost, retention, or complaint data in dataset |

## 7. Success Criteria
The advertising campaign will be considered a statistically supported improvement if the observed conversion lift is positive, the two-sided hypothesis test is statistically significant at α = 0.05, and the confidence interval for the conversion lift supports an improvement that is meaningful for the business

## 8. Assumptions and Known Issues
- **Randomisation:** Users are assumed to be randomly assigned to groups, but this cannot be verified from the available data. A Sample Ratio Mismatch check will be run as a partial sanity check.
- **Group imbalance:** Treatment and control are highly imbalanced (~96% vs ~4%). This does not bias the estimate but reduces statistical efficiency and widens uncertainty, mainly in the control estimate.
- **Exposure and timing variables:** `total ads`, `most ads day` and `most ads hour` are observed after assignment, not randomly assigned. Segment analyses using them are descriptive and should not be read as causal effects.
- **Missing business outcomes:** Revenue, costs, profit and other guardrail metrics are unavailable, so the practical value of any lift cannot be assessed in monetary terms.
- **Missing experiment metadata:** Test duration, dates and the assignment mechanism are not provided.