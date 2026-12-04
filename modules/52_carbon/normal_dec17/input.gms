*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

$setglobal c52_carbon_scenario  cc
*   options:  cc        (climate change)
*             nocc      (no climate change)
*             nocc_hist (no climate change after year defined by sm_fix_cc)

$setglobal c52_land_carbon_sink_rcp  RCPBU
*   options:  RCP19, RCP26, RCP34, RCP45, RCP60, RCPBU

table fm_carbon_density(t_all,j,land,c_pools) LPJmL carbon density for land and carbon pools (tC per ha)
$ondelim
$include "./modules/52_carbon/input/lpj_carbon_stocks.cs3"
$offdelim
;

$if "%c52_carbon_scenario%" == "nocc" fm_carbon_density(t_all,j,land,c_pools) = fm_carbon_density("y1995",j,land,c_pools);
$if "%c52_carbon_scenario%" == "nocc_hist" fm_carbon_density(t_all,j,land,c_pools)$(m_year(t_all) > sm_fix_cc) = fm_carbon_density(t_all,j,land,c_pools)$(m_year(t_all) = sm_fix_cc);
m_fillmissingyears(fm_carbon_density,"j,land,c_pools");

* Where no forest carbon density is reported, because the potential
* forest area is zero, use the carbon density of other land instead.
* This affects areas, where the land use intialisation reports some
* forest, although the forest potential is zero. Forest expansion in
* these cells is constrained by f35_pot_forest_area.
fm_carbon_density(t_all,j,land_forest,c_pools)$(fm_carbon_density(t_all,j,land_forest,c_pools) = 0) = fm_carbon_density(t_all,j,"other",c_pools);

* Fix urban area soilc to natural land soilc as long as preprocessed
* fm_carbon_density does not provide meaningful numbers for urban.
fm_carbon_density(t_all,j,"urban","soilc") = fm_carbon_density(t_all,j,"other","soilc")

$setglobal c52_growth_par_source  refit
* options: refit (default), braakhekke

parameter f52_growth_par(clcl,chap_par,forest_type) Parameters for chapman-richards equation (1)
/
$ondelim
$ifthen "%c52_growth_par_source%" == "braakhekke"
$include "./modules/52_carbon/input/f52_growth_par.csv"
$else
$include "./modules/52_carbon/input/f52_growth_par_3curve_v2.csv"
$endif
$offdelim
/
;

* legacy Braakhekke curves carry no other_planted type -> fall back to naturally regenerating forest
$ifthen "%c52_growth_par_source%" == "braakhekke"
f52_growth_par(clcl,chap_par,"other_planted") = f52_growth_par(clcl,chap_par,"natveg");
$endif

scalars
  s52_growingstock_calib   Switch for growing-stock wood-multiplier (lambda) calibration to FRA - natural forest and plantations 1=on 0=off (1) / 1 /
  s52_gs_niche_floor       Niche floor on mature secdforest veg carbon for the WOOD conversion only - lifts arid divide-by-near-zero cells 0=off (tC per ha) / 15 /
  s52_plant_asymp_anchor   Mode of the maximum plantation stand carbon per climate class 0 to 3 (1) / 3 /
  s52_natveg_growth_scalar Global multiplier on the natural-regrowth rate k (1) / 1 /
  s52_lambda_bef_cap       Cap wood multiplier lambda at the biomass expansion factor - lambda greater than BEF implies harvested stemwood exceeding aboveground biomass 1=on 0=off (1) / 1 /
  s52_lift_max             Upper bound of the carbon lift of planted pools where the observed stem volume exceeds the BEF bound - 1 = no lift (1) / 3 /
  s52_fit_measured_shr     Minimum share of the area of a planted pool with a measured FRA growing-stock series for the fit of its initial estate - above 1 = no fit (1) / 0.5 /
  s52_managed_net          Secondary-forest curve in clcl_mnet52 read as the net stock of thinned stands 1=on 0=off (1) / 1 /
  s52_thin_share           Share of the stand increment removed by thinning in managed stands from the minimum thinning age on 0=off (1) / 0.5 /
  s52_sawlog_frac_thin     Sawlog fraction of thinning wood (1) / 0.25 /
;

parameter f52_natveg_rate(clcl) Factor on the natural-regrowth rate k on top of s52_natveg_growth_scalar (1)
/
$ondelim
$include "./modules/52_carbon/input/f52_natveg_rate.cs4"
$offdelim
/
;

f52_growth_par(clcl,"k","natveg")        = s52_natveg_growth_scalar * f52_natveg_rate(clcl) * f52_growth_par(clcl,"k","natveg");
f52_growth_par(clcl,"k","other_planted") = s52_natveg_growth_scalar * f52_natveg_rate(clcl) * f52_growth_par(clcl,"k","other_planted");

parameter f52_plant_asymp_agc(clcl) Managed-plantation aboveground-C asymptote target - Bukoski 2022 (tC per ha)
/
$ondelim
$include "./modules/52_carbon/input/f52_plant_asymp_agc.cs4"
$offdelim
/
;

table f52_fra_gs(t_all,i,fra52) FRA growing stock by forest category in the base year and the FRA years to 2020 (m3 per ha)
$ondelim
$include "./modules/52_carbon/input/f52_fra_gs.cs3"
$offdelim
;

table f52_fra_measured(i,fra52) Share of the area of a planted category in countries with a measured FRA growing-stock series (1)
$ondelim
$include "./modules/52_carbon/input/f52_fra_measured.cs3"
$offdelim
;

parameter f52_plant_yield(clcl) Plantation stand growing stock at the rotation from FAO 2006 Table 6a - 0 keeps the regional FRA multiplier (m3 per ha)
/
$ondelim
$include "./modules/52_carbon/input/f52_plant_yield.cs4"
$offdelim
/;

table f52_plant_yield_reg(i,clcl) Plantation stand growing stock at the rotation from national statistics - 0 keeps the class value (m3 per ha)
$ondelim
$include "./modules/52_carbon/input/f52_plant_yield_reg.cs3"
$offdelim
;

parameter f52_managed_share(i) Share of the secondary forest under management that can be thinned (1)
/
$ondelim
$include "./modules/52_carbon/input/f52_managed_share.cs4"
$offdelim
/
;

parameter f52_thin_min_age(clcl) Age from which managed stands are thinned by Koeppen biome (yr)
/
$ondelim
$include "./modules/52_carbon/input/f52_thin_min_age.cs4"
$offdelim
/
;

table f52_incr_rel(i,ac) Relative net increment of managed stands by age class from forest inventories (1 per yr)
$ondelim
$include "./modules/52_carbon/input/f52_incr_rel.cs3"
$offdelim
;

table f52_sawlog(clcl,sawlog52) Sawlog fractions of natural and plantation harvest (1) and age of the full natural fraction (yr) by Koeppen class
$ondelim
$include "./modules/52_carbon/input/f52_sawlog.cs3"
$offdelim
;

parameter f52_volumetric_conversion(clcl) Basic wood density by climate class (tDM per m3)
/
$ondelim
$include "./modules/52_carbon/input/f52_volumetric_conversion.csv"
$offdelim
/
;

* Note: Land carbon sink adjustment factors from Grassi et al 2021 (DOI 10.1038/s41558-021-01033-6)
* are needed in the post-processing in https://github.com/pik-piam/magpie4/blob/master/R/reportEmissions.R
* To facilitate the choice of the corresponding RCP, the adjustment factors are read-in here and
* stored in i52_land_carbon_sink for use in the R post-processing.
* Land carbon sink adjustment factors are NOT used within MAgPIE.
$onEmpty
table f52_land_carbon_sink(t_all,i,rcp52) Land carbon sink adjustment factors from Grassi et al 2021 (GtCO2 per year)
$ondelim
$if exist "./modules/52_carbon/input/f52_land_carbon_sink_adjust_grassi.cs3" $include "./modules/52_carbon/input/f52_land_carbon_sink_adjust_grassi.cs3"
$offdelim
;
$offEmpty

$ifthen "%c52_land_carbon_sink_rcp%" == "nocc"
  i52_land_carbon_sink(t_all,i) = f52_land_carbon_sink("y1995",i,"RCPBU");
$elseif "%c52_land_carbon_sink_rcp%" == "nocc_hist"
  i52_land_carbon_sink(t_all,i) = f52_land_carbon_sink(t_all,i,"RCPBU");
  i52_land_carbon_sink(t_all,i)$(m_year(t_all) > sm_fix_cc) = f52_land_carbon_sink(t_all,i,"RCPBU")$(m_year(t_all) = sm_fix_cc);
$else
  i52_land_carbon_sink(t_all,i) = f52_land_carbon_sink(t_all,i,"%c52_land_carbon_sink_rcp%");
  i52_land_carbon_sink(t_all,i)$(m_year(t_all) <= sm_fix_cc) = f52_land_carbon_sink(t_all,i,"RCPBU")$(m_year(t_all) <= sm_fix_cc);
$endif
