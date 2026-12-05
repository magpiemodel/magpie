*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

parameters
 pm_carbon_density_secdforest_ac(t_all,j,ac,ag_pools)            Vegetation secondary forest carbon density for age classes and carbon pools (tC per ha)
 pm_carbon_density_other_planted_ac(t_all,j,ac,ag_pools)        Vegetation other-planted forest carbon density on the thinned trajectory (tC per ha)
 p52_mnet_shr(j)                                                Climate share of the cell in clcl_mnet52 (1)
 pm_carbon_density_secdforest_eff(t_all,j,ac,ag_pools)         Landscape carbon density of secondary forest - managed share on the thinned trajectory (tC per ha)
 pm_thin_yield_secdforest(t_all,j,ac)                           Thinning yield per ha of managed secondary forest by age class (tC per ha per yr)
 pm_thin_yield_oplant(t_all,j,ac)                               Thinning yield per ha of other planted forest by age class (tC per ha per yr)
 pm_managed_shr(j)                                              Share of the secondary forest under management (1)
 pm_sawlog_frac(j,ac)                                           Sawlog fraction of clear-cut wood from natural and other planted stands by age class (1)
 pm_sawlog_frac_plant(j)                                        Sawlog fraction of the plantation harvest (1)
 pm_sawlog_frac_thin                                            Sawlog fraction of thinning wood (1)
 pm_thin_min_ac(j)                                              Minimum thinning age in age classes (1)
 p52_thin_cl_shr(j)                                             Share of Koeppen classes in which stands reach their minimum thinning age (1)
 p52_incr_rel(j,ac)                                             Relative net increment of managed stands from inventories (1 per yr)
 pm_incr_on(j)                                                  Flag for a region with an inventory increment (1)
 p52_sawlog_age_ac(j)                                           Age of the full sawlog fraction in age classes (1)
 pm_carbon_density_other_ac(t_all,j,ac,ag_pools)                Vegetation other land carbon density for age classes and carbon pools (tC per ha)
 pm_carbon_density_plantation_ac(t_all,j,ac,ag_pools)            Vegetation plantation carbon density for age classes and carbon pools (tC per ha)
 pc52_carbon_density_start(t_all,j,ag_pools)  Vegetation carbon density for new land in other land pool (tC per ha)
 i52_land_carbon_sink(t_all,i)        Land carbon sink adjustment factors from Grassi et al 2021 (GtCO2 per year)
 im_vol_conv(i)                       Regional basic wood density (tDM per m3)
 i52_bef_avg(i)                       Regional average biomass expansion factor (1)
 i52_bef_pla(i)                       Regional biomass expansion factor of the initial plantation estate (1)
 i52_gs_curve_nrf(i)                  Growing stock the carbon curve implies for natural forest (age-area-weighted) - reference the FRA wood multiplier calibrates against (m3 per ha)
 i52_land_nrf(j,ac)                   Initial natural forest by age class - secdforest (module 35) plus primforest in acx (mio. ha)
 i52_gs_curve_pla_cell(j)                     Plantation carbon curve averaged over the initial estate per cell (tC per ha)
 i52_gs_curve_pla(i)                  Growing stock the carbon curve implies for plantations (at the rotation age) - reference the FRA wood multiplier calibrates against (m3 per ha)
 i52_lambda_pla_reg(i)                Regional plantation multiplier calibrated to the FRA growing stock (1)
 i52_gs_rot_pla_cell(j)               Plantation stand growing stock at the rotation from the carbon curve with multiplier 1 (m3 per ha)
 i52_gs_rot_pla(clcl)                 Plantation stand growing stock at the rotation per climate class - plantation-area weighted (m3 per ha)
 i52_lambda_pla_clcl(clcl)            Plantation multiplier per climate class from the FAO 2006 stand yield (1)
 i52_gs_curve_opl(i)                  Growing stock the carbon curve implies for other planted forest (initial estate mean) - reference the FRA wood multiplier calibrates against (m3 per ha)
 i52_land_opl(j,ac)                   Initial other planted forest aged by one class - reference weight (mio. ha)
 i52_land_pla(j,ac)                   Initial plantation estate aged by one class - reference weight (mio. ha)
 pm_lambda_nrf(i)                     Wood-only FRA growing-stock multiplier for natural forest (1)
 pm_lambda_pla(j)                     Wood-only growing-stock multiplier for plantations - FAO 2006 stand yield per climate class else the regional FRA multiplier (1)
 pm_lambda_opl(i)                     Wood-only FRA growing-stock multiplier for other planted forest (1)
 i52_plant_asymptote(t_all,j)         Plantation carbon-curve vegc asymptote (tC per ha)- LPJmL-natural
 pm_gs_niche_fac(j)                   Per-cell wood-only vegc niche-floor factor for arid low-asymptote forest cells (1)
 p52_plant_asymp_agc_eff(clcl)        Effective plantation AGC asymptote target after anchor-mode masking (tC per ha)
 p52_lpjml_asymp_agc(clcl)            Plantation-area-weighted mean LPJmL AGC asymptote per climate class (tC per ha)
 p52_plant_asymp_factor(clcl)         Per-class plantation carbon-asymptote re-levelling factor - observed plateau over LPJmL (1)
 p52_plant_rot_frac(t_all,j)          Plantation stand carbon at the rotation age over the LPJmL potential (1)
 i52_plant_k(j)                       Plantation growth rate of the cell over the classes on the LPJmL-levelled curve (1)
 i52_plant_m(j)                       Plantation curve shape of the cell over the classes on the LPJmL-levelled curve (1)
 i52_plant_obs_shr(j)                 Share of the plantation estate of a cell in classes on the observed curve (1)
 p52_plant_curve_obs(t_all,j,ac)      Plantation vegc on the observed Bukoski 2022 curve (tC per ha)
 i52_plant_obs_par(j,obs_par52)       Plateau and k and m of the observed plantation curve of the cell (tC per ha for the plateau else 1)
 i52_plant_yield_rc(i,clcl)           Plantation stand yield at the rotation per region and class - national statistics or the fit of the initial estate (m3 per ha)
 i52_gs_rot_pla_rc(i,clcl)            Plantation stand growing stock at the rotation per region and class - plantation-area weighted (m3 per ha)
 i52_lambda_pla_rc(i,clcl)            Plantation multiplier per region and climate class (1)
 i52_lift_pla_rc(i,clcl)              Carbon lift of the plantation curve per region and climate class where the regional stand yield exceeds the BEF bound (1)
 i52_lift_pla(j)                      Carbon lift of the plantation curve of the cell (1)
 i52_lift_opl(i)                      Carbon lift of the other planted curve where the fitted multiplier exceeds the BEF bound (1)
 i52_bef_cap(clcl)                    Upper bound of the plantation multiplier per climate class (1)
 i52_fit_unit(pool52,t,j,ac)          Stand growing stock of a planted pool from its carbon curve with multiplier 1 (m3 per ha)
 i52_fit_rot(pool52,j)                Harvest age of a planted pool in the cell in age classes (1)
 i52_fit_area(pool52,j)               Initial area of a planted pool in the cell (mio. ha)
 i52_fit_fra(pool52,t,i)              FRA growing stock of a planted pool with the base-year target in the first step (m3 per ha)
 i52_fit_cutvol(pool52,i)             Stem volume cut per ha of estate - 0 cuts all stands at the harvest age (m3 per ha per yr)
 i52_fit_reg(pool52,i)                Regions with a fitted initial estate of the pool (1)
 i52_fit_rate(rate52)                 Candidate age rates of the initial estate (1 per yr)
 i52_fit_share(pool52,rate52,j,ac)    Age shares of the initial estate per candidate age rate (1)
 p52_fit_land(pool52,j,ac)            Estate in the cohort calculation of the fit (mio. ha)
 p52_fit_prev(pool52,j,ac)            Estate before aging in the cohort calculation of the fit (mio. ha)
 p52_fit_tot(pool52,j)                Area of the cell after the cut in the cohort calculation of the fit (mio. ha)
 p52_fit_target(pool52,j)             Area of the cell the estate is held on (mio. ha)
 p52_fit_lo(pool52,i)                 Lower end of the multiplier bracket in the fit (1)
 p52_fit_hi(pool52,i)                 Upper end of the multiplier bracket in the fit (1)
 p52_fit_lam(pool52,i)                Trial multiplier in the fit (1)
 p52_fit_eff(pool52,j)                Wood per unit of curve stock at the trial multiplier - multiplier times carbon lift (1)
 p52_fit_avail(pool52,i)              Stem volume at or above the harvest age in the cohort calculation of the fit (mio. m3)
 p52_fit_cut(pool52,i)                Share of the area at or above the harvest age that is cut (1)
 p52_fit_gs(pool52,t,i)               Growing stock of the estate in the cohort calculation of the fit (m3 per ha)
 p52_fit_rms(pool52,i,rate52)         Relative rms deviation from the FRA series per candidate age rate (1)
 p52_fit_rmsmin(pool52,i)             Smallest relative rms deviation from the FRA series over the candidate age rates (1)
 p52_fit_lambda(pool52,i,rate52)      Multiplier per candidate age rate (1)
 i52_fit_best(pool52,i)               Position of the candidate age rate with the smallest deviation (1)
 i52_fit_lambda(pool52,i)             Multiplier of the regions with a fitted initial estate (1)
 pm_plant_ageshare(j,ac)              Fitted age shares of the initial plantation estate - zero where not fitted (1)
 pm_oplant_ageshare(j,ac)             Fitted age shares of the initial other planted estate - zero where not fitted (1)

;

scalars
 s52_fit_shift                        Age classes per time step in the cohort calculation of the fit (1)
 s52_fit_end                          Last year of the FRA growing-stock series of the planted pools (yr)
;

equations
  q52_emis_co2_actual(i,emis_oneoff)                  Calculation of annual CO2 emissions (Tg per yr)
;

*#################### R SECTION START (OUTPUT DECLARATIONS) ####################
parameters
 oq52_emis_co2_actual(t,i,emis_oneoff,type) Calculation of annual CO2 emissions (Tg per yr)
;
*##################### R SECTION END (OUTPUT DECLARATIONS) #####################
