DOI_link <- function(doi, sci_hub = TRUE) {
  host <- if (sci_hub) "sci-hub.st" else "doi.org"

  glue::glue("[DOI:{doi}](https://{host}/{doi})")
}

floor_and_comma <- function(x, to = 1, ...) {
  scales::comma(floor(x / to) * to, ...)
}
