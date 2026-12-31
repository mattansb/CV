count_students <- readxl::read_xlsx("data/count_students.xlsx") |>
  tidyr::drop_na(מספר)

n_students <- count_students |>
  dplyr::summarise(
    n = sum(מספר),
    .by = תואר
  ) |>
  dplyr::pull(n, name = תואר)

n_courses <- dplyr::n_distinct(count_students$קורס)
dozen_courses <- floor(n_courses / 12)
dozen_courses_txt <- ifelse(
  dozen_courses == 1,
  "a",
  insight::format_number(dozen_courses)
)

years_teaching <- difftime(Sys.Date(), as.Date("2015-09-30")) /
  lubridate::dyears()
