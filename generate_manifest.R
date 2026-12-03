# One-off script: generates manifest.json for the run_workflow.qmd Connect
# Cloud deployment. Earlier attempt used appFiles to try to restrict which
# files rsconnect scans for R package dependencies -- turns out appFiles
# only controls what's BUNDLED, not what's SCANNED: it still walked the
# whole repo (found 137 packages, including "shiny" from the unrelated
# shiny_app/ dashboard) regardless. This version physically isolates the
# scan: it copies only the pipeline's real files into a clean, separate
# staging folder OUTSIDE this repo (so shiny_app/, _archive/, old
# diagnose_*.R scripts, __pycache__ etc. simply don't exist anywhere in
# the scanned directory tree), runs rsconnect::writeManifest() from
# there, then copies the resulting manifest.json back into this repo's
# root.
#
# Run this from the repo root, either:
#   - In PowerShell:
#       cd C:\Users\TOURE\Documents\Gith_repositories\AFRO-Independant-Monitoring-data-workflow
#       & "C:\Program Files\R\R-4.4.1\bin\x64\Rscript.exe" generate_manifest.R
#   - Or from an R console already `setwd()`'d to that folder:
#       source("generate_manifest.R")

if (!requireNamespace("rsconnect", quietly = TRUE)) {
  cat("Installing rsconnect...\n")
  install.packages("rsconnect")
}

repo_root <- normalizePath(".")
stopifnot(file.exists(file.path(repo_root, "run_workflow.qmd")))  # sanity check: are we in the repo root?

# The exact files run_workflow.R / run_workflow.qmd actually touch,
# confirmed by grepping run_workflow.R's own SCRIPTS_DIR references plus
# the _env_loader/_sharepoint_client helper modules its Python scripts
# import. Nothing here comes from shiny_app/, _archive/, or any of the
# old one-off diagnose_*.R scripts.
pipeline_files <- c(
  "run_workflow.qmd",
  "requirements.txt",
  "config/config.yaml",
  "config/secrets.env.example",
  "scripts/run_workflow.R",
  "scripts/connect_cloud_diagnostics.R",
  "scripts/connect_cloud_run_pipeline.R",
  "scripts/regional_im_repository_builder.R",
  "scripts/clean_geonames.R",
  "scripts/AFRO_Advocacy_Intelligence_Report.R",
  "scripts/afro_im_intilligence_analysis_engine.R",
  "scripts/afro_region_im_deck_generation.R",
  "scripts/Fetch_im_data.py",
  "scripts/refresh_preparedness_lookup.py",
  "scripts/upload_to_sharepoint.py",
  "scripts/send_failure_alert.py",
  "scripts/_env_loader.py",
  "scripts/_sharepoint_client.py"
)

missing <- pipeline_files[!file.exists(file.path(repo_root, pipeline_files))]
if (length(missing) > 0) {
  stop("These expected files are missing -- fix the list before continuing:\n",
       paste(" -", missing, collapse = "\n"))
}

# A sibling of the repo, not nested inside it -- guarantees nothing from
# the repo (shiny_app/, etc.) can accidentally end up in the scanned tree.
stage_dir <- file.path(dirname(repo_root), "_connect_cloud_stage")
if (dir.exists(stage_dir)) unlink(stage_dir, recursive = TRUE)
dir.create(stage_dir, recursive = TRUE)

cat("Staging", length(pipeline_files), "files into:", stage_dir, "\n")
for (f in pipeline_files) {
  dest <- file.path(stage_dir, f)
  dir.create(dirname(dest), recursive = TRUE, showWarnings = FALSE)
  file.copy(file.path(repo_root, f), dest, overwrite = TRUE)
}

old_wd <- setwd(stage_dir)
on.exit(setwd(old_wd), add = TRUE)

cat("\nGenerating manifest.json from the isolated staging folder...\n")
rsconnect::writeManifest(
  appDir = ".",
  appPrimaryDoc = "run_workflow.qmd"
)

manifest_path <- file.path(stage_dir, "manifest.json")
stopifnot(file.exists(manifest_path))

pkgs <- names(jsonlite::fromJSON(manifest_path)$packages)
cat("\nCaptured", length(pkgs), "R package dependencies:\n")
cat(paste(" -", sort(pkgs)), sep = "\n")

if ("shiny" %in% tolower(pkgs)) {
  cat("\nWARNING: 'shiny' is STILL in the list even from the isolated\n")
  cat("staging folder -- that would mean one of the pipeline's own .R\n")
  cat("files genuinely references shiny somewhere. Tell Claude before\n")
  cat("committing this manifest.\n")
} else {
  cat("\nGood -- 'shiny' is NOT in the list.\n")
}

file.copy(manifest_path, file.path(repo_root, "manifest.json"), overwrite = TRUE)
cat("\nCopied manifest.json into the repo root:", file.path(repo_root, "manifest.json"), "\n")
cat("Next: git add manifest.json, commit, push, and retry the Connect Cloud publish.\n")
