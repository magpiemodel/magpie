*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

* ----------------------------------------------------
* Shift ageclasses due to shifting agriculture fires
* ----------------------------------------------------

* first calculate damages
if(s35_forest_damage=1,
  p35_disturbance_loss_secdf(t,j,ac_sub) = pc35_secdforest(j,ac_sub) * sum(cell(i,j),f35_forest_lost_share(i,"shifting_agriculture"))*m_timestep_length_forestry;
  p35_disturbance_loss_primf(t,j) = pcm_land(j,"primforest") * sum(cell(i,j),f35_forest_lost_share(i,"shifting_agriculture"))*m_timestep_length_forestry;
  );

* shifting cultivation is faded out
if(s35_forest_damage=2,
  p35_disturbance_loss_secdf(t,j,ac_sub) = pc35_secdforest(j,ac_sub) * sum(cell(i,j),f35_forest_lost_share(i,"shifting_agriculture"))*m_timestep_length_forestry*(1 - p35_damage_fader(t));
  p35_disturbance_loss_primf(t,j) = pcm_land(j,"primforest") * sum(cell(i,j),f35_forest_lost_share(i,"shifting_agriculture"))*m_timestep_length_forestry*(1 - p35_damage_fader(t));
  );

if(s35_forest_damage=3,
  p35_disturbance_loss_secdf(t,j,ac_sub) = pc35_secdforest(j,ac_sub) * sum((cell(i,j),combined_loss),f35_forest_lost_share(i,combined_loss))*m_timestep_length_forestry;
  p35_disturbance_loss_primf(t,j) = pcm_land(j,"primforest") * sum((cell(i,j),combined_loss),f35_forest_lost_share(i,combined_loss))*m_timestep_length_forestry;
  );

* generic disturbance scenarios
if(s35_forest_damage=4,
  p35_disturbance_loss_secdf(t,j,ac_sub) = pc35_secdforest(j,ac_sub) * f35_forest_shock(t,"%c35_shock_scenario%") * m_timestep_length;
  p35_disturbance_loss_primf(t,j) = pcm_land(j,"primforest") * f35_forest_shock(t,"%c35_shock_scenario%") * m_timestep_length;
  );

* Distribution of damages correctly
pc35_secdforest(j,ac_est) = pc35_secdforest(j,ac_est) + sum(ac_sub,p35_disturbance_loss_secdf(t,j,ac_sub))/card(ac_est2) + p35_disturbance_loss_primf(t,j)/card(ac_est2);

pc35_secdforest(j,ac_sub) = pc35_secdforest(j,ac_sub) - p35_disturbance_loss_secdf(t,j,ac_sub);
pcm_land(j,"primforest") = pcm_land(j,"primforest") - p35_disturbance_loss_primf(t,j);
vm_land.l(j,"primforest") = pcm_land(j,"primforest");


* -------------------------------------------------
* Calculate area of secondary forest recovery
* -------------------------------------------------

*** Calculate the upper boundary for secondary forest recovery
pc35_max_forest_recovery(j) = pm_max_forest_est(t,j) - sum(ac, pc35_land_other(j,"youngsecdf",ac));

*** Distribute forestry abandonement
* Abandoned forestry is directly shifted into p35_forest_recovery_area(t,j,ac_est) because it is
* assumed that forestry was located in areas suitable to grow forests.
p35_forest_recovery_area(t,j,ac_est) = vm_lu_transitions.l(j,"forestry","other")/card(ac_est2);
p35_forest_recovery_area(t,j,ac_est)$(sum(ac_est2, p35_forest_recovery_area(t,j,ac_est2)) > pc35_max_forest_recovery(j)) = pc35_max_forest_recovery(j)/card(ac_est2);

* The proportion of secondary forest recovery in total natveg
* recovery is derived from the remaining forest recovery area
pc35_forest_recovery_shr(j) = 0;
pc35_forest_recovery_shr(j)$((sum(land_ag, pcm_land(j,land_ag))+pcm_land(j,"urban")) > 0) = 
             (pc35_max_forest_recovery(j) - sum(ac_est, p35_forest_recovery_area(t,j,ac_est)))
            / (sum(land_ag, pcm_land(j,land_ag))+pcm_land(j,"urban"));
pc35_forest_recovery_shr(j)$(pc35_forest_recovery_shr(j) < 1e-6) = 0;
pc35_forest_recovery_shr(j)$(pc35_forest_recovery_shr(j) > 1) = 1;
* Abandoned land pc35_land_other(j,"othernat",ac_est) that has not yet been allocated to
* p35_forest_recovery_area(t,j,ac_est) is then distributed proportionally using the forest recovery share.
p35_forest_recovery_area(t,j,ac_est) = p35_forest_recovery_area(t,j,ac_est)
                                     + (pc35_land_other(j,"othernat",ac_est) - p35_forest_recovery_area(t,j,ac_est))
                                     * pc35_forest_recovery_shr(j);
p35_forest_recovery_area(t,j,ac_est)$(sum(ac_est2, p35_forest_recovery_area(t,j,ac_est2)) > pc35_max_forest_recovery(j)) = pc35_max_forest_recovery(j)/card(ac_est2);
p35_forest_recovery_area(t,j,ac_est)$(p35_forest_recovery_area(t,j,ac_est) > pc35_land_other(j,"othernat",ac_est)) = pc35_land_other(j,"othernat",ac_est);
p35_forest_recovery_area(t,j,ac_est)$(p35_forest_recovery_area(t,j,ac_est) < 1e-6) = 0;
pc35_land_other(j,"othernat",ac_est) = pc35_land_other(j,"othernat",ac_est) - p35_forest_recovery_area(t,j,ac_est);
pc35_land_other(j,"youngsecdf",ac_est) = pc35_land_other(j,"youngsecdf",ac_est) + p35_forest_recovery_area(t,j,ac_est);

* ------------------------------------------------
* Natural vegetation growth (age-class shift)
* ------------------------------------------------

* Regrowth of natural vegetation (natural succession) is modelled by shifting age-classes according to time step length.
s35_shift = m_timestep_length_forestry/5;
* example: ac10 in t = ac5 (ac10-1) in t-1 for a 5 yr time step (s35_shift = 1)
    p35_land_other(t,j,othertype35,ac)$(ord(ac) > s35_shift) = pc35_land_other(j,othertype35,ac-s35_shift);
* account for cases at the end of the age class set (s35_shift > 1) which are not shifted by the above calculation
    p35_land_other(t,j,othertype35,"acx") = p35_land_other(t,j,othertype35,"acx")
                  + sum(ac$(ord(ac) > card(ac)-s35_shift), pc35_land_other(j,othertype35,ac));

* Usual shift
* example: ac10 in t = ac5 (ac10-1) in t-1 for a 5 yr time step (s35_shift = 1)
    p35_secdforest(t,j,ac)$(ord(ac) > s35_shift) = pc35_secdforest(j,ac-s35_shift);
* account for cases at the end of the age class set (s35_shift > 1) which are not shifted by the above calculation
    p35_secdforest(t,j,"acx") = p35_secdforest(t,j,"acx")
                  + sum(ac$(ord(ac) > card(ac)-s35_shift), pc35_secdforest(j,ac));
* the stocking degree moves with the area; acx merges by area
    p35_stocking(t,j,ac) = 1;
    p35_stocking(t,j,ac)$(ord(ac) > s35_shift) = pc35_stocking(j,ac-s35_shift);
    p35_stocking(t,j,"acx")$(p35_secdforest(t,j,"acx") > 0) =
      sum(ac$(ord(ac) >= card(ac)-s35_shift), pc35_secdforest(j,ac) * pc35_stocking(j,ac)) / p35_secdforest(t,j,"acx");


* -------------------------------------------------------
* Carbon threshold for secondary forest maturation
* -------------------------------------------------------

*' @code
*' If the vegetation carbon density in a simulation unit due to regrowth
*' exceeds a threshold of 20 tC/ha the respective area is shifted from young secondary
*' forest, which is still considered other land, to secondary forest land.
*' Uses the secdforest carbon curve so natural succession from abandoned cropland matures at realistic
*' rates; the FRA 2025 match is a wood-only multiplier in module 14 and never bends carbon.
p35_maturesecdf(t,j,ac)$(not sameas(ac,"acx")) =
      p35_land_other(t,j,"youngsecdf",ac)$(pm_carbon_density_secdforest_ac(t,j,ac,"vegc") > 20);
p35_land_other(t,j,"youngsecdf",ac) = p35_land_other(t,j,"youngsecdf",ac) - p35_maturesecdf(t,j,ac);
p35_secdforest(t,j,ac) = p35_secdforest(t,j,ac) + p35_maturesecdf(t,j,ac);
*' @stop
p35_stocking(t,j,ac)$(p35_secdforest(t,j,ac) > 0) =
  (p35_stocking(t,j,ac) * (p35_secdforest(t,j,ac) - p35_maturesecdf(t,j,ac)) + p35_maturesecdf(t,j,ac)) / p35_secdforest(t,j,ac);

pc35_secdforest(j,ac) = p35_secdforest(t,j,ac);
*' Stocking degree: unthinned secondary forest keeps its thinning yield up to the unthinned trajectory, the acx stock of the
*' curve where the curve is the thinned stand, the natural curve where it is lowered (module 52); wood and vegetation carbon
*' scale with it. Where no inventory increment is given only the managed share gains. No gain in the first (calibration) step.
p35_stocking_max(t,j,ac) = 1;
p35_stocking_max(t,j,ac)$(s35_stocking_cap > 0 AND im_growing_stock(t,j,ac,"secdforest") > 0 AND pm_carbon_density_secdforest_eff(t,j,ac,"vegc") > 0) =
  pm_thin_frame(j) * max(1, s35_stocking_cap * im_growing_stock(t,j,"acx","secdforest") / im_growing_stock(t,j,ac,"secdforest"))
  + (1 - pm_thin_frame(j)) * pm_carbon_density_secdforest_ac(t,j,ac,"vegc") / pm_carbon_density_secdforest_eff(t,j,ac,"vegc");
p35_stocking(t,j,ac) = min(p35_stocking(t,j,ac), p35_stocking_max(t,j,ac));
p35_gain_shr(j) = pm_managed_shr(j);
p35_gain_shr(j)$(pm_incr_on(j) > 0) = 1;
p35_stocking_rate(t,j,ac) = 0;
p35_stocking_rate(t,j,ac)$(ord(t) > 1 AND s35_stocking_cap > 0 AND im_growing_stock(t,j,ac,"secdforest") > 0) =
  min(im_thin_yield_secdforest(t,j,ac) / im_growing_stock(t,j,ac,"secdforest"), (p35_stocking_max(t,j,ac) / p35_stocking(t,j,ac) - 1) / m_timestep_length_forestry);
p35_gs_secdforest(t,j,ac) = im_growing_stock(t,j,ac,"secdforest") * p35_stocking(t,j,ac);
p35_thin_yield_secdforest(t,j,ac) = im_thin_yield_secdforest(t,j,ac) * p35_stocking(t,j,ac);
p35_carbon_density_secdforest(t,j,ac,ag_pools) = pm_carbon_density_secdforest_eff(t,j,ac,ag_pools);
p35_carbon_density_secdforest(t,j,ac,"vegc") = pm_carbon_density_secdforest_eff(t,j,ac,"vegc") * p35_stocking(t,j,ac);
p35_carbon_accum(t,j,ac,ag_pools) = 0;
p35_carbon_accum(t,j,ac,"vegc") = p35_carbon_density_secdforest(t,j,ac,"vegc") * m_timestep_length_forestry * p35_stocking_rate(t,j,ac);
* forgone gain per unit of thinning wood, weighted with the start-of-step area of the thinnable classes
p35_thin_closs(t,j,ag_pools) = 0;
p35_thin_closs(t,j,ag_pools)$(sum(ac_sub$(im_thin_yield_secdforest(t,j,ac_sub) > 0), p35_secdforest(t,j,ac_sub) * p35_thin_yield_secdforest(t,j,ac_sub)) > 0) =
  sum(ac_sub$(im_thin_yield_secdforest(t,j,ac_sub) > 0), p35_secdforest(t,j,ac_sub) * p35_carbon_accum(t,j,ac_sub,ag_pools))
  / sum(ac_sub$(im_thin_yield_secdforest(t,j,ac_sub) > 0), p35_secdforest(t,j,ac_sub) * p35_thin_yield_secdforest(t,j,ac_sub));
*' Selective logging in the tropical share (`f35_logging`), from the minimum thinning age on: log volume per logged ha at most
*' the stand's stem; the stand loses the logging carbon per m3 (Pearson et al. 2017) and at least its felled stem.
p35_trop_shr(j) = 0;
p35_trop_shr(j)$(sum(clcl, pm_climate_class(j,clcl)) > 0) =
  sum(clcl_trop, pm_climate_class(j,clcl_trop)) / sum(clcl, pm_climate_class(j,clcl));
p35_log_vol(t,j,ac) = 0;
p35_log_vol(t,j,ac)$(sum(cell(i,j), f35_logging(i,"extract")) > 0 AND p35_trop_shr(j) > 0 AND ac.off >= pm_thin_min_ac(j)
                     AND p35_gs_secdforest(t,j,ac) > 0 AND p35_carbon_density_secdforest(t,j,ac,"vegc") > 0) =
  min(sum(cell(i,j), f35_logging(i,"extract")) * min(1, p35_stocking(t,j,ac)),
      p35_gs_secdforest(t,j,ac) * sum(cell(i,j), pm_removal_factor(i,"wood") / pm_bark_ratio(i,"wood") / im_vol_conv(i)));
p35_log_stem(t,j,ac) = p35_log_vol(t,j,ac) * sum(cell(i,j), im_vol_conv(i) * pm_bark_ratio(i,"wood") / pm_removal_factor(i,"wood"));
p35_log_loss(t,j,ac) = 0;
p35_log_loss(t,j,ac)$(p35_log_vol(t,j,ac) > 0) =
  min(1, max(p35_log_vol(t,j,ac) * sum(cell(i,j), f35_logging(i,"cfac")) / p35_carbon_density_secdforest(t,j,ac,"vegc"),
             p35_log_stem(t,j,ac) / p35_gs_secdforest(t,j,ac)));
p35_log_closs(t,j,ac,ag_pools) = 0;
p35_log_closs(t,j,ac,"vegc") = p35_log_loss(t,j,ac) * p35_carbon_density_secdforest(t,j,ac,"vegc");
*' Recovery of the logging deficit (1 - stocking degree): exponential approach with mean lag T/2 per class,
*' T = (percent of stand carbon lost)^s35_log_rec_exp yr (Rutishauser et al. 2015), the larger of the class loss and its deficit.
p35_stocking_rec(t,j,ac) = 0;
p35_stocking_rec(t,j,ac)$(p35_stocking(t,j,ac) < 1 - 1e-9) = (1 - p35_stocking(t,j,ac))
  * (1 - exp(-2 * m_timestep_length_forestry / ((100 * max(p35_log_loss(t,j,ac), 1 - p35_stocking(t,j,ac))) ** s35_log_rec_exp)));
p35_carbon_rec(t,j,ac,ag_pools) = 0;
p35_carbon_rec(t,j,ac,"vegc") = pm_carbon_density_secdforest_eff(t,j,ac,"vegc") * p35_stocking_rec(t,j,ac);
v35_log_secdforest.lo(j,ac) = 0;
v35_log_secdforest.up(j,ac) = Inf;
v35_log_secdforest.fx(j,ac)$(p35_log_vol(t,j,ac) = 0) = 0;
* stem biomass increment of the standing secondary forest per yr, read by module 73
pm_secdforest_incr(j) = sum(ac$(ord(ac) < card(ac)), pc35_secdforest(j,ac) * p35_stocking(t,j,ac)
  * (im_growing_stock(t,j,ac+1,"secdforest") - im_growing_stock(t,j,ac,"secdforest"))) / 5;
v35_secdforest.l(j,ac) = pc35_secdforest(j,ac);
vm_land.l(j,"secdforest") = sum(ac, pc35_secdforest(j,ac));
pcm_land(j,"secdforest") = sum(ac, pc35_secdforest(j,ac));

pc35_land_other(j,othertype35,ac) = p35_land_other(t,j,othertype35,ac);
vm_land_other.l(j,othertype35,ac) = pc35_land_other(j,othertype35,ac);

vm_land.l(j,"other") = sum((othertype35,ac), pc35_land_other(j,othertype35,ac));
pcm_land(j,"other") = sum((othertype35,ac), pc35_land_other(j,othertype35,ac));

* -------------------------------------
* Set bounds based on land conservation
* -------------------------------------

* Within the optimization, primary forests can only decrease
* (e.g. due to cropland expansion).
* In contrast, other natural land can decrease and increase within the optimization.
* For instance, other natural land increases if agricultural land is abandoned.

* Correct land conservation for damage
pm_land_conservation(t,j,land_natveg,"protect")$(pm_land_conservation(t,j,land_natveg,"protect") > pcm_land(j,land_natveg)) = pcm_land(j,land_natveg);

** Setting bounds for only allowing s35_natveg_harvest_shr percentage of available forest to be harvested (highest age class)

* Primary forest

** Allowing selective logging only after historical period
if (sum(sameas(t_past,t),1) = 1,
vm_land.lo(j,"primforest") = 0;
else
vm_land.lo(j,"primforest") = (1-s35_natveg_harvest_shr) * pcm_land(j,"primforest");
);
* Primary forest conservation
vm_land.lo(j,"primforest")$(vm_land.lo(j,"primforest") < pm_land_conservation(t,j,"primforest","protect")) = pm_land_conservation(t,j,"primforest","protect");
vm_land.up(j,"primforest") = pcm_land(j,"primforest");

* Secondary forest

*reset bound
v35_secdforest.lo(j,ac) = 0;
v35_secdforest.up(j,ac) = Inf;

* Secondary forest conservation
p35_protection_dist(j,ac_sub) = 0;
p35_protection_dist(j,ac_sub)$(sum(ac_sub2,pc35_secdforest(j,ac_sub2)) > 0) = pc35_secdforest(j,ac_sub) / sum(ac_sub2,pc35_secdforest(j,ac_sub2));
pm_land_conservation(t,j,"secdforest","protect")$(pm_land_conservation(t,j,"secdforest","protect") > sum(ac_sub, pc35_secdforest(j,ac_sub))) = sum(ac_sub, pc35_secdforest(j,ac_sub));
* Secondary-forest lower bound: conservation protection (WDPA) and, for future steps, the per-period
* harvest-share cap. There is no age-specific protection of old stands, so cost-minimizing harvest takes
* the densest (oldest) secondary forest first (most wood per hectare, least area disturbed). To protect
* old secondary forest as policy, use pm_land_conservation(...,"secdforest","protect").
if (sum(sameas(t_past,t),1) = 1,
v35_secdforest.lo(j,ac_sub) = pm_land_conservation(t,j,"secdforest","protect") * p35_protection_dist(j,ac_sub);
else
v35_secdforest.lo(j,ac_sub) = max((1-s35_natveg_harvest_shr) * pc35_secdforest(j,ac_sub), pm_land_conservation(t,j,"secdforest","protect") * p35_protection_dist(j,ac_sub));
);
* upper bound
v35_secdforest.up(j,ac_sub) = pc35_secdforest(j,ac_sub);
m_boundfix(v35_secdforest,(j,ac_sub));

* set restoration target
p35_land_restoration(j,"secdforest") = pm_land_conservation(t,j,"secdforest","restore");
* Do not restore secdforest in areas where total natural
* land area meets the total natural land conservation target
p35_land_restoration(j,"secdforest")$(sum(land_natveg, pcm_land(j,land_natveg)) >= sum((land_natveg, consv_type), pm_land_conservation(t,j,land_natveg,consv_type))) = 0;

* Since forest restoration cannot be bigger than the potential area for secdforest recovery,
* any remaining restoration area is substracted and shifted to other land restoration.
p35_restoration_shift(j) = p35_land_restoration(j,"secdforest") - pc35_max_forest_recovery(j);
p35_restoration_shift(j)$(p35_restoration_shift(j) < 1e-6) = 0;
p35_restoration_shift(j)$(p35_restoration_shift(j) > p35_land_restoration(j,"secdforest")) = p35_land_restoration(j,"secdforest");
p35_land_restoration(j,"secdforest") = p35_land_restoration(j,"secdforest") - p35_restoration_shift(j);
pm_land_conservation(t,j,"secdforest","restore") = p35_land_restoration(j,"secdforest");
pm_land_conservation(t,j,"other","restore") = pm_land_conservation(t,j,"other","restore") + p35_restoration_shift(j);

* set conservation bound
vm_land.lo(j,"secdforest") = pm_land_conservation(t,j,"secdforest","protect") + p35_land_restoration(j,"secdforest");

** Other land

*reset bounds
vm_land_other.lo(j,"othernat",ac) = 0;
vm_land_other.up(j,"othernat",ac) = Inf;
vm_land_other.lo(j,"youngsecdf",ac) = 0;
*set upper bound
vm_land_other.up(j,"othernat",ac_sub) = pc35_land_other(j,"othernat",ac_sub);
* No shr limit on other (only secdforest)
vm_land_other.up(j,"youngsecdf",ac_sub) = pc35_land_other(j,"youngsecdf",ac_sub);
vm_land_other.fx(j,"youngsecdf",ac_est) = 0;
m_boundfix(vm_land_other,(j,othertype35,ac_sub));

pm_max_forest_est(t,j)$(pm_max_forest_est(t,j) < sum(ac, pc35_land_other(j,"youngsecdf",ac))) = 
  sum(ac, pc35_land_other(j,"youngsecdf",ac));

* Other land conservation
* protection bound fix
pm_land_conservation(t,j,"other","protect")$(pm_land_conservation(t,j,"other","protect") > 
   sum((othertype35,ac_sub), pc35_land_other(j,othertype35,ac_sub))) = 
      sum((othertype35,ac_sub), pc35_land_other(j,othertype35,ac_sub));
* set restoration target
p35_land_restoration(j,"other") = pm_land_conservation(t,j,"other","restore");
* Do not restore other land in areas where total natural
* land area meets the total natural land conservation target
p35_land_restoration(j,"other")$(sum(land_natveg, pcm_land(j,land_natveg)) >= sum((land_natveg, consv_type), pm_land_conservation(t,j,land_natveg,consv_type))) = 0;
pm_land_conservation(t,j,"other","restore") = p35_land_restoration(j,"other");
* set conservation bound
vm_land.lo(j,"other") = pm_land_conservation(t,j,"other","protect") + p35_land_restoration(j,"other");

* boundfix for land_natveg
m_boundfix(vm_land,(j,land_natveg));

* ----------------------------
* Calculate carbon density
* ------------------------------

p35_carbon_density_other(t,j,"othernat",ac,ag_pools) = pm_carbon_density_other_ac(t,j,ac,ag_pools);
* Youngsecdf uses the secdforest carbon curve (never bent to FRA; see module 52).
p35_carbon_density_other(t,j,"youngsecdf",ac,ag_pools) = pm_carbon_density_secdforest_ac(t,j,ac,ag_pools);

* ----------------------------
* NPI/NDC protection policy
* ----------------------------

p35_min_forest(t,j)$(p35_min_forest(t,j) > pcm_land(j,"primforest") + pcm_land(j,"secdforest") + pcm_land(j,"forestry"))
  = pcm_land(j,"primforest") + pcm_land(j,"secdforest") + pcm_land(j,"forestry");
p35_min_other(t,j)$(p35_min_other(t,j) > pcm_land(j,"other")) = pcm_land(j,"other");

* NPI / NDC reversal
if (m_year(t) >= s35_npi_ndc_reversal,
  p35_min_forest(t,j) = 0;
  p35_min_other(t,j) = 0;
);

** Youngest age classes are not allowed to be harvested
v35_hvarea_secdforest.fx(j,ac_est) = 0;
v35_hvarea_other.fx(j,othertype35,ac_est) = 0;
v35_secdforest_reduction.fx(j,ac_est) = 0;
v35_other_reduction.fx(j,othertype35,ac_est) = 0;
v35_secdforest_conv_shr.up(j) = 1;
v35_other_conv_shr.up(j,othertype35) = 1;

if(s35_hvarea = 0,
 v35_hvarea_secdforest.fx(j,ac_sub) = 0;
 v35_hvarea_primforest.fx(j) = 0;
 v35_hvarea_other.fx(j,othertype35,ac_sub) = 0;
 v35_prod_thin_secdforest.fx(j) = 0;
 v35_log_secdforest.fx(j,ac) = 0;
elseif s35_hvarea = 1,
 v35_hvarea_secdforest.fx(j,ac_sub) = (v35_secdforest.l(j,ac_sub) - v35_secdforest.lo(j,ac_sub))*s35_hvarea_secdforest*m_timestep_length_forestry;
 v35_hvarea_primforest.fx(j) = (vm_land.l(j,"primforest") - vm_land.lo(j,"primforest"))*s35_hvarea_primforest*m_timestep_length_forestry;
 v35_hvarea_other.fx(j,othertype35,ac_sub) = (vm_land_other.l(j,othertype35,ac_sub) - vm_land_other.lo(j,othertype35,ac_sub))*s35_hvarea_other*m_timestep_length_forestry;
 v35_prod_thin_secdforest.fx(j) = 0;
 v35_log_secdforest.fx(j,ac) = 0;
);

* Update biodiversity value
vm_bv.l(j,"primforest",potnatveg) = 
  pcm_land(j,"primforest") * fm_bii_coeff("primary",potnatveg) * fm_luh2_side_layers(j,potnatveg);

vm_bv.l(j,"secdforest",potnatveg) = 
  sum(bii_class_secd, sum(ac_to_bii_class_secd(ac,bii_class_secd), pc35_secdforest(j,ac)) *
  fm_bii_coeff(bii_class_secd,potnatveg)) * fm_luh2_side_layers(j,potnatveg);

vm_bv.l(j,"other",potnatveg) = 
  sum(bii_class_secd, sum(ac_to_bii_class_secd(ac,bii_class_secd), sum(othertype35, pc35_land_other(j,othertype35,ac))) *
  fm_bii_coeff(bii_class_secd,potnatveg)) * fm_luh2_side_layers(j,potnatveg);

** Sustained yield of other land (Hanzlik 1922): stock at or above the rotation (age of maximum mean annual increment)
** cut over the rotation, plus the increment of the younger stands.
p35_rotation_other(j) = 1;
p35_rotation_other(j)$(smax(ac$(ac.off > 0), im_growing_stock(t,j,ac,"other") / max(ac.off, 1)) > 0) =
  smin(ac$(ac.off > 0 AND im_growing_stock(t,j,ac,"other") / max(ac.off, 1)
           >= smax(ac2$(ac2.off > 0), im_growing_stock(t,j,ac2,"other") / max(ac2.off, 1)) * (1 - 1e-6)), ac.off);
p35_sustained_yield_other(j) =
  ( sum(ac$(ac.off >= p35_rotation_other(j)),
        pc35_land_other(j,"othernat",ac) * im_growing_stock(t,j,ac,"other")
      + pc35_land_other(j,"youngsecdf",ac) * im_growing_stock(t,j,ac,"secdforest")) / p35_rotation_other(j)
  + sum(ac$(ac.off < p35_rotation_other(j)),
        pc35_land_other(j,"othernat",ac) * (im_growing_stock(t,j,ac+1,"other") - im_growing_stock(t,j,ac,"other"))
      + pc35_land_other(j,"youngsecdf",ac) * (im_growing_stock(t,j,ac+1,"secdforest") - im_growing_stock(t,j,ac,"secdforest")))
  ) / 5;

** Sustained yield of secondary forest, the same rule on the standing secondary forest. Limits wood production in q35_sustained_yield_secdforest.
p35_rotation_secdforest(j) = 1;
p35_rotation_secdforest(j)$(smax(ac$(ac.off > 0), im_growing_stock(t,j,ac,"secdforest") / max(ac.off, 1)) > 0) =
  smin(ac$(ac.off > 0 AND im_growing_stock(t,j,ac,"secdforest") / max(ac.off, 1)
           >= smax(ac2$(ac2.off > 0), im_growing_stock(t,j,ac2,"secdforest") / max(ac2.off, 1)) * (1 - 1e-6)), ac.off);
p35_sustained_yield_secdforest(j) =
  ( sum(ac$(ac.off >= p35_rotation_secdforest(j)), pc35_secdforest(j,ac) * p35_gs_secdforest(t,j,ac)) / p35_rotation_secdforest(j)
  + sum(ac$(ac.off < p35_rotation_secdforest(j)), pc35_secdforest(j,ac) * p35_stocking(t,j,ac) * (im_growing_stock(t,j,ac+1,"secdforest") - im_growing_stock(t,j,ac,"secdforest")))
  ) / 5;
