# SQL Analysis: Marketing A/B Test

**Note:** everything here is descriptive. No p-values or confidence intervals are computed in SQL. Whether the differences are statistically real is tested in the next phase (z-test for two proportions).

- **Database:** PostgreSQL
- **Table:** cleaned dataset (`test_group`, `converted`, `total_ads`, `most_ads_day`, `most_ads_hour`)
- **Primary metric:** conversion rate = converted users / total users, per group
- **Control:** `psa` | **Treatment:** `ad`

---

## Summary of Key Findings

| # | Finding |
|---|---|
| 1 | The split is highly imbalanced: 96% ad (564,577 users) vs 4% psa (23,524 users). |
| 2 | The ad group converts at **2.555%** vs **1.785%** for psa. |
| 3 | Lift is **+0.769 percentage points** (absolute) and **+43.09%** (relative). |
| 4 | Both groups saw almost the same number of ads on average (24.82 vs 24.76), so exposure is balanced. |
| 5 | Conversion rises sharply with ads seen, from about 0.25% (1-5 ads) to about 17% (100+ ads). |
| 6 | The ad's advantage appears only at 21+ ads. At 1-20 ads, the two groups are essentially equal. |
| 7 | The ad beats psa on every day of the week. The gap is largest on Tuesday and smallest on Thursday. |
| 8 | The ad beats psa in every part of the day. Afternoon and evening have the highest ad conversion. |

---

## 1. Group Sizes and Split
**Insight:** The dataset has 588,101 users. The split is about 96/4, which matches the imbalance already noted in the project brief. This does not bias the estimate, but it widens uncertainty in the psa estimate. The formal SRM check is done in the validation step.

---

## 2. Converted vs Not Converted
**Insight:** Conversions are rare in both groups. The psa group has only 420 conversions, so its rate is estimated with less precision than the ad rate.

---

## 3. Conversion Rate by Group (Primary Metric)
**Insight:** The ad group converts at 2.555% and the psa group at 1.785%. The ad group is higher, but the test in the next phase will confirm whether this is beyond random noise.

---

## 4. Lift (Absolute and Relative)

**Question:** How much better does the ad convert than the psa?
**Insight:**
- **Absolute lift:** +0.769 percentage points (about 8 extra conversions per 1,000 users).
- **Relative lift:** +43.09%. The ad converts about 1.43 times as often as the psa.
- Always report both. The relative number sounds large, but the absolute gap is small because the base rate is low.

---

## 5. Ad Exposure by Group
**Insight:**
- Average and median exposure are nearly identical between groups, so a difference in conversion is not explained by one group simply seeing more ads.
- The distribution is right-skewed: the average (about 25) is roughly double the median (12-13), driven by a small number of heavy users.
- The maximum of 2,065 ads (ad group) is a clear outlier and is flagged for the outlier check. The psa maximum is 907. The larger ad maximum is expected given that group is about 24 times bigger.

---

## 6. Conversion Rate by Ad Exposure Bin

**Question:** How does conversion rate change with the number of ads seen, by group?
**Insight:**
- Conversion climbs steeply with exposure in **both** groups, including psa. Part of this is likely because users who are already interested see more ads and are more likely to buy.
- Because `total_ads` is measured after assignment, this pattern is **descriptive, not causal**. It should not be read as "showing more ads causes more conversions".

---

## 7. Ad vs PSA Lift Inside Each Exposure Bin
**Insight:**
- At low exposure (1-20 ads), the ad shows essentially no advantage (differences of -0.03 and -0.05 points, likely noise).
- The ad's advantage appears from 21 ads upward and is largest at 51-100 ads (+5.9 points) and 100+ ads (+5.3 points).
- This suggests the overall lift is driven mainly by heavily exposed users.
- Warning: the psa group is small in each bin (for example 22 conversions in the 1-5 bin), so these bin-level gaps are noisy. Treat as a pattern to investigate, not a proven effect.

---
## Time wise analysis- 
## 8. Conversion Rate by Day of Week
**Insight:** Conversion is highest early in the week (Monday and Tuesday) for the ad group and lower toward Thursday to Saturday. The ad group's rate is above the psa rate on every day.

---

## 9. Day With the Largest Ad Advantage
**Insight:**
- The ad's advantage is largest on **Tuesday (+1.60 points)** and smallest on **Thursday (+0.14 points)**.
- The ad leads on all seven days, which supports a consistent overall effect.
- Warning: each day's psa group has only about 2,900 to 3,900 users and 40 to 79 conversions, so the day ranking is noisy. The gaps between days may not be statistically meaningful, and testing seven days raises the multiple-comparisons issue. Treat day patterns as descriptive.

---

## 10. Conversion Rate by Hour (Sample)
**Insight:**
- Hourly results are unstable for the psa group. Several night hours have only 23-250 psa users and zero conversions, which produces a 0.000% rate that is a small-sample artifact, not a real zero.
- This is why hours are grouped into broader parts of the day in the next query.

---

## 11. Conversion by Part of Day
**Insight:**
- The ad beats psa in every part of the day.
- Ad conversion is highest in the **afternoon (2.77%)** and **evening (2.74%)** and lowest at night (1.35%). Most users are active in the afternoon and evening.
- The night lift looks largest (+1.21 points), but the night psa group has only 735 users and 1 conversion, so that figure is unreliable.

---

## Limitations of the SQL Findings
- **Descriptive only.** No significance testing yet. The next phase tests whether the overall lift is statistically real.
- **Small psa segments.** The psa group is about 4% of the data, so segment-level psa rates (by bin, day, hour) have wide uncertainty.
- **No revenue data.** Lift is measured in conversions, not money.