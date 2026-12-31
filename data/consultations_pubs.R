needs_run <- TRUE

h_index <- function(citations) {
  citations <- na.omit(citations)
  citations <- sort(citations, decreasing = TRUE)
  sum(citations >= seq_along(citations))
}

while (needs_run) {
  if (file.exists("data/consultations_pubs.json")) {
    dois_counts_summ <- jsonlite::read_json(
      "data/consultations_pubs.json",
      simplifyVector = TRUE
    )

    if ((as.Date(dois_counts_summ$last_updated) - Sys.Date()) < 30) {
      needs_run <- FALSE
      next
    }
  }

  # Data ----------------------
  dois <- readxl::read_excel("data/consultations_pubs.xlsx", sheet = 1) |>
    dplyr::filter(Reviewed %in% c("Consulted on", "Maybe consulted on")) |>
    dplyr::distinct(DOI, .keep_all = TRUE)

  dois_counts <- dois |>
    dplyr::mutate(
      rcrossref::cr_citation_count(DOI),
      count = as.integer(count)
    )

  dois_counts_summ <- dois_counts |>
    tidyr::drop_na(count) |>
    dplyr::mutate(
      w = ifelse(Reviewed == "Maybe consulted on", 0.5, 1)
    ) |>
    dplyr::summarise(
      n = sum(w, na.rm = TRUE),
      total = sum(count * w, na.rm = TRUE),
      i10 = sum((count * w) >= 10, na.rm = TRUE),
      h = h_index(count * w),
      last_updated = Sys.Date()
    )

  jsonlite::write_json(
    dois_counts_summ,
    "data/consultations_pubs.json",
    pretty = TRUE
  )
  needs_run <- FALSE
}
