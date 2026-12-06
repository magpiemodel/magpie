*** |  (C) 2008-2026 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

parameters
 i14_yields_calib(t,j,kve,w)                             Calibrated biophysical input yields (excluding technological change) (tDM per ha per yr)
 p14_pyield_LPJ_reg(t_all,i)                             Regional average input yields aggregated from clusters with initial pasture area as weights (tDM per ha per yr)
 p14_bef(j)                                              Biomass expansion factor of the cell (1)
 p14_bef_plant(j)                                        Biomass expansion factor of the plantation estate of the cell (1)
 p14_pyield_corr(t,i)                                    Regional pasture management correction for historical time steps (1)
 i14_croparea_total(t_past,w,j)                          Cellular croparea (mio. ha)
 i14_modeled_yields_hist(t_all,i,kcr)                    Biophysical input yields average over region and water supply type at the historical reference year (tDM per ha per yr)
 i14_fao_yields_hist(t,i,kcr)                            FAO yields per region at the historical reference year (tDM per ha per yr)
 i14_lambda_yields(t,i,kcr)                              Scaling factor for non-linear management calibration (1)
 i14_managementcalib(t,j,kcr,w)                          Regional management calibration factor accounting for FAO yield levels (1)
 im_growing_stock(t,j,ac,land_timber)                    Harvestable stem biomass per ha by age class (tDM per ha)
 im_growing_stock_oplant(t,j,ac)                         Harvestable stem biomass per ha of other-planted forest by age class (tDM per ha)
 im_thin_yield_secdforest(t,j,ac)                        Thinning yield of managed secondary forest by age class (tDM per ha per yr)
 im_nonstem_frac(t,j,land_timber)                        Non-stem above-ground wood per unit stem growing stock (1)
 im_nonstem_frac_oplant(t,j)                             Non-stem above-ground wood per unit stem growing stock of other-planted forest (1)
 im_thin_yield_oplant(t,j,ac)                            Thinning yield of other-planted forest by age class (tDM per ha per yr)
 im_thin_yield_plant(t,j,ac)                             Thinning yield of timber plantations by age class (tDM per ha per yr)
 pm_yields_semi_calib(j,kve,w)                           Potential yields calibrated to FAO regional levels (tDM per ha per yr)
 i14_calib_yields_hist(i,w)                              Calibrated yields average over region and crop type at the historical reference year (tDM per ha per yr)
 i14_calib_yields_ratio(i)                               Irrigated to rainfed yield ratio for calibrated yields (1)
 i14_target_ratio(i)                                     Target irrigated to rainfed ratio as upper bound (1)
 i14_modeled_yields_hist2(i,knbe14)                      Calibrated yields average over region and water supply type at the historical reference year (tDM per ha per yr)
 ;

positive variables
 vm_yld(j,kve,w)                     Yields (variable because of technical change) (tDM per ha per yr)
;

equations
 q14_yield_crop(j,kcr,w)             Crop yields (tDM per ha per yr)
 q14_yield_past(j,w)                 Pasture yields (tDM per ha per yr)
;

*#################### R SECTION START (OUTPUT DECLARATIONS) ####################
parameters
 ov_yld(t,j,kve,w,type)          Yields (variable because of technical change) (tDM per ha per yr)
 oq14_yield_crop(t,j,kcr,w,type) Crop yields (tDM per ha per yr)
 oq14_yield_past(t,j,w,type)     Pasture yields (tDM per ha per yr)
;
*##################### R SECTION END (OUTPUT DECLARATIONS) #####################
