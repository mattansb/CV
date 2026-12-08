# Render CV and resume ---------------------------------

quarto::quarto_render("index.qmd")
quarto::quarto_render("resume.qmd")


# Print to PDF -----------------------------------

pagedown::chrome_print(
  input = "index.html",
  output = "pdfs/Mattan-Ben-Shachar_CV.pdf"
)

pagedown::chrome_print(
  input = "resume.html",
  output = "pdfs/Mattan-Ben-Shachar_resume.pdf"
)
