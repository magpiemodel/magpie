# |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
# |  authors, and contributors see CITATION.cff file. This file is part
# |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
# |  AGPL-3.0, you are granted additional permissions described in the
# |  MAgPIE License Exception, version 1.0 (see LICENSE file).
# |  Contact: magpie@pik-potsdam.de

# ----------------------------------------------------------
# description: Test that each food target switch of s15_exo_diet 3 isolates its food group
# ----------------------------------------------------------

# Expected results:
# - EL3: EAT-Lancet diet with default switches; unchanged by the switch fixes.
# - EL3_off: all s15_exo_* food targets off and c15_kcal_scen = endo reproduce the
#   food demand of the default run (no food group is changed by a deactivated target;
#   before, sugar crops and molasses were always set to 0).

library(gms)
library(lucode2)
library(magclass)

# Load start_run(cfg) function which is needed to start MAgPIE runs
source("scripts/start_functions.R")

prefix <- "test_exo_diet_isolation"

setupConfig <- function() {
  source("config/default.cfg", local = TRUE)
  # use the archived calibration factors, so that the runs differ only in the tested switches
  cfg$recalibrate_landconversion_cost <- FALSE
  cfg$results_folder <- "output/:title:"
  return(cfg)
}

cfg <- setupConfig()
cfg$title <- paste(prefix, "default", sep = "_")
start_run(cfg, codeCheck = FALSE)

cfg <- setupConfig()
cfg$title <- paste(prefix, "EL3", sep = "_")
cfg$gms$s15_exo_diet <- 3
start_run(cfg, codeCheck = FALSE)

cfg <- setupConfig()
cfg$title <- paste(prefix, "EL3_off", sep = "_")
cfg$gms$s15_exo_diet  <- 3
cfg$gms$c15_kcal_scen <- "endo"
for (target in c("monogastric", "ruminant", "fish", "fruitvegnut", "roots", "pulses",
                 "sugar", "sugarcrops", "oils", "brans", "scp", "alcohol")) {
  cfg$gms[[paste0("s15_exo_", target)]] <- 0
}
start_run(cfg, codeCheck = FALSE)
