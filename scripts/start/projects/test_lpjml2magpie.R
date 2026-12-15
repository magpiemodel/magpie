# |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
# |  authors, and contributors see CITATION.cff file. This file is part
# |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
# |  AGPL-3.0, you are granted additional permissions described in the
# |  MAgPIE License Exception, version 1.0 (see LICENSE file).
# |  Contact: magpie@pik-potsdam.de

# ----------------------------------------------------------
# description: Test new lpjml version in magpie
# ----------------------------------------------------------
## Load lucode2 and gms to use setScenario later
library(lucode2)
library(gms)

# Load start_run(cfg) function which is needed to start MAgPIE runs
source("scripts/start_functions.R")

# Each run block below sources the default configuration itself, so that no run
# depends on cfg settings made for the runs before. All cfg adjustments
# therefore have to be part of the run block they belong to.
title <- "LPJmL5_Dez26"

#################
#### Default ####
#################
source("config/default.cfg")
cfg$title <- paste0(title, "_Default")

# standard settings
cfg <- setScenario(cfg, c("cc", "SSP2", "NPI"))

#cfg$recalibrate_landconversion_cost <- TRUE

start_run(cfg, codeCheck = FALSE)

#####################################
#### Different Climate Scenarios ####
#####################################
# rcp 1.9
source("config/default.cfg")
cfg$title <- paste0(title, "_RCP1.9")
cfg$input["cellular"] <- "rev4.140L2M_m5_h12_49f536d8_cellularmagpie_c200_MRI-ESM2-0-ssp119_lpjml-afa9ad53.tgz"

# standard settings
cfg <- setScenario(cfg, c("cc", "SSP2", "NPI", "rcp1p9"))

start_run(cfg, codeCheck = FALSE)

# rcp 2.6
source("config/default.cfg")
cfg$title <- paste0(title, "_RCP2.6")
cfg$input["cellular"] <- "rev4.140L2M_m5_h12_318a7653_cellularmagpie_c200_MRI-ESM2-0-ssp126_lpjml-afa9ad53.tgz"

# standard settings
cfg <- setScenario(cfg, c("cc", "SSP2", "NPI", "rcp2p6"))

start_run(cfg, codeCheck = FALSE)

# rcp 4.5
source("config/default.cfg")
cfg$title <- paste0(title, "_RCP4.5")
cfg$input["cellular"] <- "rev4.140L2M_m5_h12_79414dfd_cellularmagpie_c200_MRI-ESM2-0-ssp245_lpjml-afa9ad53.tgz"

# standard settings
cfg <- setScenario(cfg, c("cc", "SSP2", "NPI", "rcp4p5"))

start_run(cfg, codeCheck = FALSE)

# rcp 6.0
source("config/default.cfg")
cfg$title <- paste0(title, "_RCP6.0")
cfg$input["cellular"] <- "rev4.140L2M_m5_h12_3ab04e35_cellularmagpie_c200_MRI-ESM2-0-ssp460_lpjml-afa9ad53.tgz"

# standard settings
cfg <- setScenario(cfg, c("cc", "SSP2", "NPI", "rcp6p0"))

start_run(cfg, codeCheck = FALSE)

# rcp 7.0
source("config/default.cfg")
cfg$title <- paste0(title, "_RCP7.0")
cfg$input["cellular"] <- "rev4.140L2M_m5_h12_2bea75d3_cellularmagpie_c200_MRI-ESM2-0-ssp370_lpjml-afa9ad53.tgz"

# standard settings
cfg <- setScenario(cfg, c("cc", "SSP2", "NPI", "rcp7p0"))

start_run(cfg, codeCheck = FALSE)

# rcp 8.5
source("config/default.cfg")
cfg$title <- paste0(title, "_RCP8.5")
cfg$input["cellular"] <- "rev4.140L2M_m5_h12_bb2fc39b_cellularmagpie_c200_MRI-ESM2-0-ssp585_lpjml-afa9ad53.tgz"

# standard settings
cfg <- setScenario(cfg, c("cc", "SSP2", "NPI", "rcp8p5"))

start_run(cfg, codeCheck = FALSE)

# overshoot 
source("config/default.cfg")
cfg$title <- paste0(title, "_RCP3p4-overshoot")

# standard settings
cfg <- setScenario(cfg, c("cc", "SSP2", "NPI"))
cfg$input["cellular"] <- "rev4.140L2M_m5_h12_b51723e9_cellularmagpie_c200_MRI-ESM2-0-ssp534-over_lpjml-afa9ad53.tgz"

start_run(cfg, codeCheck = FALSE)

######################
#### New Switches ####
######################

# The default cellular input data (ssp245, i.e. SSP2 with RCP4.5) is used for
# all three runs below and is reset automatically by sourcing the configuration.

# No growing period adaptation 
source("config/default.cfg")
cfg$title <- paste0(title, "_Nogsadapt")

# standard settings
cfg <- setScenario(cfg, c("cc", "SSP2", "NPI", "rcp4p5"))
cfg$gms$s14_use_gsadapt <- 0
cfg$gms$s14_gsadapt2tau <- 0

start_run(cfg, codeCheck = FALSE)


# Growing period adaptation free of charge
source("config/default.cfg")
cfg$title <- paste0(title, "_GsadaptFree")

# standard settings
cfg <- setScenario(cfg, c("cc", "SSP2", "NPI", "rcp4p5"))
cfg$gms$s14_use_gsadapt <- 1
cfg$gms$s14_gsadapt2tau <- 0

start_run(cfg, codeCheck = FALSE)


# Growing period adaptation with costs
source("config/default.cfg")
cfg$title <- paste0(title, "_GsadaptAtTauCost")

# standard settings
cfg <- setScenario(cfg, c("cc", "SSP2", "NPI", "rcp4p5"))
cfg$gms$s14_use_gsadapt <- 1
cfg$gms$s14_gsadapt2tau <- 1

start_run(cfg, codeCheck = FALSE)



#######################################
#### climate impacts in SSP3 world ####
#######################################
#### no longer needed. this is part of Franziska's bottom up tests.
# SSP3_Base
source("config/default.cfg")
cfg$title <- paste0(title, "_SSP3_Base")
cfg$input["cellular"] <- "rev4.140L2M_m5_h12_79414dfd_cellularmagpie_c200_MRI-ESM2-0-ssp245_lpjml-afa9ad53.tgz"

# standard settings
cfg <- setScenario(cfg, c("cc", "SSP2", "NPI", "rcp4p5"))
cfg <- setScenario(cfg, c("SSP3_Base"), scenario_config = "config/projects/scenario_config_impacts.csv")

start_run(cfg, codeCheck = FALSE)

# SSP3_GrowON
source("config/default.cfg")
cfg$title <- paste0(title, "_SSP3_GrowON")
cfg$input["cellular"] <- "rev4.140L2M_m5_h12_79414dfd_cellularmagpie_c200_MRI-ESM2-0-ssp245_lpjml-afa9ad53.tgz"

# standard settings
cfg <- setScenario(cfg, c("cc", "SSP2", "NPI", "rcp4p5"))
cfg <- setScenario(cfg, c("SSP3_GrowON"), scenario_config = "config/projects/scenario_config_impacts.csv")

start_run(cfg, codeCheck = FALSE)

# SSP3_IrrigON
source("config/default.cfg")
cfg$title <- paste0(title, "_SSP3_IrrigON")
cfg$input["cellular"] <- "rev4.140L2M_m5_h12_79414dfd_cellularmagpie_c200_MRI-ESM2-0-ssp245_lpjml-afa9ad53.tgz"

# standard settings
cfg <- setScenario(cfg, c("cc", "SSP2", "NPI", "rcp4p5"))
cfg <- setScenario(cfg, c("SSP3_IrrigON"), scenario_config = "config/projects/scenario_config_impacts.csv")

start_run(cfg, codeCheck = FALSE)
