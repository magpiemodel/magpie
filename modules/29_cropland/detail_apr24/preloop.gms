*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

** Trajectory for cropland scenarios
* linear or sigmoidal interpolation between start year and target year
if (s29_fader_functional_form = 1,
  m_linear_time_interpol(i29_snv_scenario_fader,s29_snv_scenario_start,s29_snv_scenario_target,0,1);
  m_linear_time_interpol(i29_treecover_scenario_fader,s29_treecover_scenario_start,s29_treecover_scenario_target,0,1);
  m_linear_time_interpol(i29_fallow_scenario_fader,s29_fallow_scenario_start,s29_fallow_scenario_target,0,1);
elseif s29_fader_functional_form = 2,
  m_sigmoid_time_interpol(i29_snv_scenario_fader,s29_snv_scenario_start,s29_snv_scenario_target,0,1);
  m_sigmoid_time_interpol(i29_treecover_scenario_fader,s29_treecover_scenario_start,s29_treecover_scenario_target,0,1);
  m_sigmoid_time_interpol(i29_fallow_scenario_fader,s29_fallow_scenario_start,s29_fallow_scenario_target,0,1);
);

* linear interpolation to estimate the cropland that
* requires relocation due to SNV policy
if (s29_snv_shr = 0,
  i29_snv_relocation_target(j) = 0;
elseif s29_snv_shr <= s29_snv_relocation_data_x1,
  m_linear_cell_data_interpol(i29_snv_relocation_target, s29_snv_shr,0,s29_snv_relocation_data_x1,0, f29_snv_target_cropland(j, "SNV20TargetCropland"));
elseif s29_snv_shr > s29_snv_relocation_data_x1,
  m_linear_cell_data_interpol(i29_snv_relocation_target, s29_snv_shr,s29_snv_relocation_data_x1, s29_snv_relocation_data_x2,f29_snv_target_cropland(j, "SNV20TargetCropland"), f29_snv_target_cropland(j, "SNV50TargetCropland"));
);


* Initial tree cover on cropland is assumed to be equally distributed among all age-classes
if (s29_treecover_map = 1,
  pc29_treecover_share(j) = 0;
  pc29_treecover_share(j)$(pm_land_hist("y2015",j,"crop") > 1e-10) = f29_treecover(j) / pm_land_hist("y2015",j,"crop");
  pc29_treecover_share(j)$(pc29_treecover_share(j) > s29_treecover_max) = s29_treecover_max;
  pc29_treecover(j,ac) = (pc29_treecover_share(j) * pm_land_hist("y1995",j,"crop")) / card(ac);
elseif s29_treecover_map = 0,
  pc29_treecover(j,ac) = 0
);
pm_treecover_start(j) = sum(ac, pc29_treecover(j,ac));
vm_treecover.l(j) = pm_treecover_start(j);

*' Switch for tree cover on cropland:
*' 0 = Use natveg growth curve towards LPJmL natural vegetation
*' 1 = Use plantation growth curve (faster than natveg) towards LPJmL natural vegetation
if(s29_treecover_plantation = 0,
 p29_carbon_density_ac(t,j,ac,ag_pools) = pm_carbon_density_secdforest_ac(t,j,ac,ag_pools);
elseif s29_treecover_plantation = 1,
 p29_carbon_density_ac(t,j,ac,ag_pools) = pm_carbon_density_plantation_ac(t,j,ac,ag_pools);
);

* Country switch to determine countries for which certain policies shall be applied.
* In the default case, the policy affects all countries when activated.
p29_country_switch(iso) = 0;
p29_country_switch(policy_countries29) = 1;
* Because MAgPIE is not run at country-level, but at region level, a region
* share is calculated that translates the countries' influence to regional level.
* Countries are weighted by available cropland area.
pm_avl_cropland_iso(iso) = f29_avl_cropland_iso(iso,"%c29_marginal_land%");
p29_country_weight(i) = sum(i_to_iso(i,iso), p29_country_switch(iso) * pm_avl_cropland_iso(iso)) / sum(i_to_iso(i,iso), pm_avl_cropland_iso(iso));

* Fallow land in the land initialisation data: cropland initialisation - croparea
* initialisation - tree cover initialisation. Used to initialize fallow, so that the
* base-year optimization starts from a state consistent with vm_land = initialisation,
* and to pin the fallow share when s29_fallow_fix is active.
* The max(0,..) keeps the residual non-negative where the three sources disagree; they
* come from different datasets and need not add up in every cluster.
* pm_treecover_start has no time dimension, so the initial tree cover is subtracted in
* all years; there is no historical tree cover series to use instead.
i29_fallow_area(t_past,j) = max(0, pm_land_hist(t_past,j,"crop")
                                 - sum((kcr,w), fm_croparea(t_past,j,w,kcr))
                                 - pm_treecover_start(j));

* Share of cropland left fallow. pm_land_hist is only populated for 1995-2015, so
* earlier years of t_past come out zero and are never read, and m_fillmissingyears
* carries 2015 forward over the remainder of t_all. Cells with no cropland in the
* initialisation are filled from their region's average below.
i29_fallow_share_fix(t_past,j)$(pm_land_hist(t_past,j,"crop") > 1e-6)
  = i29_fallow_area(t_past,j) / pm_land_hist(t_past,j,"crop");

* Cells without cropland in the initialisation take their region's average share.
i29_fallow_share_reg(t_past,i) = 0;
i29_fallow_share_reg(t_past,i)$(sum(cell(i,j), pm_land_hist(t_past,j,"crop")) > 1e-6)
  = sum(cell(i,j), i29_fallow_area(t_past,j))
    / sum(cell(i,j), pm_land_hist(t_past,j,"crop"));

i29_fallow_share_fix(t_past,j)$(pm_land_hist(t_past,j,"crop") <= 1e-6)
  = sum(cell(i,j), i29_fallow_share_reg(t_past,i));

* Some cells may come out of the initialisation above the maximum fallow share:
* Pinning those cells to their own share would contradict q29_fallow_max and
* make the model infeasible, so the share is capped.
i29_fallow_share_fix(t_all,j) = min(s29_fallow_max, i29_fallow_share_fix(t_all,j));
m_fillmissingyears(i29_fallow_share_fix,"j");

im_fallow_start(j) = i29_fallow_area("y1995",j);

vm_fallow.l(j) = im_fallow_start(j);
vm_bv.l(j,"crop_fallow",potnatveg) = 
  vm_fallow.l(j) * fm_bii_coeff("crop_per",potnatveg) * fm_luh2_side_layers(j,potnatveg);

vm_bv.l(j,"crop_tree",potnatveg) =
  sum(bii_class_secd, sum(ac_to_bii_class_secd(ac,bii_class_secd), pc29_treecover(j,ac)) * 
  fm_bii_coeff(bii_class_secd,potnatveg)) * fm_luh2_side_layers(j,potnatveg);

* Initialize reference area snapshot to zero
* Will be filled in postsolve when using absolute mode (s29_treecover_mode = 1)
p29_land_crop_reference(j) = 0;
