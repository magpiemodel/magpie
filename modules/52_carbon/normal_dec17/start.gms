*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

*age-class carbon density start values
pc52_carbon_density_start(t_all,j,"vegc") = 0;
pc52_carbon_density_start(t_all,j,"litc") = fm_carbon_density(t_all,j,"past","litc");

* ----------------------------
* Forestry
* ----------------------------

* Plantation carbon-curve asymptote (vegc): the LPJmL natural potential (secdforest ceiling). Module 52
* preloop optionally re-levels it per climate class to an observed managed plateau (s52_plant_asymp_anchor).
i52_plant_asymptote(t_all,j) = fm_carbon_density(t_all,j,"secdforest","vegc");

*calculate vegetation age-class carbon density in current time step with chapman richards equation
* k and m over the classes outside clcl_trop where the cell has any; preloop puts the clcl_trop share on the observed curve.
i52_plant_k(j) = sum(clcl, fm_plant_clcl(j,clcl) * f52_growth_par(clcl,"k","plantations"));
i52_plant_m(j) = sum(clcl, fm_plant_clcl(j,clcl) * f52_growth_par(clcl,"m","plantations"));
i52_plant_k(j)$(sum(clcl$(not clcl_trop(clcl)), fm_plant_clcl(j,clcl)) > 0) =
  sum(clcl$(not clcl_trop(clcl)), fm_plant_clcl(j,clcl) * f52_growth_par(clcl,"k","plantations")) / sum(clcl$(not clcl_trop(clcl)), fm_plant_clcl(j,clcl));
i52_plant_m(j)$(sum(clcl$(not clcl_trop(clcl)), fm_plant_clcl(j,clcl)) > 0) =
  sum(clcl$(not clcl_trop(clcl)), fm_plant_clcl(j,clcl) * f52_growth_par(clcl,"m","plantations")) / sum(clcl$(not clcl_trop(clcl)), fm_plant_clcl(j,clcl));
pm_carbon_density_plantation_ac(t_all,j,ac,"vegc") = m_growth_vegc(pc52_carbon_density_start(t_all,j,"vegc"),i52_plant_asymptote(t_all,j),i52_plant_k(j),i52_plant_m(j),(ord(ac)-1));

*calculate litter carbon density based on linear growth funktion: carbon_density(ac) = intercept + slope*ac (20 year time horizon taken from IPCC)
pm_carbon_density_plantation_ac(t_all,j,ac,"litc") = m_growth_litc_soilc(pc52_carbon_density_start(t_all,j,"litc"),fm_carbon_density(t_all,j,"secdforest","litc"),(ord(ac)-1));

* -----------------------------
* Natveg
* -----------------------------

*** Secondary forest
*calculate vegetation age-class carbon density in current time step with chapman richards equation
*** k is pre-scaled in input.gms (s52_natveg_growth_scalar, f52_natveg_rate) for every curve built from "natveg".
*** Carbon only: pm_lambda_nrf (preloop) is calibrated on this curve.
pm_carbon_density_secdforest_ac(t_all,j,ac,"vegc") = m_growth_vegc(pc52_carbon_density_start(t_all,j,"vegc"),fm_carbon_density(t_all,j,"secdforest","vegc"),sum(clcl,pm_climate_class(j,clcl)*f52_growth_par(clcl,"k","natveg")),sum(clcl,pm_climate_class(j,clcl)*f52_growth_par(clcl,"m","natveg")),(ord(ac)-1));

*calculate litter carbon density based on linear growth funktion: carbon_density(ac) = intercept + slope*ac (20 year time horizon taken from IPCC)
pm_carbon_density_secdforest_ac(t_all,j,ac,"litc") = m_growth_litc_soilc(pc52_carbon_density_start(t_all,j,"litc"),fm_carbon_density(t_all,j,"secdforest","litc"),(ord(ac)-1));

*** Other planted forest (FRA "other planted"): its own growth parameters on the secondary-forest asymptote; its wood multiplier is pm_lambda_opl.
pm_carbon_density_other_planted_ac(t_all,j,ac,"vegc") = m_growth_vegc(pc52_carbon_density_start(t_all,j,"vegc"),fm_carbon_density(t_all,j,"secdforest","vegc"),sum(clcl,pm_climate_class(j,clcl)*f52_growth_par(clcl,"k","other_planted")),sum(clcl,pm_climate_class(j,clcl)*f52_growth_par(clcl,"m","other_planted")),(ord(ac)-1));
pm_carbon_density_other_planted_ac(t_all,j,ac,"litc") = m_growth_litc_soilc(pc52_carbon_density_start(t_all,j,"litc"),fm_carbon_density(t_all,j,"secdforest","litc"),(ord(ac)-1));

*** Thinning: from the minimum age a managed stand yields s52_thin_share of the curve increment per year, on the cell's
*** share of thinned classes (arid and polar never); secondary forest is managed in the share f52_managed_share, other
*** planted forest throughout; afforestation and young forest on other land stay unthinned.
pm_thin_min_ac(j) = round(sum(clcl, pm_climate_class(j,clcl) * f52_thin_min_age(clcl)) / sum(clcl, pm_climate_class(j,clcl)) / 5);
*** Classes whose minimum age is the oldest age class (arid and polar: never thinned) stay out of the mean.
p52_thin_cl_shr(j) = sum(clcl$(f52_thin_min_age(clcl) < 5 * (card(ac) - 2)), pm_climate_class(j,clcl));
pm_thin_min_ac(j)$(p52_thin_cl_shr(j) > 0) = round(sum(clcl$(f52_thin_min_age(clcl) < 5 * (card(ac) - 2)), pm_climate_class(j,clcl) * f52_thin_min_age(clcl)) / p52_thin_cl_shr(j) / 5);
pm_managed_shr(j) = sum(cell(i,j), f52_managed_share(i));
p52_thin_shr(j) = 0;
p52_thin_shr(j)$(sum(clcl, pm_climate_class(j,clcl)) > 0) = p52_thin_cl_shr(j) / sum(clcl, pm_climate_class(j,clcl));
pm_thin_yield_secdforest(t_all,j,ac) = 0;
pm_thin_yield_secdforest(t_all,j,ac)$(ac.off >= pm_thin_min_ac(j) AND ord(ac) < card(ac)) =
  s52_thin_share * (pm_carbon_density_secdforest_ac(t_all,j,ac+1,"vegc") - pm_carbon_density_secdforest_ac(t_all,j,ac,"vegc")) / 5;
pm_thin_yield_oplant(t_all,j,ac) = 0;
pm_thin_yield_oplant(t_all,j,ac)$(ac.off >= pm_thin_min_ac(j) AND ord(ac) < card(ac)) =
  s52_thin_share * (pm_carbon_density_other_planted_ac(t_all,j,ac+1,"vegc") - pm_carbon_density_other_planted_ac(t_all,j,ac,"vegc")) / 5;
*** Where an inventory increment is given (f52_incr_rel), a managed stand yields that rate times its density minus the
*** curve's net growth (gross production of a thinned stand; the stand keeps the curve density).
p52_incr_rel(j,ac) = sum(cell(i,j), f52_incr_rel(i,ac));
pm_incr_on(j) = 0;
pm_incr_on(j)$(sum(ac, p52_incr_rel(j,ac)) > 0) = 1;
pm_thin_yield_secdforest(t_all,j,ac)$(s52_thin_share > 0 AND pm_incr_on(j) AND ac.off >= pm_thin_min_ac(j)) =
  max(0, p52_incr_rel(j,ac) * pm_carbon_density_secdforest_ac(t_all,j,ac,"vegc") - (pm_carbon_density_secdforest_ac(t_all,j,ac+1,"vegc") - pm_carbon_density_secdforest_ac(t_all,j,ac,"vegc"))$(ord(ac) < card(ac)) / 5);
pm_thin_yield_oplant(t_all,j,ac)$(s52_thin_share > 0 AND pm_incr_on(j) AND ac.off >= pm_thin_min_ac(j)) =
  max(0, p52_incr_rel(j,ac) * pm_carbon_density_other_planted_ac(t_all,j,ac,"vegc") - (pm_carbon_density_other_planted_ac(t_all,j,ac+1,"vegc") - pm_carbon_density_other_planted_ac(t_all,j,ac,"vegc"))$(ord(ac) < card(ac)) / 5);
pm_thin_yield_secdforest(t_all,j,ac) = pm_thin_yield_secdforest(t_all,j,ac) * p52_thin_shr(j);
pm_thin_yield_oplant(t_all,j,ac) = pm_thin_yield_oplant(t_all,j,ac) * p52_thin_shr(j);
p52_mnet_shr(j) = s52_managed_net * sum(clcl_mnet52, pm_climate_class(j,clcl_mnet52));
*** Frame of the curve: the thinned stand where an inventory increment is given or in clcl_mnet52 (observed biomass at or
*** above the LPJmL asymptote); in the tropical share the unmanaged ceiling (observed biomass below it), lowered by the removals.
p52_lower_shr(j) = (1 - pm_incr_on(j)) * max(0, p52_thin_shr(j) - p52_mnet_shr(j));
pm_thin_frame(j) = 1;
pm_thin_frame(j)$(p52_thin_shr(j) > 0) = 1 - p52_lower_shr(j) / p52_thin_shr(j);
pm_carbon_density_secdforest_eff(t_all,j,ac,ag_pools) = pm_carbon_density_secdforest_ac(t_all,j,ac,ag_pools);
pm_carbon_density_secdforest_eff(t_all,j,ac,"vegc")$(ac.off >= pm_thin_min_ac(j)) = pm_carbon_density_secdforest_ac(t_all,j,ac,"vegc")
  - p52_lower_shr(j) * pm_managed_shr(j) * s52_thin_share * (pm_carbon_density_secdforest_ac(t_all,j,ac,"vegc") - sum(ac2$(ac2.off = pm_thin_min_ac(j)), pm_carbon_density_secdforest_ac(t_all,j,ac2,"vegc")));
p52_opl_removed(t_all,j,ac) = 0;
p52_opl_removed(t_all,j,ac)$(ac.off >= pm_thin_min_ac(j)) =
  p52_lower_shr(j) * s52_thin_share * (pm_carbon_density_other_planted_ac(t_all,j,ac,"vegc") - sum(ac2$(ac2.off = pm_thin_min_ac(j)), pm_carbon_density_other_planted_ac(t_all,j,ac2,"vegc")));
pm_opl_unthinned_ratio(t_all,j,ac) = 1;
pm_opl_unthinned_ratio(t_all,j,ac)$(pm_carbon_density_other_planted_ac(t_all,j,ac,"vegc") - p52_opl_removed(t_all,j,ac) > 0) =
  pm_carbon_density_other_planted_ac(t_all,j,ac,"vegc") / (pm_carbon_density_other_planted_ac(t_all,j,ac,"vegc") - p52_opl_removed(t_all,j,ac));
pm_carbon_density_other_planted_ac(t_all,j,ac,"vegc") = pm_carbon_density_other_planted_ac(t_all,j,ac,"vegc") - p52_opl_removed(t_all,j,ac);

*** Sawlog floor (module 73): a natural or other planted stand yields its Koeppen sawlog fraction from the sawlog age on,
*** rising linearly from zero at half that age; plantations yield the fraction of their class; thinning wood a fixed share.
p52_sawlog_age_ac(j) = round(sum(clcl, pm_climate_class(j,clcl) * f52_sawlog(clcl,"age_full")) / sum(clcl, pm_climate_class(j,clcl)) / 5);
pm_sawlog_frac(j,ac) = sum(clcl, pm_climate_class(j,clcl) * f52_sawlog(clcl,"frac_natural")) / sum(clcl, pm_climate_class(j,clcl))
  * min(1, max(0, (ac.off - p52_sawlog_age_ac(j) / 2) / max(1, p52_sawlog_age_ac(j) / 2)));
pm_sawlog_frac_plant(j) = sum(clcl, fm_plant_clcl(j,clcl) * f52_sawlog(clcl,"frac_plant")) / sum(clcl, fm_plant_clcl(j,clcl));
pm_sawlog_frac_thin = s52_sawlog_frac_thin;

* Fallback value; overwritten by climate-zone-specific values in preloop
im_vol_conv(i) = 0.5;

*** Other land
*calculate vegetation age-class carbon density in current time step with chapman richards equation
*** Uses the "natveg" rate, pre-scaled by s52_natveg_growth_scalar (input.gms), so regrowth stays consistent
*** with secondary forest. Other land is not FRA-calibrated, so its wood follows this carbon curve directly.
pm_carbon_density_other_ac(t_all,j,ac,"vegc") = m_growth_vegc(pc52_carbon_density_start(t_all,j,"vegc"),fm_carbon_density(t_all,j,"other","vegc"),sum(clcl,pm_climate_class(j,clcl)*f52_growth_par(clcl,"k","natveg")),sum(clcl,pm_climate_class(j,clcl)*f52_growth_par(clcl,"m","natveg")),(ord(ac)-1));

*calculate litter carbon density based on linear growth funktion: carbon_density(ac) = intercept + slope*ac (20 year time horizon taken from IPCC)
pm_carbon_density_other_ac(t_all,j,ac,"litc") = m_growth_litc_soilc(pc52_carbon_density_start(t_all,j,"litc"),fm_carbon_density(t_all,j,"other","litc"),(ord(ac)-1));
