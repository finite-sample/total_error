# Bundled research data

## Browsing extract

The three bundled files are copies of `benchmarks/data/` in
[`finite-sample/fewlab`](https://github.com/finite-sample/fewlab). The visits come
from commit `e2c70745e0a472ef170736a5c45ddb8acb698678`, which counts each page once;
features come from `ddc4f84f49e4b65df0410772f7076728e63e994f`, which groups ages as of
2022; labels are unchanged since `e360f6542c0e97c6b8819da6c17d5e08c1543762`.
The author authorized redistribution
in this package on October 4, 2026; reproduction uses these bundled files and
does not require access to another repository.
`manifest.csv` records SHA-256 hashes and the source commit.
`Rscript scripts/verify_data.R` checks file integrity.
The source repository's license is retained in `SOURCE_LICENSE`.

The extract contains 1,132 pseudonymized users, 34,078 domains with recorded
Blacklight scanner results, and 103,853 user-domain records. Source provenance
is the June 2022 YouGov Pulse/RealityMine panel and associated Blacklight scans:
Harvard Dataverse DOI 10.7910/DVN/VIV4TS and DOI 10.7910/DVN/3N7TDZ. Consult the
upstream extract documentation for construction from those source releases.
This package starts from the pinned local extract; it does not claim to
reproduce its construction or its scanner measurements.

- `visits.csv.gz`: user, entity, visits, duration. A visit is one page. Analyses
  use visit counts.
- `features.csv.gz`: the upstream demographic design matrix. We retain its coding
  and finite evaluation frame; no population-representative or causal claim is made.
  Reference categories are Male, White, HS or Below, and under 25; all other
  displayed indicators are relative to these omitted categories. Age groups use the
  age reached in 2022, the year of observation: birth-year intervals (1929,1957],
  (1957,1972], (1972,1987], (1987,1997], and (1997,2003] are labeled 65+, 50–64,
  35–49, 25–34, and under 25.
- `labels.csv.gz`: seven recorded scanner measures. The analysis uses an indicator
  of a positive value for each measure. This dichotomizes `ddg_join_ads` and
  `third_party_cookies`; the other five columns are already binary.

Missing labels are not zero. Only domains with recorded labels belong to this
analysis, and shares are normalized over that frame. The checks require unique
user-domain records, positive finite visits, full join coverage, unique identifier
keys, finite complete features/labels, nonnegative labels, and a full-rank design.
Recorded scanner outcomes serve as reference labels, not error-free truth
about all forms of tracking. Predictions and their mistakes are deliberately
imposed by the experiment; no result estimates a real classifier's performance.
`data/results/browsing_covariate.csv` reports descriptive regressions of six
scanner visit shares on advertising-tracker visit share, comparing recorded
advertising-tracker labels with one imposed 1% error draw.

## Regression-inference simulation

`regression_inference_draws.csv` and `regression_inference_summary.csv` under
`data/results/` come from `scripts/regression_inference.R`. Six fixed panels
cross 200 or 800 records with diffuse 200-item loadings, concentrated 200-item
loadings, or 30-item loadings. Each panel has 1,000 repeated predictions and
independent probability audits, evaluated in three regression roles. Predictions
flip each item label independently with probability 0.15; item audit inclusion
is 0.70. The estimand is the coefficient computed from complete labels in that
fixed panel. The experiment does not resample a population of records.

The record-HC intervals come from the uncorrected proxy regression. Item-audit
intervals use corrected moments and the joint covariance estimator. The oracle
uses the true conditional moment covariance and the derivative at true moments.
Coverage counts an unavailable interval as a failure; availability is recorded
separately. Bias and empirical SD are computed among available fits. All fits
are available in the current simulation. The covariance and corrected moments
are tested by exact enumeration in `tests/test_regression_inference.R`.

## Observed adult-domain classifications

`adult_domains.csv.gz` is a derived extract of the public
[`soodoku/adult`](https://github.com/soodoku/adult) repository at commit
`fe4a79a5ed7cb85a7686a54062d647240009b0e2`. It has 64,074 domains and
4,398,822 page visits from the June 2022 YouGov browsing study. Each row contains a
SHA-256 domain identifier, its total visits, one Piedomains prediction, and up
to three recorded provider categories. It contains no user-level records or
domain names. Missing provider categories remain missing, not negative.
The domain-name join matches 64,064 of 64,074 Piedomains rows; the remaining
ten have no provider category.

The source files are `data/piedomains_classification.csv.gz` (SHA-256
`7495d2f8359ca4a7a4515a877ff67acfe8f8f507a16449588f88a382b115dcb5`)
and `data/vt_domain_categories.csv` (SHA-256
`0bde99f39e87a490b5b0d56fa28d51310b8bb3cc32e9a7dd897c549eef71ec75`).
The [builder](../scripts/build_adult_input.py) verifies these hashes, joins
`private_domain` to `domain`, and regenerates the bundled file with:

```sh
python3 scripts/build_adult_input.py /path/to/adult-checkout
```

The Piedomains indicator follows the adult repository's analysis rule:
`pred_label == "porn"` and `label_prob >= 0.033`. The three reference indicators
are exact category matches: Bitdefender `porn`, Forcepoint ThreatSeeker `sex`,
and alphaMountain AI `Pornography`. These are alternate classification systems,
not verified content labels. Their category definitions can differ. A recorded
category other than the named positive one is coded zero, including nonspecific
categories such as Bitdefender `misc` and alphaMountain `Unrated`; zero is not a
verified negative content label. Each comparison restricts to domains with a
recorded category from that provider and normalizes visit weights within that
frame. The table therefore measures
cross-system disagreement and the effect on visit-weighted shares, not either
classifier's accuracy against truth. The three rows have different domain and
visit coverage and should not be read as estimates on one common frame.
`data/results/adult_head_sensitivity.csv` records the bounds after retaining
both observed labels for the 0, 10, 50, 250, or 1,000 highest-visit domains in
each provider frame. This is an information-loss calculation using existing
classifications, not a verified-label audit.
