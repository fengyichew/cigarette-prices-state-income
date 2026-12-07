# Compile the report from the project root after running code/02_analysis.R.
# config/repository_url.txt is optional until the remote repository exists.
if (!file.exists("report/generated/numbers.tex")) {
  stop("First run Rscript code/02_analysis.R from the project root.")
}
url_file <- "config/repository_url.txt"
repository_url <- if (file.exists(url_file)) trimws(readLines(url_file, warn = FALSE)[1]) else ""
if (!is.na(repository_url) && nzchar(repository_url)) {
  if (!grepl("^https://github[.]com/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+/?$", repository_url)) {
    stop("config/repository_url.txt must contain a canonical GitHub repository URL.")
  }
  text <- paste0("Code, documentation, data provenance, and generated outputs: \\href{", repository_url, "}{individual project GitHub repository}.")
} else {
  text <- "The reproducible project is prepared locally. Its GitHub repository link must be added before submission."
}
writeLines(paste0("\\newcommand{\\RepositoryStatement}{", text, "}"),
           "report/generated/repository.tex")
compiler <- Sys.which("pdflatex")
if (!nzchar(compiler)) stop("Install a LaTeX distribution providing pdflatex.")
original_directory <- getwd()
setwd("report")
for (i in 1:3) {
  status <- system2(compiler, c("-interaction=nonstopmode", "-halt-on-error", "final_project.tex"),
                    stdout = "build_stdout.txt", stderr = "build_stderr.txt")
  if (status != 0) {
    setwd(original_directory)
    stop("LaTeX compilation failed; inspect report/build_stdout.txt and final_project.log.")
  }
}
setwd(original_directory)
cat("Built report/final_project.pdf\n")
