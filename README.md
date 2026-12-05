# Marketing A/B Test Analysis: Does the Ad Increase Conversions?

An end-to-end analysis of a marketing experiment comparing users who saw a real advertisement (**ad**= treatment) with users who saw a public service announcement (**PSA**= control). The project covers EDA, SQL analysis, and statistical hypothesis testing, and ends with a business recommendation.

---

## 

| | Ad (treatment) | PSA (control) |
|---|---|---|
| Users | 564,577 | 23,524 |
| Conversions | 14,423 | 420 |
| **Conversion rate** | **2.555%** | **1.785%** |

- **Absolute lift:** +0.77 percentage points (95% CI: 0.60 to 0.94)
- **Relative lift:** +43.09% (the ad converts about 1.43x as often as the PSA)
- **Significance:** two-proportion z-test, z = 7.37, p < 0.001. The null hypothesis is rejected.
- **Practical meaning:** about 8 extra conversions per 1,000 users reached.
- **Where the lift comes from:** almost entirely users who saw **21+ ads**. At 1 to 20 ads there is no detectable difference.
- **Recommendation:** the ad **statistically improves conversion**. Whether to roll it out depends on ad cost versus the value of a conversion, which is not in the data (see [Recommendation](#recommendation)).

---

## 1. Business Problem

Does showing the ad actually increase purchases, and is the improvement large enough to justify the ad spend?

**Objective:** measure whether the ad improves conversion rate versus the PSA, and recommend whether to roll it out.

## 2. Experiment Design

| Item | Detail |
|---|---|
| Unit of analysis | User (one row per user) |
| Control | `psa` group |
| Treatment | `ad` group |
| Data size | 588,101 users, 6 columns |
| Allocation | About 96% ad / 4% PSA (by design in the source data) |

### Hypotheses

- **H0:** conversion rate (ad) = conversion rate (psa)
- **H1:** conversion rates differ (two-sided; the ad could help or hurt, so both directions matter)
- **Significance level:** α = 0.05

Hypotheses, α and test direction were fixed before looking at results.

### Metrics

| Type | Metric |
|---|---|
| Primary | Conversion rate (converted users / total users per group) |
| Secondary | Average ads seen per group |
| Secondary | Conversion by day of week and hour (`most_ads_day`, `most_ads_hour`) |
| Diagnostic | Group allocation and sample ratio check |
| Guardrail | None available (no revenue, cost, retention or complaint data) |

### Success criteria

The campaign counts as a statistically supported improvement if the observed lift is positive, the two-sided test is significant at α = 0.05, and the confidence interval supports an improvement that is meaningful for the business.

## 3. Dataset

| Column | Type | Description |
|---|---|---|
| `user_id` | int | Unique user identifier |
| `test_group` | text | `ad` (treatment) or `psa` (control) |
| `converted` | bool → int | Whether the user converted (outcome) |
| `total_ads` | int | Total ads the user saw |
| `most_ads_day` | text | Weekday on which the user saw the most ads |
| `most_ads_hour` | int | Hour (0 to 23) with the most ads |

**Derived columns:** `is_treatment` (1 = ad, 0 = psa) and `day_num` (1 to 7, Monday to Sunday) for sorting in SQL.

## 4. Workflow and Key Findings

### 4.1 EDA

- **Data is clean:** no missing values, no duplicate rows, no duplicate user ids, valid weekday labels and hour range.
- **Groups are unbalanced** (96/4). This does not bias the estimate but widens uncertainty in the PSA rate.
- **Conversion is rare:** 14,843 converters out of 588,101 users (about 2.5%).
- **`total_ads` is heavily right-skewed:** median 13, mean 24.8, 99th percentile 202, maximum 2,065. Extreme values are real heavy users and were kept.
- **Exposure looks similar across groups** (mean 24.82 vs 24.76), a good sign for randomisation.
- **Timing follows normal activity:** activity peaks between 10:00 and 15:00 and is very sparse from 02:00 to 06:00.

**Preparation steps:** converted `converted` to 0/1, renamed columns for SQL, added `is_treatment` and `day_num`, ordered weekdays Monday to Sunday, and saved `marketing_AB_clean.csv`.

### 4.2 SQL Analysis (PostgreSQL, descriptive only)

| # | Finding |
|---|---|
| 1 | Ad converts at 2.555% vs 1.785% for PSA (+0.769 points, +43.09% relative). |
| 2 | Average exposure is nearly identical across groups, so the gap is not explained by one group seeing more ads. |
| 3 | Conversion rises sharply with ads seen, from about 0.25% (1 to 5 ads) to about 17% (100+ ads), in both groups. |
| 4 | The ad's advantage appears only at 21+ ads. At 1 to 20 ads the groups are essentially equal. |
| 5 | The ad beats PSA on every day of the week (largest on Tuesday, smallest on Thursday). |
| 6 | The ad beats PSA in every part of the day. Afternoon and evening have the highest ad conversion. |

Segment-level PSA groups are small (for example 1 conversion in the night segment), so these patterns are noisy and treated as descriptive.

### 4.3 Statistical Analysis

**Test choice:** two-proportion z-test (binary outcome, two independent groups), cross-checked with a chi-square test of independence.

**Assumption checks**

| Assumption | Status |
|---|---|
| Binary outcome | Passed |
| Large enough counts (smallest cell is 420 conversions) | Passed |
| Group split matches the 96/4 design (SRM): χ² = 0.0000, p = 0.9998 | Passed |
| One row per user, no user in both groups | Confirmed by the duplicate checks in EDA |

The SRM check shows the group sizes match the intended allocation. It does **not** prove random assignment.

**Primary result**

| Statistic | Value |
|---|---|
| Absolute lift | +0.7692 percentage points |
| Relative lift | +43.09% |
| z-statistic | 7.37 |
| p-value (z-test) | 1.7 × 10⁻¹³ |
| 95% CI, Wald | 0.595 to 0.943 points |
| 95% CI, bootstrap (10,000 resamples) | 0.596 to 0.939 points |
| Chi-square statistic / p-value | 54.32 / 1.7 × 10⁻¹³ |

The chi-square statistic equals z², the bootstrap interval matches the Wald interval, and the numbers match the SQL results.

**Power:** with the actual group sizes, α = 0.05 (two-sided) and 80% power, the minimum detectable effect is about **0.255 points** (a 14.3% relative lift). The observed lift is roughly three times larger, so the test was well powered.

**Segment analysis (exploratory, Holm-corrected across 16 tests)**

| Segment | Result |
|---|---|
| 1 to 5 ads | No lift (−0.03 pts, not significant) |
| 6 to 20 ads | No lift (−0.05 pts, not significant) |
| 21 to 50 ads | +0.74 pts, significant |
| 51 to 100 ads | +5.86 pts, significant |
| 101+ ads | +5.25 pts, significant |
| Days of week | Significant on Mon, Tue, Wed, Sat. Not significant on Thu and Sun. Friday borderline (Holm p = 0.058). |
| Parts of day | Significant in all four (night, morning, afternoon, evening) |

11 of 16 segment tests remain significant after Holm correction. The night segment shows a large relative lift only because the PSA baseline there is very low (0.136%).

## 5. Interpretation

- **Statistical:** the p-value is far below 0.05 and the confidence interval excludes 0, so the ad's higher conversion rate is unlikely to be due to chance.
- **Effect size:** the true lift is plausibly between 0.6 and 0.9 points, roughly a 33% to 53% relative improvement over the PSA rate.
- **Business:** per 100,000 users reached, the ad produces roughly 770 extra conversions. The relative lift sounds large, but the absolute gap is small because the base rate is under 3%.
- **Segments:** the lift is concentrated among heavily exposed users. Because `total_ads` is measured after assignment, this is descriptive and not a causal claim that "more ads cause more conversions".

## Recommendation

- The ad significantly increases conversion over the PSA (+0.77 points, 95% CI 0.60 to 0.94, p < 0.001), so it is worth keeping in play.
- The gain is small in absolute terms, about 8 extra conversions per 1,000 users, so use it only if the cost per extra conversion is below the value of one conversion.
- Get ad cost and revenue per conversion before a full rollout, because the data has no profit information.
- The lift comes almost entirely from users who see 21+ ads, with no detectable effect at 1 to 20 ads, so prioritise or pilot rollout among high-exposure users.
- Include a guardrail metric (such as revenue or retention) in that test, since none was available here.

## 6. Limitations

- Random assignment is assumed and cannot be verified from the data. The SRM check is only a partial sanity check.
- Groups are imbalanced (96% vs 4%), so the PSA estimate is less precise.
- `total_ads`, `most_ads_day` and `most_ads_hour` are observed after assignment, so segment analyses are descriptive, not causal.
- No revenue, cost or profit data, so practical value cannot be put in money terms.
- Test duration, dates and the assignment mechanism are unknown.

## 7. Tools

- **Python** (pandas, NumPy, SciPy/statsmodels, Matplotlib/Seaborn) for EDA and statistical testing
- **PostgreSQL** for descriptive analysis
- **Methods:** two-proportion z-test, chi-square test, bootstrap confidence intervals, sample ratio mismatch check, power / MDE calculation, Holm multiple-comparison correction

## 8. Author's Note-
- This project is used to demonstrate skills like business decisions, AB testing, statistics, problem solving, SQL and data understanding and processing.
- Use of AI is done in this project for efficient querying, systematic documentation and statistical problems. The generated output is cross verified by the author. 
- AI is just used for showing skills in AI , efficiency, automation and saving time. Not for completion of whole project.