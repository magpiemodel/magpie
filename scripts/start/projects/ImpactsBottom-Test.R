# |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
# |  authors, and contributors see CITATION.cff file. This file is part
# |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
# |  AGPL-3.0, you are granted additional permissions described in the
# |  MAgPIE License Exception, version 1.0 (see LICENSE file).
# |  Contact: magpie@pik-potsdam.de




# -----------------------------------------------------------------------
# description: Start a set of baseline scenarios for the LegumES project
# -----------------------------------------------------------------------


library(gms)


source("scripts/start_functions.R")
source("config/default.cfg")


cfg$results_folder <- "output/impacts/:title:"
cfg$output <- c("output_check", "extra/disaggregation", "rds_report") 
cfg$force_download <- TRUE
cfg$recalc_npi_ndc <- TRUE
cfg$gms$c_timesteps <- "5year"
cfg$recalibrate_landconversion_cost <- FALSE
cfg$qos <- "standby_highMem" 

cfg_base <- cfg  


scenarios <- c("SSP3_FullyAdapt","SSP3_gsadapt") 

#, "SSP3","SSP3_OpenEcon","SSP3_AgriEco","SSP3_Tech","SSP3_gsadapt", ,"SSP3_pessimistic"


# ###### Calibration run #######


#   cfg$title <- "BotImp-H16EU-T1"


#   output_folder <- paste0("output/", cfg$title)
#   if(dir.exists(output_folder)) {
#   message("Removing existing output folder: ", output_folder)
#   unlink(output_folder, recursive = TRUE)
# }




# cfg$recalibrate_landconversion_cost <- TRUE
# cfg$calib_maxiter_landconversion_cost <- 20
# cfg$best_calib_landconversion_cost <- TRUE
# cfg$calib_accuracy_landconversion_cost <- 0.01    
# cfg$gms$c_timesteps <- "calib"
# cfg$force_replace <- TRUE
# cfg$qos <- "priority"
# cfg$level_gradient_mix  <- 0.7 
# cfg <- setScenario(cfg, "SSP3", scenario_config = "config/projects/scenario_config_Adaptive.csv")


# start_run(cfg,codeCheck=FALSE)
# magpie4::submitCalibration("BotImp-H16EU-T1")




# ###############################






####### Scenarios runs ########
for(sce in scenarios){


  cfg <- cfg_base 


  cfg$title <- paste0("BottomImpacts-Paper-T3-L2M2-",sce)  


  cfg <- setScenario(cfg=cfg, scenario=sce, scenario_config = "config/projects/scenario_config_impactsII.csv")
  

  start_run(cfg = cfg, codeCheck = FALSE) 


}


############################


