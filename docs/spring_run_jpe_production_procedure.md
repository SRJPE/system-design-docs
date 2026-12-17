# Spring-run Chinook Salmon Subyearling Juvenile Production Estimate Production Procedure

Version 2027.1

Prepared by:

Brett Harvey (Department of Water Resources)

Ashley Vizek (FlowWest)

Submitted to California Department of Fish and Wildlife by the California Department of Water Resources on October 5, 2026 in partial satisfaction of Incidental Take Permit No. 2081-2023-054-00, Condition of Approval 7.9.3.

## Introduction

This document describes the steps that need to be performed annually to produce the annual Spring-run Juvenile Production Estimate (JPE) for subyearling outmigrants. The JPE is an annual forecast of the abundance and timing of juvenile spring-run Chinook salmon that are expected to enter the Sacramento-San Joaquin Delta from the Sacramento River basin during the upcoming outmigration season. The JPE is produced using a multi-model framework composed of six interactive models (Figure 1). Some of these models have different forms depending on whether they are producing a hindcast JPE (prior outmigration seasons), or a forecast JPE (current outmigration season). This document focuses on the forecast forms and describes the seasonal workflow for updating datasets, re-estimating model coefficients with updated datasets, and then running models in the appropriate sequence to produce annual JPE forecasts. The JPE framework is fully transparent through open and reproducible model code and datasets. The current season's JPE forecast will be updated on a regular basis throughout the water year with the expectation of reducing uncertainty in the JPE forecast as more data become available. When the entire season's outmigration data becomes available at the end of the season, the final JPE is essentially that year's JPE hindcast.

The inaugural JPE forecast will be produced for water year 2027 with the initial season's estimate available starting January 2027. The 2027 JPE will assess only subyearling outmigrants, also referred to as young-of-the-year (YOY) outmigrants. All datasets and models for the 2027 JPE are YOY-specific; methods for separating YOY and yearlings in the SRJPE datasets are documented in the [Yearling Ruleset Article](https://srjpe.github.io/SRJPEdata/articles/yearling_ruleset.html) on the SRJPEdata Github repository. Yearling outmigrant abundance will not be assessed because yearling monitoring and modeling frameworks are currently being developed for this purpose and historical yearling monitoring data is not sufficient for building models and estimating abundance. Future JPEs will continue to assess only young-of-the-year until monitoring and modeling are deemed sufficient by the Core Team to support a yearling JPE.

The model code that will be used to produce the JPE 2027 is undergoing active development and models are being updated according to comments and suggestions provided by the independent peer review hosted by the Delta Stewardship Council in 2026 ([Chamberlain et al. 2026](https://deltacouncil.ca.gov/pdf/science-program/reports/2026-04-29-spring-run-juvenile-production-estimate-independent-peer-review-final-report.pdf)). Documentation of these updates is described below (JPE Model Descriptions, Datasets and Code section). In addition to these updates, there is also ongoing updates to the data management infrastructure used by monitoring programs to report new data to JPE datasets (see [Spring-run JPE Data Management Plan](srjpe_data_management_plan.md)), and to the online code which is planned to allow increasingly linked and automated modeling steps to provide updated JPE forecasts throughout the outmigration season including linked and automated data and model output visualizations to inform potential future management processes reliant on the JPE forecasts. Planned automations will not all be in place for JPE 2027. This SOP describes the anticipated step-by-step semi-automated routine and schedule that will be used to produce JPE forecasts on a regular annual basis with the understanding that some of these automated steps will initially be performed manually to produce the inaugural 2027 JPE while long-term infrastructure is built and tested.

Because this is the first year using the JPE framework, these procedures may need to be adapted during the 2027 outmigration season to fix technical issues and update the 2028 guidelines. Model updates for JPE 2028 will also include independent peer review comments that were not yet addressed for JPE 2027, and other possible proposed updates following the model structural update process described later in Section 2.1 of this document. The JPE modeling framework and documentation system was designed to accommodate these types of updates to ensure new information can be rapidly and transparently incorporated to improve future JPE forecasts.

In addition to model updates, we anticipate this JPE Production Procedure document may also need updating based on lessons from the inaugural 2027 season and subsequent seasons or when the modeling process (order of operations, contacts, data repositories) is changed. This process will include initial review of updates by the JPE Core Team, followed by submittal of the updated document to CDFW for approval prior to implementation of the updated process.

## JPE Production Procedure

The JPE Production Procedure (JPEPP) describes the steps, timelines, and responsible parties for producing the annual JPE. The steps include links to any repositories specific to that step. Repositories are on publicly accessible platforms and include the data repositories (e.g. EDI) that need to be updated by specified dates, and GitHub repositories containing the code to aggregate combined datasets as input to models, and code to refit model coefficients to new data and run models to produce the JPE. Many of these steps are automated or semi-automated, and more steps will be automated in the future to the extent reasonable and possible. The repositories are organized into a multi-layered documentation system with links to increasingly detailed information describing monitoring programs, datasets, models and model code used in the JPE forecast process. This layout accommodates the need to update datasets and refit models to the updated datasets without needing to update this overarching SOP or causing version control issues.

#### Key Resources

- [SRJPE GitHub Organization](https://github.com/SRJPE): where all code and documentation for the JPE program is stored, versioned, and made accessible
- [Spring-run JPE Data Management Plan](srjpe_data_management_plan.md): a working document that describes data sources and products as well as the full dataset and model system for the JPE. The SOP is a companion document.
- [SRJPEdata R package](https://github.com/SRJPE/SRJPEdata): R data package for data inputs to JPE models. This package is in active development and will updated to include tagged releases and DOI associated with manuscript publication and JPE estimates.
- [SRJPEmodel R package](https://github.com/SRJPE/SRJPEmodel): R package with functions for running models. This package is in active development.

![Schematic of the JPE model framework](images/jpe_model_framework_schematic.png)

*Figure 1. Schematic of the JPE model framework to provide context for the SOP.*

## Regular JPE Workflow

This describes the anticipated steps for producing the annual JPE beyond 2027 (Table 1, Figure 2). Further below we describe interim steps to produce JPE 2027 while automated pipelines are being established.

### Overview

*Table 1. Summary of the phases of the JPE workflow.*

| **Season** | **Timing** | **Key Actions** |
| --- | --- | --- |
| Prior to the beginning of the forecast season (Pre-season) | June–December | Update SRJPEdata and EDI packages (where relevant), including discharge, water temperature, juvenile RST, genetics, acoustic telemetry from previous brood year, and adult escapement for current brood year. Refit submodels with updated data: BTSPAS-X, survival, PLAD, stock-recruit, inseason. |
| During the forecast season (Forecast) | January–May of current outmigration season | Update SRJPEdata weekly with juvenile RST and discharge data from the current year. Update tributary outmigrant estimates for the current brood year prior to running the forecast. Forecast JPE monthly. |

![Schematic of the JPE workflow key actions and timeline](images/jpe_workflow_timeline.png)

*Figure 2. Schematic of the JPE workflow key actions and timeline.*

### Annual JPE Workflow Steps, Timing, and Responsibilities

DWR or a DWR contractor (currently FlowWest) is responsible for overseeing the overall process described below and for performing any of the process steps not specifically assigned under that step.

#### 1. Pre-Season: Restructuring (optional) and Refitting Models between Juvenile Outmigration Seasons (June–December)

##### 1.1 Update Datasets in SRJPEdata Package (annually Jun-Dec)

Data Stewards (Tables 2 and 3) are responsible for updating data repositories (typically EDI repositories) regularly throughout the year at a frequency dependent on data type and reporting needs. This data is pulled from repositories into the SRJPEdata package stored on GitHub ([https://github.com/SRJPE/SRJPEdata](https://github.com/SRJPE/SRJPEdata)) for running models and reporting. At the end of each outmigration season, repositories for RST catch and efficiency, genetics, environmental data, and survival studies are updated to allow re-fitting of JPE models (step 1.3) prior to using the models to produce the next season's JPE. Instructions and code to perform this annual data update are at [SRJPEdata](https://github.com/SRJPE/SRJPEdata). Refer to model repositories for guidance on refitting and running models (Table 4).

Between December 1–15, the SR JPE Program Data Steward (currently FlowWest under contract to DWR) coordinates with Data Stewards from each monitoring program to complete the annual update of adult datasets with the current brood year's estimates. The process and protocols for each program were established with Data Stewards and are documented in SRJPEdata ([pull_adult_data.R](https://github.com/SRJPE/SRJPEdata/blob/main/data-raw/pull_data_scripts/pull_adult_data.R)). If adult data updates are not available, forecasts use modeled averages; however, if data becomes available before any subsequent forecast, it is used for those forecasts. There is currently no plan for an automated pipeline.

*Table 2. Data repository stewards and update frequency during each outmigration season based on SRJPEdata package pulls for JPE forecasts and other reporting.*

| **Repository** | **Data Steward** | **Update Frequency** | **Pull Frequency** |
| --- | --- | --- | --- |
| Adult (redd, holding, carcass, video monitoring) | Data Stewards (see Table 3) | Deer, Mill, and Yuba have published adult data on EDI. These repositories are typically updated annually. Data from other tributaries is provided to the Program Steward annually by December 1. | Annually mid-December |
| Juvenile (Rotary Screw Trap; RST) | Data Stewards (see Table 3) | Programs on DataTackle update EDI packages weekly using an automated workflow. Programs not on DataTackle email the Program Steward EDI package updates on a biweekly basis. | Weekly |
| Genetics | Sean Canfield (Sean.Canfield@water.ca.gov) | It is expected that the genetics EDI package will be automated to update on a weekly or biweekly basis. This is the first season this package will be updated within season. | Weekly |
| Acoustic Telemetry | Ryan Revnak (Ryan.Revnak@wildlife.ca.gov) Casey Campos (Casey.Campos@water.ca.gov) | Data publication and access is facilitated by [ERDDAPP](https://www.ncei.noaa.gov/erddap/index.html) and assumed to be updated annually. | Annually |
| Flow | USGS, CDEC Katie Lentz for Feather River flow data on publicly accessible (excellentzconsulting@outlook.com) | Data on USGS and CDEC are assumed to be updated in near real-time. | Monthly; data that are not publicly accessible are pulled annually |
| Temperature | USGS, CDEC Natasha Wingerter for Battle and Clear temperature data (natasha_wingerter@fws.gov) | Data on USGS and CDEC are assumed to be updated in near real-time. | Monthly; Battle/Clear annually |

*Table 3. Current Data Stewards responsible for updating repositories for RST data (annually, following the end of each outmigration season and prior to refitting models; and weekly within an outmigration season) and adult data (prior to running the JPE models for the upcoming outmigration season). Data that are not currently published are provided annually to the SR JPE Program Data Steward.*

| **Stream** | **Monitoring Data Steward** | **Data Repository Links** |
| --- | --- | --- |
| Battle Creek | Natasha Wingerter ([natasha_wingerter@fws.gov](mailto:natasha_wingerter@fws.gov)) Gabby Moreno ([gabriella_moreno@fws.gov](mailto:gabriella_moreno@fws.gov)) Melody Scarborough (melody_scarborough@fws.gov) | [Battle & Clear RST EDI Data Package](https://portal.edirepository.org/nis/mapbrowse?scope=edi&identifier=1509) Adult data is not currently published |
| Butte Creek | Grant Henley ([grantton.henley@wildlife.ca.gov](mailto:grantton.henley@wildlife.ca.gov)) Anna Allison (anna.allison@wildlife.ca.gov) | [Butte RST EDI Data Package](https://portal.edirepository.org/nis/mapbrowse?scope=edi&identifier=1497) Adult data is not published |
| Clear Creek | Natasha Wingerter (natasha_wingerter@fws.gov) Teresa Urrutia ([teresa_urrutia@fws.gov](mailto:teresa_urrutia@fws.gov)) Jacie Knight (jacie_knight@fws.gov) | [Battle & Clear RST EDI Data Package](https://portal.edirepository.org/nis/mapbrowse?scope=edi&identifier=1509) Adult data is not published |
| Deer Creek | Ryan Revnak (ryan.revnak@wildlife.ca.gov) | [Deer & Mill RST EDI Data Package](https://portal.edirepository.org/nis/mapbrowse?scope=edi&identifier=1775) [Deer & Mill Adult EDI Package](https://portal.edirepository.org/nis/mapbrowse?packageid=edi.1672.1) |
| Feather River | Kassie Henley (kassie.henley@water.ca.gov) | [Feather RST EDI Data Package](https://portal.edirepository.org/nis/mapbrowse?scope=edi&identifier=1239) Adult data is not published |
| Mill Creek | Ryan Revnak (ryan.revnak@wildlife.ca.gov) | [Deer & Mill RST EDI Data Package](https://portal.edirepository.org/nis/mapbrowse?scope=edi&identifier=1775) [Deer & Mill Adult EDI Package](https://portal.edirepository.org/nis/mapbrowse?packageid=edi.1672.1) |
| Yuba River | Casey Campos (casey.campos@water.ca.gov) | [Yuba RST EDI Data Package](https://portal.edirepository.org/nis/mapbrowse?scope=edi&identifier=1529) [Yuba Adult EDI Data Package](https://portal.edirepository.org/nis/mapbrowse?scope=edi&identifier=1707) |
| SR JPE Program Data Steward | Ashley Vizek ([avizek@flowwest.com](mailto:avizek@flowwest.com)) Liz Stebbins (lstebbins@flowwest.com) | See Key Resources section |

##### 1.2 Modifications to Model Structure and Code (as needed Jun-Aug)

Here we distinguish between model refits (step 1.3 below) which are the annual re-estimation of model coefficients using updated datasets, and model modifications which are structural changes to the models that may occur at multi-year intervals. Structural modification may include changes such as adding or removing covariates or broader changes to models or the modeling framework based on new information. Modifications to model structure is a separate process from producing the annual JPE and is documented in the [SR JPE Model Modification Process](process/model_modification_process.md). These modifications require more in depth review and approval than simple refitting of models. While model development leading to proposed modifications may be ongoing, translation of those modifications to the automated code used to produce the JPE is only implemented between outmigration seasons following approval. Structural code modifications are completed during the "off season" prior to refitting the models (step 1.3) for use in the following season's JPE forecasts. The implementation of structural model modifications into the code is tracked as an updated version of SRJPEmodel package, where model code is functionalized. Prior versions are maintained on the SRJPE repository for reference.

##### 1.3 Refit Models (annually Aug-Nov)

Following updating of datasets with the previous year's data (and current brood year's adult escapement) and any model structure modifications, updated datasets are used to refit models and produce re-estimated model coefficients. Each of the following models are updated:

- **BTSPAS-X** — estimates site-specific juvenile outmigrant abundance passing rotary screw trap (RST) sites based on catch, efficiency trial, and environmental data
- **PLAD** — estimates or forecasts (depending on application) RST site-specific run-type proportions for weekly juvenile abundance estimates from BTSPAS-X based on spawner abundance, juvenile fork length, genetics, and environmental data
- **Stock-Recruit** — forecasts tributary-specific annual spring-run outmigrant abundance passing tributary RST site based on RST abundance, PLAD run type, spawner abundance and environmental data, including potentially forecasted environmental data
- **Inseason Outmigrant** — estimates or forecasts (depending on application) tributary-specific spring-run outmigration timing and abundance based on RST abundance (including to-date within season weekly estimates), PLAD run-type and fork length (including forecasts for future weeks of the current season), and environmental data, including potentially forecasted environmental data
- **Survival and Travel Time** — estimates or forecasts (depending on application) survival and travel time from tributary RST sites to the point of Delta entry based on survival data and environmental data, including potentially within season survival study data and forecasted environmental data

Details on how to refit models are in the individual model code repositories. Most models are refit by running scripts in the [runSRJPE](https://github.com/SRJPE/runSRJPE) repository and refit versions are then stored in Google Drive (ultimately CNRA Azure data storage).

Currently all models have a repository where model code is versioned and documented. These individual model repositories were envisioned to be linked to manuscript publications; however, manuscripts are still in development. All models will eventually be functionalized and documented in an R package (SRJPEmodel). The runSRJPE repository is where models are run for the SR JPE forecast, and as model code is functionalized the runSRJPE repository is also updated (Table 4).

*Table 4. GitHub repositories for model code versioning and documentation.*

| **Model** | **Repository Name** | **Repository Link** |
| --- | --- | --- |
| BTSPAS-X* | SRJPE/bt-spas-x | [https://github.com/SRJPE/bt-spas-x](https://github.com/SRJPE/bt-spas-x) |
| PLAD* | SRJPE/plad | [https://github.com/SRJPE/plad](https://github.com/SRJPE/plad) |
| Stock-recruit* | SRJPE/stock-recruit | [https://github.com/SRJPE/stock-recruit](https://github.com/SRJPE/stock-recruit) |
| Inseason* | SRJPE/in-season | [https://github.com/SRJPE/in-season](https://github.com/SRJPE/in-season) |
| Survival and Travel time* | SRJPE/survival-travel-time | [https://github.com/SRJPE/survival-travel-time](https://github.com/SRJPE/survival-travel-time) |
| Integrated Model | SRJPE/runSRJPE | [https://github.com/SRJPE/runSRJPE](https://github.com/SRJPE/runSRJPE) |
| SRJPEmodel | SRJPE/SRJPEmodel R package with functionalized model code (in active development) | [https://github.com/SRJPE/SRJPEmodel](https://github.com/SRJPE/SRJPEmodel) |

**Note that these repositories were developed as a companion to model manuscripts. These repositories are currently private and will be made public when manuscripts are published. All code used to produce the SRJPE forecast is contained in runSRJPE and is publicly available.*

##### 1.4 Review Model Fits (annually Sep-Oct)

After model fits are updated, each fit is reviewed by the designated model lead to verify automated code functioned correctly (Table 5). The refitting process and fit checks are expected to become more automated and routine over time as models stabilize, potentially allowing review to be delegated to a specific individual. Following review, lead modelers record the model fit as "reviewed and approved." Model output [storage](model_output_storage_wy2027.md) and versioning information will be stored in the DWR JPE Azure subscription (this may be delayed for the January 2027 JPE as we work out subscription details). Each forecast will be referred to simply by the forecast year and month (e.g. 2027, January forecast), and will be annotated with the model code version and data package used to produce it (e.g. model version 1.0, data package 1.0). The SR JPE Program Data Steward (currently FlowWest) is responsible for ensuring the designated reviewers have reviewed and approved the fits.

*Table 5. Model leads and contact information for model fit review (step 1.4).*

| **Model** | **Reviewer(s)** | **Contact Information** |
| --- | --- | --- |
| BTSPAS-X | Bill Pine (ICF) Liz Stebbins (FlowWest) | [wepine@protonmail.com](mailto:wepine@protonmail.com) [lstebbins@flowwest.com](mailto:lstebbins@flowwest.com) |
| PLAD | Noble Hendrix (QEDA) | noble@qedaconsulting.com |
| Stock-recruit | Bill Pine (ICF) Liz Stebbins (FlowWest) | [wepine@protonmail.com](mailto:wepine@protonmail.com) [lstebbins@flowwest.com](mailto:lstebbins@flowwest.com) |
| Inseason | Alex Vaisval (DWR) Noble Hendrix (QEDA) | [alexander.vaisval@water.ca.gov](mailto:alexander.vaisval@water.ca.gov) [noble@qedaconsulting.com](mailto:noble@qedaconsulting.com) |
| Survival | Flora Cordoleani (NMFS) Bill Pine (ICF) | [flora.cordoleani@noaa.gov](mailto:flora.cordoleani@noaa.gov) [wepine@protonmail.com](mailto:wepine@protonmail.com) |

#### 2. Serial JPE Forecasts (January–May)

Tributary stock-recruit relationships serve as priors for the tributary-specific JPE forecasts. Decisions about how the stock-recruit is run when adult data is not available are documented with the forecast report.

Serial JPE forecasts are produced monthly on the about the 15th of January, February, March, April, and May (the exact might shift to best align with a full Julian week). This reporting frequency may change based on management input. Each of the following steps are repeated monthly to provide an updated JPE forecast.

Refer to runSRJPE for more details on running forecast models (Table 4).

##### 2.1 Update Data in SRJPEdata Package

As close to the forecast date as possible (typically the week prior to the forecast), pull the most current weekly RST and discharge data into SRJPEdata. Refer to [SRJPEdata](https://github.com/SRJPE/SRJPEdata) for update instructions.

##### 2.2 Run Tributary-Specific JPE Forecast Models

After in-season data are updated:

1. Use BTSPAS-X and PLAD models to produce weekly spring-run outmigrant abundance estimates for the weeks prior to the forecast date.
2. Use the Inseason Outmigrant models to forecast weekly tributary-specific outmigrant abundances based on weekly spring-run outmigrant abundance estimates from step 1, environmental data, and current season's adult data (adult data may be used directly as a covariate or via priors from the Stock-Recruit based JPE forecasts).
3. Use PLAD models to estimate fork length distributions for each forecast week.
4. Use the Survival/Travel Time models to forecast the survival rate and arrival timing at the Delta of weekly outmigrant groups based on weekly outmigrant abundances from step 2 and fork lengths from step 3.
5. Sum the tributary-specific forecasted weekly abundances and arrival timing to forecast the Sacramento River basin-wide spring-run JPE.

Refer to the model repositories for more details on running forecast models.

##### 2.3 Review Inseason Forecasts

Prior to issuing the forecast on the 15th, forecast results are reviewed and recorded as "approved" by model leads in the metadata documentation for each forecast as a certification that automated model code functioned correctly. The SR JPE Program Data Steward (currently FlowWest) ensures that model leads review and approve the JPE forecasts by the forecast deadline. This review step is expected to become more automated as the workflow matures. The metadata documentation will be stored in the CNRA Azure model database (named "jpemodelresults") with the model versions used for each forecast.

*Table 6. Model run schedule.*

| **Model** | **Reviewers** | **Run Frequency** |
| --- | --- | --- |
| Stock-recruit forecast | JPE Modeling Team | January 1 |
| BTSPAS-X in-season abundance | no review | Monthly for 15th of January – May forecasts |
| PLAD in-season run ID | no review | Monthly for 15th of January – May forecasts |
| Integrated Model JPE forecasts (Inseason + PLAD + Survival) | JPE Modeling Team | Monthly for 15th of January – May forecasts |

#### Approval Process

For review steps 1.4 and 2.3 above, Modeling Team reviewer(s) must assign one of two statuses:

- Pending approval — the output requires revision before it can be used.
- Approved — the model lead for each model within the Modeling Team has reviewed the output and confirmed it is ready for use in JPE forecasting.

For pending status, the reviewer must detail any needed revisions prior to re-review. Status, version, reviewer information, and if pending the needed revisions are recorded alongside each model fit or forecast output in the data store. This versioning record provides an audit trail and supports reproducibility across JPE production years.

#### Annual JPE Reports

The JPE forecasts are communicated as a Quarto report with figures and explanatory text which may eventually be accompanied by an interactive R Shiny application. The report documents the model and dataset versions used for each forecast, which are available on the repositories along with the most current model documentation, manuscripts or draft manuscripts. The report provides links to the appropriate repositories. The initial report of the season issued on January 15 is augmented monthly as new JPE forecasts are issued using up-to-date in-season data. The template for the monthly report will be iteratively updated based on feedback from the Core Team and other users. A companion dashboard with links to the JPE reports and related information should be available midway through the 2027 outmigration season, and will update regularly with the latest monitoring information and JPE forecasts.

### JPE Model Descriptions, Datasets and Code

There are five submodels in the JPE — BTSPAS-X, survival (and travel time), PLAD, stock recruit, and Inseason Outmigrant — all of which come together in the JPE Integrated Model. The JPE model suite underwent two interagency reviews in 2024 and 2025, resulting in a modeling approach approved by the interagency JPE Core Team in June of 2025. The approved approach was described in a set of documents, which were then submitted to an independent peer review organized by the Delta Stewardship Council in the winter of 2026. The 2027 JPE forecasts and weekly outmigrant abundance estimates are produced using the modeling framework selected by the JPE Core Team in June 2025 as described in the [2026 Independent Peer Review](https://deltacouncil.ca.gov/delta-science-program/spring-run-juvenile-production-estimate-independent-peer-review) materials with modifications to models following immediately actionable recommendations from the independent peer review. Modifications are listed for each model in the model_updates.md markdown file accessible on the landing page for each model repository linked below. As models are updated, repositories are being continuously updated to functionalize model code and automate data retrieval and model runs on a regular automated schedule (see Table 4 for model repository links).

Model modifications based on the Independent Peer Review panel recommendations will eventually be described in peer-reviewed journals. As journal articles are published, they will replace the model descriptions submitted to the 2026 Independent Peer Review and become the definitive model descriptions. This will be documented in the model_updates.md file in the [runSRJPE](https://github.com/SRJPE/runSRJPE) repository.

## References

Chamberlain, C., G. Ruggerone, K. Vasbinder, J. Olden, C. Schwarz. 2026. Spring-Run Juvenile Production Estimate Independent Peer Review: A Report to the Delta Science Program. Delta Science Program. [https://deltacouncil.ca.gov/pdf/science-program/reports/2026-04-29-spring-run-juvenile-production-estimate-independent-peer-review-final-report.pdf](https://deltacouncil.ca.gov/pdf/science-program/reports/2026-04-29-spring-run-juvenile-production-estimate-independent-peer-review-final-report.pdf). Accessed July 17, 2026.
