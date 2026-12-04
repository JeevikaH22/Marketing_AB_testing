# Statistical Analysis

## 1. Test Setup
- **H0:** conversion rate (ad) = conversion rate (psa)
- **H1:** conversion rates differ (two-sided, decided in the project brief)
- **Significance level (α):** 0.05
- **Primary metric:** conversion rate (converted users / total users per group)
- **Control:** psa | **Treatment:** ad

Hypotheses, α and the test direction were fixed before looking at results.

## 2. Test Choice and Assumptions
The metric is a proportion with two independent groups, so a **two-proportion z-test** is used. A chi-square test of independence is run as a cross-check.

| Assumption | Check | Status |
|---|---|---|
| Independent observations | One row per user, no user in both groups | Confirm in validation step |
| Large enough counts | Smallest cell is 420 conversions (psa), well above the minimum of 10 | Passed |
| Binary outcome | `converted` is 0/1 | Passed |
| Group split matches the design (SRM) | Chi-square goodness-of-fit against the intended 96% / 4% split: χ² = 0.0000, p = 0.9998 | Passed |

The SRM (sample ratio mismatch) check confirms that the observed group sizes match the intended 96/4 allocation. It does not prove that users were randomly assigned.

## 3. Results

### Primary test

| Metric | Ad | PSA |
|---|---|---|
| Users | 564,577 | 23,524 |
| Converted | 14,423 | 420 |
| Conversion rate | 2.5547% | 1.7854% |

| Statistic | Value |
|---|---|
| Absolute lift | +0.7692 percentage points |
| Relative lift | +43.09% |
| z-statistic | 7.37 |
| p-value (z-test) | 1.7 × 10⁻¹³ (p < 0.001) |
| 95% CI for the difference (ad − psa), Wald | 0.595 to 0.943 percentage points |
| 95% CI for the difference, bootstrap (10,000 resamples) | 0.596 to 0.939 percentage points |
| Chi-square statistic | 54.32 |
| p-value (chi-square) | 1.7 × 10⁻¹³ |

**Cross-check:** the chi-square statistic equals z² (7.37² ≈ 54.32) and both p-values match. The bootstrap interval agrees closely with the Wald interval. The conversion rates and lift also match the SQL results (2.555%, 1.785%, +0.769 points, 43.09%).

### Power and minimum detectable effect
With the actual group sizes (564,577 vs 23,524), α = 0.05 (two-sided) and 80% power, the test could detect a difference of about **0.255 percentage points** (Cohen's h = 0.0186). That corresponds to an ad rate of about 2.04% against the PSA baseline of 1.785%, or a **14.3% relative lift**. The observed lift (+0.77 points, 43%) is about three times the MDE, so the test was well powered for an effect of this size.

### Segment analysis (exploratory)
The ad-vs-PSA difference was tested within 16 segments: exposure level (`total_ads`), day with most ads, and part of day. p-values were adjusted with the **Holm correction** across all 16 tests.

**By number of ads seen**

| Segment | Ad rate | PSA rate | Lift (pts) | 95% CI (pts) | p (Holm) | Significant |
|---|---|---|---|---|---|---|
| 1–5 | 0.251% | 0.280% | −0.029 | −0.148 to 0.091 | 1.000 | No |
| 6–20 | 0.701% | 0.753% | −0.053 | −0.251 to 0.146 | 1.000 | No |
| 21–50 | 2.915% | 2.178% | +0.738 | 0.332 to 1.144 | 0.014 | Yes |
| 51–100 | 11.631% | 5.774% | +5.857 | 4.753 to 6.960 | < 0.001 | Yes |
| 101+ | 17.135% | 11.881% | +5.254 | 3.197 to 7.311 | < 0.001 | Yes |

**By day with most ads**

| Segment | Ad rate | PSA rate | Lift (pts) | 95% CI (pts) | p (Holm) | Significant |
|---|---|---|---|---|---|---|
| Monday | 3.324% | 2.256% | +1.068 | 0.562 to 1.575 | 0.005 | Yes |
| Tuesday | 3.044% | 1.445% | +1.599 | 1.148 to 2.050 | < 0.001 | Yes |
| Wednesday | 2.536% | 1.576% | +0.960 | 0.532 to 1.387 | 0.004 | Yes |
| Thursday | 2.164% | 2.023% | +0.141 | −0.312 to 0.594 | 1.000 | No |
| Friday | 2.246% | 1.630% | +0.616 | 0.202 to 1.030 | 0.058 | No (borderline) |
| Saturday | 2.131% | 1.400% | +0.731 | 0.289 to 1.173 | 0.045 | Yes |
| Sunday | 2.462% | 2.059% | +0.402 | −0.112 to 0.917 | 0.629 | No |

**By part of day**

| Segment | Ad rate | PSA rate | Lift (pts) | 95% CI (pts) | p (Holm) | Significant |
|---|---|---|---|---|---|---|
| Night (0–5h) | 1.345% | 0.136% | +1.209 | 0.897 to 1.522 | 0.032 | Yes |
| Morning (6–11h) | 2.116% | 1.257% | +0.859 | 0.560 to 1.157 | < 0.001 | Yes |
| Afternoon (12–17h) | 2.767% | 2.016% | +0.751 | 0.480 to 1.023 | < 0.001 | Yes |
| Evening (18–23h) | 2.743% | 2.066% | +0.678 | 0.313 to 1.042 | 0.012 | Yes |

11 of the 16 segment tests remain significant after Holm correction.

## 4. Interpretation

### Statistical Significance
- The p-value is far below α = 0.05, so we **reject the null hypothesis**.
- The 95% confidence interval for the difference excludes 0, which agrees with the test. The bootstrap interval gives the same picture.
- The ad group converts at a higher rate than the PSA group, and the difference is unlikely to be due to chance.
- The confidence interval is the more useful result: the true lift is plausibly between **0.6 and 0.9 percentage points**, which is roughly a 33% to 53% relative improvement over the PSA rate.
- The test is well powered. The MDE is 0.255 points, well below the observed effect, so the result is not a fluke of a small sample.

### Business Interpretation
- The ad converts about **1.43 times** as often as the PSA.
- In absolute terms, the ad produces about **8 extra conversions per 1,000 users** (about 6 to 9 across the confidence interval). Per 100,000 users reached, that is roughly 770 extra conversions.
- The relative lift sounds large, but the absolute gap is small because the base conversion rate is low (under 3%).
- Whether this is commercially meaningful depends on ad cost and revenue per conversion, which are **not available** in this dataset. The break-even point is the cost per extra conversion compared with the value of one conversion.

### Segment Findings
-Users who saw 1–20 ads show no detectable lift (point estimates are slightly negative, intervals include 0). 
Lift is significant from 21 ads upward and is largest at 51+ ads (about +5 to +6 points).
- **The lift is positive in every part of the day** and in most weekday segments. Thursday and Sunday are not significant, and Friday is borderline (Holm p = 0.058). 
- The Night segment has a large relative lift only because the PSA baseline there is very low (0.136%). The absolute lift is similar to other day parts.
- These segment results are **exploratory**. They describe where the lift appears, not where to target, and they should be confirmed in a follow-up test before being acted on.

### Conclusion
The ad group shows a statistically significant and positive difference in conversion rate compared with the PSA group (+0.77 points, 95% CI 0.60 to 0.94, p < 0.001). The evidence supports the ad increasing conversions in this experiment, and the lift is driven mainly by users with higher ad exposure. A rollout decision also needs cost and revenue data.

## 5. Limitations
- Random assignment is assumed and can't be verified. The SRM check only shows that group sizes match the intended 96/4 split.
- The groups are imbalanced (96% vs 4%), so the PSA estimate is less precise.
- `total_ads` is measured after assignment, so it may itself be affected by the treatment. Exposure-level segments should be read as descriptive, not causal.
- No revenue, cost or profit data, so practical value cannot be put in money terms.
- Test duration and dates are unknown.