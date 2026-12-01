# Model Output Storage & Versioning

This document describes the model output storage and versioning solution for water year 2027. More permanent solutions are in development and involve blob storage on Azure and access via an API.

## Versioning

This applies to how model code in runSRJPE will be versioned. All model output will be tied to a version of the model code used to produce it.

We will follow semantic versioning - major.minor.patch. Major will represent a new forecast year whereas minor will represent iterations within that year. Patch will include any bug fixes or updates to an iteration. Versioning will only track published forecasts meaning that results have been shared through the dashboard and a GitHub release of runSRJPE published. Ideally model code will not change within a forecast season and the version may remain within the major version. The model output changes within season as the data changes but the code does not. In some cases, developments may happen within season or patches made.

Water year 2027 will use the beta versioning - 0.0.0. This is the first year the JPE is being produced and should be viewed as a preliminary or beta run. 

- Forecast season 2027 - 0.0.0
- Forecast season 2028 - 1.0.0

All model code used to produce the JPE will be tagged as a GitHub release with the appropriate version number. 

Each forecast version will have a number of associated model outputs, and similarly model output will be labeled with the associated version. In runSRJPE the version is set once, as `jpe_version` in `config/forecast_config.R`, and it names both the Google Drive folder and every uploaded file.

## Storage

For water year 2027, Google Drive will be used as the blob storage solution. 

**Folder structure**

```
jpe-model-output-storage/
└── 0.0.0/                      # one folder per version
    │   preseason: fit once before the season (named by fit date)
    ├── preseason-btspasx/      # all-history BT-SPAS-X (pCap + abundance for every past site and run year)
    ├── inseason/               # in-season timing model (one file per tributary)
    ├── stockrecruit/           # one file per tributary
    ├── survivaltt/             # survival and travel time
    ├── plad/
    │   in season: one folder per forecast date (named by forecast date)
    ├── jan/                    # Jan 15 forecast
    │   ├── btspasx/            # the season's BT-SPAS-X refit (pCap + abundance so far)
    │   └── jpe/
    │       ├── btspasx/        # one folder per capture probability scenario
    │       ├── low/
    │       ├── medium/
    │       └── high/
    ├── feb/                    # Feb 19
    ├── mar/                    # Mar 19
    ├── apr/                    # Apr 16
    └── may/                    # May 14
```

Each model folder gets an `archive/` folder when needed (see Workflow).

- `preseason-btspasx`, `inseason`, `stockrecruit`, `survivaltt` and `plad` hold model output that is fit once before the season and used on every forecast date. The in-season timing model is fit before the season (it uses only completed seasons) so it sits here rather than in the month folders.
- Each month folder holds the output of that month's forecast date: the season's BT-SPAS-X refit and the JPE.
- Scenarios: survival is fit once and the discharge scenarios are applied inside the JPE forecast, so `survivaltt` has no scenario folders. The JPE is fit once per capture probability scenario (`btspasx`, `low`, `medium`, `high`), so `jpe` has one folder for each. The discharge scenarios (`dry`, `average`, `wet`, `similar past years`) apply only to the Delta step, so they are a field in the Delta file names rather than folders.

Model output files are `.rds` files. A file that needs several objects holds a named list of them. A cmdstanr fit is saved with `$save_object()` (`gd_upload()` does this) so that its draws are kept. Some models like BTSPAS-X may contain many files.

Note that Ashley owns this Google Drive folder through avizek@flowwest.com and access can be granted by contacting Ashley Vizek. You will then need to add a Shortcut to this folder to your "My Drive" so that the folder appears in your "My Drive"

**File naming convention**

date-modelname-modelcomponent-runyear-stream-site-scenario-version

*runyear, stream, site and scenario only apply to certain models

Fields are separated by `-`. A space within a field is written as `_` (e.g. `deer_creek`, `knights_landing`), and everything is lower case, so a file name can be split back into its fields. `gd_file_name()` in `scripts/model-output-storage-helpers.R` builds names this way.

- date: mmddyyyy; 11062026. The **forecast date** for in-season output (the month folders: the season's BT-SPAS-X refit and the JPE), so a run made the day before a forecast is named for it. The **fit date** for preseason models (preseason-btspasx, inseason, stockrecruit, survivaltt, plad).
- modelname: btspasx, stockrecruit, survivaltt, plad, inseason, jpe
- modelcomponent:
  - btspasx: abundance, pcapkl, pcaptis, pcapall
  - survivaltt: telemetry, cwtpooled, cwtweekly, cwtonewayhmed, cwtgammag1, stm
  - stockrecruit: rickermu, rickernull (the model used for that tributary)
  - inseason: checkpoint (one file per tributary, holding every issue week's fit)
  - jpe: fit (the JPE.stan fit with its data and draws), delta (Delta JPE draws), metadata (what produced the run)
- runyear: yyyy; 2026. This applies to plad, btspasx-abundance, inseason, jpe
- stream-site: e.g., battle_creek-ubc, feather_river-eye_riffle. This applies to plad, btspasx-abundance, inseason, stockrecruit
- scenario: jpe only. The capture probability scenario (btspasx, low, medium, high), followed by the discharge scenario for delta files (dry, average, wet, similar_past_years)
- version: v followed by the full version; v0.0.0, v1.10.0

Examples:

- `11152026-btspasx-abundance-2006-butte_creek-butte_creek-v0.0.0.rds` (preseason-btspasx/)
- `11152026-btspasx-pcapkl-v0.0.0.rds` (preseason-btspasx/)
- `11202026-inseason-checkpoint-2027-deer_creek-deer_creek-v0.0.0.rds` (inseason/)
- `11182026-stockrecruit-rickermu-battle_creek-ubc-v0.0.0.rds` (stockrecruit/)
- `01152027-btspasx-abundance-2027-deer_creek-deer_creek-v0.0.0.rds` (jan/btspasx/)
- `01152027-jpe-fit-2027-btspasx-v0.0.0.rds` (jan/jpe/btspasx/)
- `01152027-jpe-delta-2027-btspasx-similar_past_years-v0.0.0.rds` (jan/jpe/btspasx/)
- `01152027-jpe-metadata-2027-v0.0.0.rds` (jan/jpe/)

**csv results output**

What a dependent model or the forecast needs from a `.rds` fit is extracted when the model is fit and saved as `.csv` (or `.csv.gz`) in the GitHub repository. These CSVs are the hand-off between models: dependent models read the committed CSV, not the `.rds`. The `.rds` on Google Drive is the record of the fit, pulled only to extract something new or check a result. This keeps the hand-offs plain, inspectable and version-controlled, and a run doesn't need Drive access to read its inputs.

Each CSV records which fit it came from (for example a `drive_file` column with the `.rds` file name), so it stays connected to the model output. The code owner should maintain the `.csv` files so that there are not multiple copies of the same file in the repository.

CSV naming (proposed):

- **A CSV extracted from one `.rds` takes that file's name**, with `.csv` or `.csv.gz`. For example the BT-SPAS-X weekly abundance draws of one fit are `11152026-btspasx-abundance-2006-butte_creek-butte_creek-v0.0.0.csv.gz`, next to an index (`fit_index.csv`) that lists every fit of the run with its file name. Code finds these files through the index, never by parsing names.
- **A CSV that combines many fits** (all tributaries' stock-recruit draws, the timing curves, the survival parameter draws, a forecast's results) **keeps a short descriptive name** (e.g. `stock_recruit_draws.csv`, `survival_pars.csv.gz`) and lists the `.rds` it came from in a column (`drive_file`) or a manifest. Its folder can carry the date and version (e.g. `<date>-stockrecruit-v0.0.0/`), so the config points at one folder per run and the code that reads the files stays the same.

This storage option also allows easy connection to results output. For instance, the dashboard could rely on `.csv` results output rather than pull down the `.rds` object and then extract results, as this takes longer to do on the fly.

*Caution* It would be easy for `.csv` files to become disconnected from the final model output. Write the CSVs in the same script that fits the model and uploads the `.rds`, never by hand, and record the `.rds` file name in them.


## Workflow

**Push**

run model -> push output `.rds` to GDrive -> extract the results the next step needs and save as `.csv` in GitHub

Integrate pushing functions from `scripts/model-output-storage-helpers.R` into the model run workflow (`scripts/model-output-access.R` has examples):

- Build the folder with `gd_path()` (and `gd_month_folder()` for a forecast date) and the file name with `gd_file_name()`.
- Upload with `gd_upload()`. A failed upload warns and the run continues, so hours of fitting are not lost to a network error. Call `gd_report_failures()` at the end of the script to stop with a list of what failed.
- Check the Drive folder can be reached (`gd_folder()`) at the start of a long run, before fitting.
- Sign in with `gd_auth()`. Set `GDRIVE_EMAIL` in `~/.Renviron` so scripts run with Rscript don't stop at the account picker.

runSRJPE was envisioned as the repository to hold all model code related to the JPE use case of running the models. Separate model repositories were set up to facilitate model development and manuscript documentation. 

As models are being run it is possible that they may need to be rerun or mistakes are made during the process. Rather than keeping track of versioning in this development period we will rely on the date string in the file name. Versioning is to keep track of published model output, not output in development.

All model runs (unless they are complete scratch) should be stored on the Google Drive with the date in the file name. When the forecast is being prepared, the team (primarily, Liz, Alex, Ashley, Bill) will go through and move older files to an "archive" folder. For example if there were multiple BT-SPAS-X runs for the January forecast, we would create an archive folder (jan/btspasx/archive) and move the out of date files there. Only the model output used in the January 2027 forecast should be stored at the root (jan/btspasx). The same applies to the preseason folders (e.g. inseason/archive).

**Pull**

read the committed `.csv` -> run dependent model -> refer back to the push workflow

Submodels within the JPE rely on output from other models. Because the results needed are extracted into `.csv` (stored within GitHub) when a model is fit, a dependent model reads that `.csv`. A `.rds` file is pulled from GDrive (`gd_read_rds()`) only when something new needs to be extracted from a fit, and the new `.csv` is then committed. Then refer back to the push workflow.

