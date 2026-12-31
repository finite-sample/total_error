source("R/exhibits.R")
bounds <- read.csv("data/results/browsing_bounds.csv")
metadata <- read.csv("data/results/browsing_metadata.csv")
covariate_example <- read.csv("data/results/browsing_covariate.csv")
cookie_example <- subset(covariate_example, outcome == "third_party_cookies")
stopifnot(nrow(cookie_example) == 1)
overlap <- read.csv("data/results/browsing_overlap.csv")
joint <- read.csv("data/results/browsing_joint.csv")
audit <- read.csv("data/results/audit_summary.csv")
rare <- read.csv("data/results/rare_errors.csv")
adult <- read.csv("data/results/adult_comparison.csv")
adult_domains <- read.csv(gzfile("data/adult_domains.csv.gz"))
adult_head <- read.csv("data/results/adult_head_sensitivity.csv")
regression <- read.csv("data/results/regression_inference_summary.csv")
dir.create("tabs", showWarnings = FALSE)
dir.create("figs", showWarnings = FALSE)
number <- function(x, digits = 0) formatC(x, format = "f", digits = digits, big.mark = ",")
focal <- subset(bounds, outcome == "fb_pixel" & scale == "shares" &
                  coefficient == "gender_Female" & error_fraction == 0.01)
small <- subset(audit, budget == 250 & head_fraction == 0 & method == "normal")
large <- subset(audit, budget == 2000 & head_fraction == 0.5 & method == "normal")
adult_focal <- subset(adult, reference == "bitdefender_porn")
stopifnot(nrow(adult_focal) == 1)
simulation_value <- function(role, structure, method, field) {
  keep <- regression$units == 800 & regression$role == role &
    regression$structure == structure & regression$method == method
  x <- regression[keep, ]
  stopifnot(nrow(x) == 1)
  x[[field]]
}
overlap_value <- function(coefficient, field) {
  x <- overlap[overlap$scale == "shares" &
                 overlap$coefficient == coefficient, ]
  stopifnot(nrow(x) == 1)
  x[[field]]
}
macros <- c(
  SimulationReplications = number(unique(regression$replications)),
  SimulationMaxMCSE = number(100 * max(regression$coverage_mcse), 1),
  SimulationAvailability = number(100 * min(regression$availability), 1),
  SimOutcomeDiffuseCoverage = number(100 * simulation_value(
    "Outcome", "Diffuse", "Item audit", "coverage"
  ), 1),
  SimCovariateDiffuseCoverage = number(100 * simulation_value(
    "Covariate", "Diffuse", "Item audit", "coverage"
  ), 1),
  SimBothDiffuseCoverage = number(100 * simulation_value(
    "Both", "Diffuse", "Item audit", "coverage"
  ), 1),
  SimCovariateDiffuseNaiveBias = number(simulation_value(
    "Covariate", "Diffuse", "Record HC", "bias"
  ), 3),
  SimCovariateDiffuseAuditBias = number(simulation_value(
    "Covariate", "Diffuse", "Item audit", "bias"
  ), 3),
  SimCovariateConcentratedSD = number(simulation_value(
    "Covariate", "Concentrated", "Item audit", "empirical_sd"
  ), 3),
  SimCovariateConcentratedSE = number(simulation_value(
    "Covariate", "Concentrated", "Item audit", "mean_se"
  ), 3),
  SimCovariateConcentratedCoverage = number(100 * simulation_value(
    "Covariate", "Concentrated", "Item audit", "coverage"
  ), 1),
  SimCovariateConcentratedOracleCoverage = number(100 * simulation_value(
    "Covariate", "Concentrated", "Oracle audit", "coverage"
  ), 1),
  SimFewBothCoverage = number(100 * simulation_value(
    "Both", "Few items", "Item audit", "coverage"
  ), 1),
  BenchmarkUsers = number(metadata$users), BenchmarkDomains = number(metadata$domains),
  BenchmarkRecords = number(metadata$records), BenchmarkVisits = number(metadata$visits),
  BenchmarkContrasts = number(metadata$coefficients * metadata$outcomes),
  LargestDomainUsers = number(metadata$largest_domain_users),
  LargestDomainVisitShare = number(100 * metadata$largest_domain_visit_share, 1),
  TopOnePercentDomainVisitShare = number(
    100 * metadata$top_one_percent_domain_visit_share, 1
  ),
  CompleteCovariateCoefficient = number(cookie_example$complete_label_coefficient, 3),
  ImposedCovariateCoefficient = number(cookie_example$imposed_prediction_coefficient, 3),
  MeanShareVarianceRatio = number(overlap_value("mean", "variance_ratio"), 1),
  FemaleShareVarianceRatio = number(overlap_value("gender_Female", "variance_ratio"), 2),
  BlackShareVarianceRatio = number(overlap_value("race_Black", "variance_ratio"), 2),
  MeanShareLargestItem = number(
    100 * overlap_value("mean", "largest_item_variance_share"), 1
  ),
  GroupErrorCorrelation = number(joint$prediction_error_correlation, 3),
  GroupDifferenceVarianceFraction = number(
    100 * joint$difference_variance_fraction, 2
  ),
  FocalTruth = number(100 * focal$target, 3),
  FocalRealizedError = number(100 * abs(focal$uniform_estimate - focal$target), 3),
  FocalLower = number(100 * focal$bound_lower, 2),
  FocalUpper = number(100 * focal$bound_upper, 2),
  FocalAdverseLower = number(100 * focal$adverse_lower, 2),
  FocalAdverseUpper = number(100 * focal$adverse_upper, 2),
  SmallAuditCoverage = number(100 * small$coverage, 1),
  SmallAuditCoverageLower = number(100 * small$coverage_lower, 1),
  SmallAuditCoverageUpper = number(100 * small$coverage_upper, 1),
  LargeAuditCoverage = number(100 * large$coverage, 1),
  LargeAuditWidth = number(100 * large$mean_width, 2),
  RareNormalCoverage = number(100 * rare$oracle_normal_coverage[rare$domains == 10000], 2),
  AdultDomains = number(nrow(adult_domains)),
  AdultVisits = number(sum(adult_domains$visits)),
  AdultFocalDomains = number(adult_focal$domains),
  AdultFocalCoverage = number(100 * adult_focal$visit_coverage, 1),
  AdultFocalAgreement = number(100 * adult_focal$domain_agreement, 1),
  AdultFocalProxyDomains = number(100 * adult_focal$proxy_domain_share, 2),
  AdultFocalReferenceDomains = number(100 * adult_focal$reference_domain_share, 2),
  AdultFocalProxy = number(100 * adult_focal$proxy_visit_share, 2),
  AdultFocalReference = number(100 * adult_focal$reference_visit_share, 2),
  AdultFocalDifference = number(-100 * adult_focal$observed_difference, 2),
  AdultFocalProxyOnly = number(adult_focal$proxy_only),
  AdultFocalReferenceOnly = number(adult_focal$reference_only),
  AdultFocalLargest = number(100 * adult_focal$largest_predicted_negative_visit_share, 1),
  AdultFocalLower = number(100 * adult_focal$bound_lower, 2),
  AdultFocalUpper = number(100 * adult_focal$bound_upper, 2)
)
writeLines(
  sprintf("\\newcommand{\\%s}{%s}", names(macros), macros),
  "tabs/research_results.tex"
)

fixed <- function(x, digits) sprintf("%.*f", digits, x)
percent <- function(x, digits = 1) fixed(100 * x, digits)
interval <- function(lower, upper) {
  sprintf("[%s, %s]", percent(lower, 2), percent(upper, 2))
}

simulation_table <- function(x, path) {
  x <- x[order(
    match(x$role, c("Outcome", "Covariate", "Both")),
    match(x$structure, c("Diffuse", "Concentrated", "Few items")),
    match(x$method, c("Record HC", "Item audit", "Oracle audit"))
  ), ]
  data.frame(
    Role = x$role,
    Loadings = x$structure,
    Method = x$method,
    Bias = fixed(ifelse(abs(x$bias) < 0.0005, 0, x$bias), 3),
    SD = fixed(x$empirical_sd, 3),
    `Mean SE` = fixed(x$mean_se, 3),
    `Cover (\\%)` = percent(x$coverage),
    check.names = FALSE
  ) |>
    write_table(path, align = "lllrrrr")
}
simulation_table(
  subset(regression, units == 800 & structure != "Few items" &
           method != "Oracle audit"), "tabs/regression_inference.tex"
)
simulation_table(
  subset(regression, units == 200 & method != "Oracle audit"),
  "tabs/regression_small_panel.tex"
)
simulation_table(
  subset(regression, units == 800 & method == "Oracle audit"),
  "tabs/regression_oracle.tex"
)

labels <- c(
  ddg_join_ads = "Advertising trackers", third_party_cookies = "Third-party cookies",
  canvas_fingerprinting = "Canvas fingerprinting", session_recording = "Session recording",
  key_logging = "Key logging", fb_pixel = "Facebook pixel", google_analytics = "Google Analytics"
)
subset(bounds, scale == "shares" & error_fraction == 0.01) |>
  dplyr::mutate(outcome = factor(outcome, names(labels), labels)) |>
  dplyr::summarize(
    `Sign identified` = sprintf("%d/%d", sum(sign_certified), dplyr::n()),
    `Median realized error (pp)` = percent(median(abs(uniform_estimate - target)), 2),
    `Median bound width (pp)` = percent(median(bound_upper - bound_lower)),
    .by = outcome
  ) |>
  dplyr::arrange(outcome) |>
  dplyr::rename(`Scanner outcome` = outcome) |>
  write_table("tabs/browsing_table.tex", align = "lrrr")

data.frame(
  Outcome = labels[covariate_example$outcome],
  `Recorded labels` = fixed(covariate_example$complete_label_coefficient, 3),
  `Imposed errors` = fixed(covariate_example$imposed_prediction_coefficient, 3),
  check.names = FALSE
) |>
  write_table("tabs/covariate_table.tex", align = "lrr")

data.frame(
  Reference = adult$label,
  Domains = number(adult$domains),
  `Visits (\\%)` = percent(adult$visit_coverage),
  `Agree (\\%)` = percent(adult$domain_agreement),
  `Domain + (\\%)` = paste(
    percent(adult$proxy_domain_share, 2), percent(adult$reference_domain_share, 2),
    sep = "/"
  ),
  `Visit + (\\%)` = paste(
    percent(adult$proxy_visit_share, 2), percent(adult$reference_visit_share, 2),
    sep = "/"
  ),
  `Count range (\\%)` = interval(adult$bound_lower, adult$bound_upper),
  check.names = FALSE
) |>
  write_table("tabs/adult_table.tex", align = "lrrrrrr")

data.frame(
  Provider = adult$label[match(adult_head$reference, adult$reference)],
  `Domains retained` = number(adult_head$domains_retained),
  `Visits retained (\\%)` = percent(adult_head$visit_share_retained),
  `Count range (\\%)` = interval(adult_head$bound_lower, adult_head$bound_upper),
  `Width (pp)` = percent(adult_head$bound_width, 2),
  check.names = FALSE
) |>
  write_table("tabs/adult_head_table.tex", align = "lrrrr")

method_names <- c(
  count = "Count projection", normal = "Direct normal",
  hoeffding = "Direct Hoeffding"
)
audit$design <- ifelse(audit$head_fraction == 0, "Random", "Half certainty")
displayed <- audit |>
  subset(
    head_fraction %in% c(0, 0.5) & budget %in% c(250, 1000, 2000) &
      method %in% names(method_names)
  ) |>
  dplyr::arrange(head_fraction, budget, match(method, names(method_names)))
stopifnot(
  nrow(displayed) == 18,
  !anyDuplicated(displayed[c("head_fraction", "budget", "method")])
)
data.frame(
  Design = displayed$design,
  Budget = number(displayed$budget),
  Interval = method_names[displayed$method],
  `Coverage (\\%)` = percent(displayed$coverage),
  `Width (pp; MCSE)` = sprintf(
    "%s (%s)", percent(displayed$mean_width), percent(displayed$width_mcse, 2)
  ),
  `Correct sign (\\%)` = percent(displayed$correct_sign),
  `Wrong sign (\\%)` = percent(displayed$wrong_sign),
  check.names = FALSE
) |>
  write_table("tabs/audit_table.tex", align = "lrlrrrr")

refinement <- read.csv("data/results/refinement_summary.csv")
data.frame(
  Strata = refinement$strata,
  `Exact-count width (pp)` = percent(refinement$known_width),
  `Audit width (pp; MCSE)` = sprintf(
    "%s (%s)", percent(refinement$mean_width), percent(refinement$width_mcse, 2)
  ),
  `Coverage (\\%)` = percent(refinement$coverage),
  check.names = FALSE
) |>
  write_table("tabs/refinement_table.tex", align = "rrrr")

# Common axes compare interval width and coverage across the six audit designs.
interval_names <- c(count = "Count", normal = "Normal", hoeffding = "Hoeffding")
panels <- c("Mean interval width (pp)", "Normal interval coverage (%)")
row_labels <- unique(paste(displayed$design, number(displayed$budget)))
points <- displayed |>
  dplyr::mutate(
    row = factor(paste(design, number(budget)), rev(row_labels)),
    interval = factor(interval_names[method], interval_names)
  )
widths <- dplyr::mutate(points, panel = panels[1], x = 100 * mean_width)
coverage <- points |>
  subset(method == "normal") |>
  dplyr::mutate(
    panel = panels[2],
    x = 100 * coverage,
    lower = 100 * coverage_lower,
    upper = 100 * coverage_upper
  )
audit_plot <- dplyr::bind_rows(widths, coverage) |>
  ggplot2::ggplot(ggplot2::aes(x, row, shape = interval)) +
  ggplot2::geom_vline(
    data = data.frame(panel = panels[2], nominal = 95),
    ggplot2::aes(xintercept = nominal),
    linetype = "dashed", color = "grey60", linewidth = 0.3
  ) +
  ggplot2::geom_linerange(
    ggplot2::aes(xmin = lower, xmax = upper),
    na.rm = TRUE, linewidth = 0.45
  ) +
  ggplot2::geom_point(size = 2) +
  ggplot2::scale_shape_manual(values = c(Count = 1, Normal = 16, Hoeffding = 2)) +
  ggplot2::facet_wrap(~panel, scales = "free_x") +
  ggplot2::labs(x = NULL, y = NULL, shape = "Interval") +
  theme_paper()
ggplot2::ggsave("figs/audit_comparison.pdf", audit_plot, width = 6.5, height = 3.8)

writeLines(
  trimws(capture.output(sessionInfo()), which = "right"),
  "docs/session_info.txt"
)
