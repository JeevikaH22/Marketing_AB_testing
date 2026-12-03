# EDA Findings

## 1. Purpose

This document records what the exploratory data analysis found about the marketing A/B test dataset, which cleaning and preparation steps were needed, and what must be checked in the statistical testing and SQL stages. The EDA describes the data. 
*NOTE:* Hypothesis tests are done separately in the statistics notebook.

## 2. Dataset Overview

Each row is one user. The experiment compares users shown the real advertisement (`ad`, treatment) with users shown a public service announcement (`psa`, control).

| Column | Type | Description |
|---|---|---|
| user id | int | Unique user identifier |
| test group | text | `ad` (treatment) or `psa` (control) |
| converted | bool | Whether the user converted (outcome) |
| total ads | int | Total ads the user saw |
| most ads day | text | Weekday on which the user saw the most ads |
| most ads hour | int | Hour of day (0-23) with the most ads |

Size: 588,101 rows and 6 columns.

## 3. Data Quality Findings

| Check | Result | Action |
|---|---|---|
| Missing values | 0 (all cols) | None |
| Duplicate rows | 0 | None |
| Duplicate user ids | 0 | None, one row per user |
| Weekday labels | 7 clean values, no typos | None |
| Hour range | 0-23, valid | None |
| `converted` dtype | bool | Converted to int (0/1) |

**Conclusion:** the data is clean.

## 4. Key Findings-

### 4.1 Group sizes are heavily unbalanced

- `ad`: 564,577 users (about 96%)
- `psa`: 23,524 users (about 4%)

This split is by design in the source dataset, with the PSA group acting as a small control. It is not a data error, but the control group has lower statistical power. A proportion test copes with unequal sizes, and the confidence interval will be wider than with a 50/50 split.

### 4.2 Conversion is rare

- Converted: 14,843 users
- Not converted: 573,258 users
- Overall conversion rate: about 2.5%

The outcome is highly imbalanced. This is fine for a two-proportion test, but any later modelling should not be judged on accuracy.

### 4.3 `total ads` is heavily right-skewed

| Statistic | Value |
|---|---|
| Median | 13 |
| Mean | 24.8 |
| 90th percentile | 57 |
| 95th percentile | 88 |
| 99th percentile | 202 |
| Maximum | 2,065 |

Most users saw few ads, while a small number saw hundreds or thousands. The log-scale histogram confirms a long tail. These extreme values are real heavy users, not errors, so they should not be removed. For analysis, use a log transform (`np.log1p`) or a non-parametric test (Mann-Whitney U) instead of a t-test on raw values.

### 4.4 Ad exposure looks similar across groups

The log-scale boxplot of `total ads` by group shows nearly identical medians and quartiles. The `ad` group has more extreme outliers, which is expected because it is about 24 times larger. This is a good sign for randomization, but it must be confirmed with a test.

### 4.5 Timing patterns

- **Weekday:** fairly even. Friday is highest (92,608 users) and Tuesday lowest (77,479).
- **Hour:** peaks between 10:00 and 15:00 (up to about 47,700 users per hour) and is very sparse from 02:00 to 06:00 (722 users at 04:00).

The hourly pattern follows normal daily activity and shows no anomaly.

## 5. Preparation Steps Applied

1. Converted `converted` from bool to int (0/1).
2. Renamed columns (`user_id`,`test_group`,`total_ads`,`most_ads_day`,`most_ads_hour`) for SQL
3. Added `is_treatment` (1 = `ad`, 0 = `psa`).
4. Order weekdays Monday to Sunday as an ordered categorical, and add numeric `day_num` (1-7) for SQL sorting.
5. Save the result as `marketing_AB_clean.csv`.

## 6. Summary

The dataset is complete, has unique users and valid values, and is ready for testing after light preparation. The main points to carry forward are the unbalanced group sizes, the low overall conversion rate, and the heavy right skew in ad exposure.