needs_run <- TRUE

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

  # Data and setup ----------------------
  h_index <- function(citations) {
    citations <- na.omit(citations)
    citations <- sort(citations, decreasing = TRUE)
    sum(citations >= seq_along(citations))
  }

  dois <- readxl::read_excel("data/consultations_pubs.xlsx")

  dois_counts <- dois |>
    dplyr::mutate(
      rcrossref::cr_citation_count(doi),
      count = as.integer(count)
    )

  dois_counts_summ <- dois_counts |>
    # dplyr::filter_out(un) |>
    dplyr::summarise(
      n = dplyr::n(),
      total = sum(count, na.rm = TRUE),
      avg = total / n,
      i10 = sum(count >= 10, na.rm = TRUE),
      h = h_index(count),
      last_updated = Sys.Date()
    )

  jsonlite::write_json(dois_counts_summ, "data/consultations_pubs.json")
  needs_run <- FALSE
}
