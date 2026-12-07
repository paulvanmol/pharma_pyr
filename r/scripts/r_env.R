# r_env.R - project-specific, reproducible R environment with renv
# Pattern inspired by Notilyze "R in SAS Viya: PROC R, Standalone R and SWAT".
# renv itself is bootstrapped into a personal library in $HOME when missing.
# Usage at the start of EVERY PROC R block (also after PROC R RESTART):
#   source(symget("r_scripts")); load_env(symget("r_env_path"))
.ppm_repo <- function() Sys.getenv("R_PPM_URL", "https://packagemanager.posit.co/cran/latest")
.user_lib <- function() {
  v <- paste(R.version$major, sub("\\..*$", "", R.version$minor), sep = ".")
  file.path(Sys.getenv("HOME"), "R", "library", v)
}
.need_renv <- function() {
  ulib <- .user_lib()
  if (dir.exists(ulib) && !(ulib %in% .libPaths())) .libPaths(c(ulib, .libPaths()))
  if (requireNamespace("renv", quietly = TRUE)) return(invisible(TRUE))
  message("renv not found - installing it into personal library ", ulib)
  dir.create(ulib, recursive = TRUE, showWarnings = FALSE)
  .libPaths(c(ulib, .libPaths()))
  ok <- tryCatch({
    utils::install.packages("renv", lib = ulib, repos = c(CRAN = .ppm_repo()), quiet = TRUE)
    requireNamespace("renv", quietly = TRUE)
  }, error = function(e) { message("Install failed: ", conditionMessage(e)); FALSE })
  if (!ok) stop("Could not install 'renv' from ", .ppm_repo(),
                ". Check outbound access, set R_PPM_URL to an internal mirror, or ask the administrator.")
  invisible(TRUE)
}
create_r_env <- function(path) {
  .need_renv()
  dir.create(path, recursive = TRUE, showWarnings = FALSE)
  options(repos = c(CRAN = .ppm_repo()))
  if (file.exists(file.path(path, "renv.lock")) || dir.exists(file.path(path, "renv"))) {
    message("R environment already exists - left unchanged: ", path)
  } else {
    renv::init(project = path, bare = TRUE, restart = FALSE, load = FALSE)
  }
  invisible(path)
}
load_env <- function(path) {
  .need_renv()
  options(repos = c(CRAN = .ppm_repo()))
  renv::load(project = path, quiet = TRUE)
  if (file.exists(file.path(path, "renv.lock"))) renv::restore(project = path, prompt = FALSE)
  invisible(.libPaths())
}
install_and_lock <- function(path, packages) {
  load_env(path)
  missing <- setdiff(packages, rownames(installed.packages(lib.loc = .libPaths()[1])))
  if (length(missing)) renv::install(missing, project = path, prompt = FALSE)
  renv::snapshot(project = path, packages = unique(c(packages, "renv")), prompt = FALSE)
  invisible(missing)
}
remove_env <- function(path) { unlink(path, recursive = TRUE); message("Removed ", path) }
r_env_status <- function() {
  cat("R version   :", R.version.string, "\n")
  cat("Repository  :", getOption("repos")[["CRAN"]], "\n")
  cat("Library path:", paste(.libPaths(), collapse = "\n              "), "\n")
}
