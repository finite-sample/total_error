# Write a data frame as a complete booktabs tabular. Column names may contain
# LaTeX, so cells and headers are passed through unescaped.
write_table <- function(table, path, align) {
  table |>
    kableExtra::kbl(
      format = "latex",
      booktabs = TRUE,
      escape = FALSE,
      linesep = "",
      row.names = FALSE,
      align = align
    ) |>
    writeLines(path)
}

theme_paper <- function() {
  ggplot2::theme_minimal(base_size = 11, base_family = "sans") +
    ggplot2::theme(
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major.y = ggplot2::element_blank(),
      strip.text = ggplot2::element_text(face = "bold"),
      legend.position = "bottom"
    )
}
