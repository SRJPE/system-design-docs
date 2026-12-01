# Google Drive push/pull script
# Purpose: Model output files are often too large to store in GitHub alongside
# model code and are instead stored remotely on Google Drive. These files need
# to be accessed to extract and share results. The primary workflow is:
# run model -> push fit to GDrive -> extract results needed and save as CSV in GitHub repository
# This is an example script that can be used within the runSRJPE workflow

# install.packages("googledrive")

library(googledrive)

# ---- Connect -----------------------------------------------------------------
# First run opens a browser to sign in; the token is cached for later sessions.
# Set GDRIVE_EMAIL=you@example.com in ~/.Renviron to skip the account picker
# (needed when a model script runs with Rscript).

# Source helper functions
source("scripts/model-output-storage-helpers.R") # adjust filepath as needed

gd_auth()

version <- "0.0.0" # WY 2027

# ---- Examples ----------------------------------------------------------------
# List all files within a folder
gd_list("jpe-model-output-storage/test/0.0.0/btspasx")

# Read in one RDS file. It is OK if the file name has spaces in it
test_model_output <- gd_read_rds(
  "jpe-model-output-storage/test/0.0.0/btspasx/butte creek_2001.rds"
)

# Read in all RDS from a folder and save locally into a folder
gd_pull_rds_folder("jpe-model-output-storage/test/0.0.0/btspasx", "models/2027")

# Read in all RDS from a folder and then access by fit object
fits <- gd_read_rds_folder("jpe-model-output-storage/test/0.0.0/btspasx")
names(fits) # file names without .rds
fits$`butte creek_2006` # access one

# Push one file
gd_write_rds(
  fits$`butte creek_2006`,
  "jpe-model-output-storage/test/testfit.rds"
)

# ---- In a model run ----------------------------------------------------------
# Build the folder and file name with gd_path() and gd_file_name() so every
# model names files the same way, and upload with gd_upload(): a failed
# upload warns instead of stopping the run, and gd_report_failures() lists
# them at the end.

# A preseason model is named by its fit date. In a real run it would go to
#   gd_path("preseason-btspasx", name, version = version), i.e.
#   jpe-model-output-storage/0.0.0/preseason-btspasx/
#     11152026-btspasx-abundance-2006-butte_creek-butte_creek-v0.0.0.rds
# This example uploads to the test folder instead.
name <- gd_file_name(Sys.Date(), "btspasx", "abundance", run_year = 2006,
                     stream = "butte creek", site = "butte creek", version = version)
gd_upload(fits$`butte creek_2006`, file.path("jpe-model-output-storage/test", name))

# In-season output is named by the forecast date and goes in its month
# folder; JPE output also carries its scenario:
#   jpe-model-output-storage/0.0.0/jan/jpe/btspasx/
#     01152027-jpe-delta-2027-btspasx-dry-v0.0.0.rds
forecast_date <- as.Date("2027-01-15")
gd_file_name(forecast_date, "jpe", "delta", run_year = 2027,
             scenario = c("btspasx", "dry"), version = version)
gd_path(gd_month_folder(forecast_date), "jpe", "btspasx", version = version)

gd_report_failures()
