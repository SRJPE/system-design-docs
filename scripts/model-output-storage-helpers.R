# Functions to support push and pull of model output files to Google Drive
#
# Layout and naming follow model_output_storage_wy2027.md:
#   jpe-model-output-storage/<version>/<folder>/<file>
#   <date>-<model>-<component>[-<runyear>][-<stream>-<site>][-<scenario>]-v<version>.rds
# gd_path() and gd_file_name() build these, so every script names files the
# same way.

library(googledrive)

# ---- Sign in -----------------------------------------------------------------

# Sign in to Google Drive. Set GDRIVE_EMAIL in ~/.Renviron to pick the account
# without a prompt (needed when a script runs with Rscript). The token is
# cached after the first sign-in.
gd_auth <- function() {
  email <- Sys.getenv("GDRIVE_EMAIL")
  if (nzchar(email)) drive_auth(email = email) else drive_auth()
}

# ---- Paths and file names ----------------------------------------------------

# A path under the version's root folder, e.g.
#   gd_path("survivaltt", name, version = "0.0.0")
#   -> "jpe-model-output-storage/0.0.0/survivaltt/<name>"
gd_path <- function(..., version) {
  file.path("jpe-model-output-storage", version, ...)
}

# The month folder of a forecast date: jan, feb, mar, apr or may
gd_month_folder <- function(forecast_date) {
  month <- tolower(format(as.Date(forecast_date), "%b"))
  if (!month %in% c("jan", "feb", "mar", "apr", "may")) {
    stop("no month folder for forecast date ", forecast_date, " (jan-may only)")
  }
  month
}

# A file name under the naming convention. Fields are separated by "-";
# spaces within a field become "_", and everything is lower case.
#   date       the forecast date for in-season output (<month>/btspasx, jpe);
#              the fit date for preseason models (preseason-btspasx, inseason,
#              survivaltt, stockrecruit, plad)
#   run_year   btspasx abundance, plad, inseason, jpe
#   stream, site   btspasx abundance, plad, inseason, stockrecruit (both or neither)
#   scenario   jpe only: the capture probability scenario, plus the discharge
#              scenario for delta files, e.g. c("btspasx", "dry")
# e.g. gd_file_name("2027-01-15", "btspasx", "abundance", run_year = 2027,
#                   stream = "deer creek", site = "deer creek", version = "0.0.0")
#   -> "01152027-btspasx-abundance-2027-deer_creek-deer_creek-v0.0.0.rds"
gd_file_name <- function(date, model, component, run_year = NULL, stream = NULL, site = NULL,
                         scenario = NULL, version, ext = ".rds") {
  if (xor(is.null(stream), is.null(site))) stop("gd_file_name(): give both stream and site, or neither")
  field <- function(x) gsub(" ", "_", tolower(trimws(x)))
  parts <- c(format(as.Date(date), "%m%d%Y"), model, component, run_year, stream, site, scenario,
             paste0("v", version))
  paste0(paste(vapply(parts, field, ""), collapse = "-"), ext)
}

# ---- Internal helpers --------------------------------------------------------

is_root <- function(folder) folder %in% c("", ".", "~", "~/", "/")

# Resolve a folder path to exactly one Drive folder
gd_folder <- function(folder) {
  if (is_root(folder)) {
    return(drive_get("~/"))
  }
  d <- drive_get(sub("/?$", "/", folder)) # trailing "/" = must be a folder
  if (nrow(d) != 1) {
    stop(sprintf("Expected 1 folder at '%s', found %d", folder, nrow(d)))
  }
  d
}

# Get a folder, creating it if it doesn't exist (parent must already exist)
gd_ensure_folder <- function(folder) {
  if (is_root(folder)) {
    return(drive_get("~/"))
  }
  d <- drive_get(sub("/?$", "/", folder))
  if (nrow(d) == 0) {
    d <- drive_mkdir(basename(folder), path = gd_folder(dirname(folder)))
  }
  if (nrow(d) != 1) {
    stop(sprintf("Expected 1 folder at '%s', found %d", folder, nrow(d)))
  }
  d
}

# ---- Helpers -----------------------------------------------------------------

# List contents of a Drive folder ("" = My Drive root)
gd_list <- function(folder = "") {
  drive_ls(gd_folder(folder))
}

# Pull one file from Drive to a local path
gd_pull <- function(
  remote_path,
  local_path = basename(remote_path),
  overwrite = TRUE
) {
  f <- drive_get(remote_path)
  if (nrow(f) != 1) {
    stop(sprintf("Expected 1 file at '%s', found %d", remote_path, nrow(f)))
  }
  dir.create(dirname(local_path), recursive = TRUE, showWarnings = FALSE)
  drive_download(f, path = local_path, overwrite = overwrite)
  invisible(local_path)
}

# Push one local file to Drive. drive_put() updates the file if it already
# exists at that path, so this won't create duplicates.
gd_push <- function(local_path, remote_path = basename(local_path)) {
  drive_put(
    media = local_path,
    path = gd_folder(dirname(remote_path)),
    name = basename(remote_path)
  )
  invisible(remote_path)
}

# Pull every file in a Drive folder (non-recursive) to a local folder
gd_pull_folder <- function(
  remote_folder,
  local_folder = basename(remote_folder)
) {
  files <- drive_ls(gd_folder(remote_folder))
  files <- files[!is_folder(files), ]
  dir.create(local_folder, recursive = TRUE, showWarnings = FALSE)
  for (i in seq_len(nrow(files))) {
    drive_download(
      files[i, ],
      path = file.path(local_folder, files$name[i]),
      overwrite = TRUE
    )
  }
  invisible(file.path(local_folder, files$name))
}

# Push every file in a local folder to a Drive folder (creates it if needed)
gd_push_folder <- function(
  local_folder,
  remote_folder = basename(local_folder)
) {
  target <- gd_ensure_folder(remote_folder)
  for (f in list.files(local_folder, full.names = TRUE)) {
    if (!dir.exists(f)) drive_put(media = f, path = target, name = basename(f))
  }
}

# ---- Read/write straight into R (no manual temp files) -----------------------
gd_read_csv <- function(remote_path, ...) {
  tmp <- tempfile(fileext = ".csv")
  on.exit(unlink(tmp))
  gd_pull(remote_path, tmp)
  read.csv(tmp, ...)
}

gd_write_csv <- function(df, remote_path, ...) {
  tmp <- tempfile(fileext = ".csv")
  on.exit(unlink(tmp))
  write.csv(df, tmp, row.names = FALSE, ...)
  gd_push(tmp, remote_path)
}

gd_read_rds <- function(remote_path) {
  tmp <- tempfile(fileext = ".rds")
  on.exit(unlink(tmp))
  gd_pull(remote_path, tmp)
  readRDS(tmp)
}

gd_write_rds <- function(obj, remote_path) {
  tmp <- tempfile(fileext = ".rds")
  on.exit(unlink(tmp))
  saveRDS(obj, tmp)
  gd_push(tmp, remote_path)
}

# Download all .rds files in a Drive folder to a local folder
gd_pull_rds_folder <- function(
  remote_folder,
  local_folder = basename(remote_folder)
) {
  files <- drive_ls(gd_folder(remote_folder), pattern = "\\.rds$")
  dir.create(local_folder, recursive = TRUE, showWarnings = FALSE)
  for (i in seq_len(nrow(files))) {
    drive_download(
      files[i, ],
      path = file.path(local_folder, files$name[i]),
      overwrite = TRUE
    )
  }
  invisible(file.path(local_folder, files$name))
}

# Read all .rds files in a Drive folder into a named list
gd_read_rds_folder <- function(remote_folder) {
  files <- drive_ls(gd_folder(remote_folder), pattern = "\\.rds$")
  out <- lapply(seq_len(nrow(files)), function(i) {
    tmp <- tempfile(fileext = ".rds")
    on.exit(unlink(tmp))
    drive_download(files[i, ], path = tmp, overwrite = TRUE)
    readRDS(tmp)
  })
  names(out) <- sub("\\.rds$", "", files$name)
  out
}

# ---- Uploading from a model run ----------------------------------------------

# Uploads that failed this session (gd_upload())
gd_failed <- character()

# Upload a model fit as .rds, for use inside a model run. A cmdstanr fit is
# saved with $save_object(), which reads its draws in from CmdStan's CSV
# files first (saveRDS() alone would lose them). A failed upload warns and is
# recorded in gd_failed instead of stopping the run, so hours of fitting are
# not lost to a network error; call gd_report_failures() at the end.
gd_upload <- function(obj, remote_path) {
  ok <- tryCatch({
    if (inherits(obj, "CmdStanFit")) {
      tmp <- tempfile(fileext = ".rds")
      on.exit(unlink(tmp))
      obj$save_object(tmp)
      gd_push(tmp, remote_path)
    } else {
      gd_write_rds(obj, remote_path)
    }
    TRUE
  }, error = function(e) {
    warning("Google Drive upload failed: ", remote_path, ": ", conditionMessage(e), call. = FALSE)
    FALSE
  })
  if (!ok) gd_failed <<- c(gd_failed, remote_path)
  invisible(ok)
}

# A cmdstanr fit with its draws read in, so saveRDS() of a list holding fits
# keeps them (what $save_object() does for a single fit)
gd_load_cmdstan <- function(fit) {
  fit$draws()
  try(fit$sampler_diagnostics(), silent = TRUE)
  try(fit$init(), silent = TRUE)
  fit
}

# Stop if any upload this session failed, naming them
gd_report_failures <- function() {
  if (length(gd_failed)) {
    stop(length(gd_failed), " Google Drive upload(s) failed:\n  ",
         paste(gd_failed, collapse = "\n  "), call. = FALSE)
  }
  invisible(TRUE)
}
