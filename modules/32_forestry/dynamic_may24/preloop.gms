*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

i32_recurring_cost(type32) = s32_recurring_cost;

p32_est_cost("plant") = s32_est_cost_plant;
p32_est_cost("ndc") = s32_est_cost_natveg;
p32_est_cost("aff") = s32_est_cost_natveg$(s32_aff_plantation = 0) + s32_est_cost_plant$(s32_aff_plantation = 1);
** other_planted is harvestable managed forest that replants into itself -> plantation establishment cost.
p32_est_cost("other_planted") = s32_est_cost_plant;

** External per-biome plantation rotation -- the single source of truth for both the cellular
** (establishment/harvest) rotation and the regional (economic) rotation. The plantation carbon curve
** (module 52) describes carbon, not merchantable stem volume, so a silvicultural rotation cannot be derived from it; the
** rotation is instead an explicit management input: f32_planted_rotation (years by Koeppen biome),
** area-weighted per cell and converted to 5-yr age classes. It is time-invariant, so the establishment
** rotation is constant across t_all and the harvesting rotation is identical.

** Number of cells in each region (divisor for the regional rotation average)
p32_ncells(i) = sum(cell(i,j),1);

** Cellular area-weighted external rotation length (years) from the per-biome Koeppen input; national statistics
** (f32_planted_rotation_reg) replace the class value where given
p32_plant_rotation_yr(j) = 0;
p32_plant_rotation_yr(j)$(sum(clcl, fm_plant_clcl(j,clcl)) > 0)
    = sum(clcl, fm_plant_clcl(j,clcl) * sum(cell(i,j), f32_planted_rotation(clcl,"plantation")$(f32_planted_rotation_reg(i,"plantation",clcl) = 0) + f32_planted_rotation_reg(i,"plantation",clcl)))
    / sum(clcl, fm_plant_clcl(j,clcl));

** Convert to age-class equivalent (s32_ageclass_length-yr classes), clamped to [1, s32_max_rotation/s32_ageclass_length]
pm_rotation_cellular_estb(t_all,j)       = round(p32_plant_rotation_yr(j)/s32_ageclass_length);
pm_rotation_cellular_estb(t_all,j)$(pm_rotation_cellular_estb(t_all,j) < 1)  = 1;
pm_rotation_cellular_estb(t_all,j)$(pm_rotation_cellular_estb(t_all,j) > s32_max_rotation/s32_ageclass_length) = s32_max_rotation/s32_ageclass_length;

** Harvest rotation equals establishment rotation (time-invariant external rotation)
p32_rotation_cellular_harvesting(t_all,j) = pm_rotation_cellular_estb(t_all,j);

** Representative regional (economic) rotation, derived from the SAME external cellular rotation so
** q32_cost_establishment (equations.gms) and the establishment-demand horizon (presolve.gms) use a
** rotation consistent with the harvest rotation. Age-class-equivalent units (as before).
p32_rotation_regional(t_all,i) = ceil(sum(cell(i,j), pm_rotation_cellular_estb(t_all,j))/p32_ncells(i));

** Other planted forest is harvestable from the harvest age in f32_planted_rotation (f32_planted_rotation_reg where
** given); its initial age structure is the FAO 2006 survey, else uniform up to the harvest age, as for plantations.
p32_rotation_harvest(t_all,j,harvest32) = p32_rotation_cellular_harvesting(t_all,j);
p32_rotation_harvest(t_all,j,"other_planted") =
  max(1, round(sum(clcl, pm_climate_class(j,clcl) * sum(cell(i,j), f32_planted_rotation(clcl,"other_planted")$(f32_planted_rotation_reg(i,"other_planted",clcl) = 0) + f32_planted_rotation_reg(i,"other_planted",clcl)))
               / sum(clcl, pm_climate_class(j,clcl)) / s32_ageclass_length));
pm_rotation_oplant(j) = p32_rotation_harvest("y1995",j,"other_planted");

p32_cdr_ac(t,j,ac) = 0;

** Define ini32 set. ac0 is included here. Therefore, initial shifting in presolve.
ini32(j,ac) = no;
ini32(j,ac) = yes$(ord(ac) >= 1 AND ac.off < p32_rotation_cellular_harvesting("y1995",j));

** Set minimum share of plantations in planted forest
p32_plantedforest(j) = f32_plantedforest(j);
p32_plantedforest(j)$(p32_plantedforest(j) < s32_min_plant_shr) = s32_min_plant_shr;

** Survey age structure here; module 52 may replace it in the first step (pm_plant_ageshare, pm_oplant_ageshare).
** Split the initial forestry area into timber plantations ("plant", the p32_plantedforest share) and the
** pre-existing other planted forest ("other_planted", the remaining share). Both are harvestable and
** self-replanting. "ndc" and "aff" stay empty at init and fill only via afforestation policies over time
** (q32_aff_pol). Total forestry area is unchanged.
if(s32_initial_distribution = 0,
** Initialize with highest age class
  p32_land_start_ac(j,"plant","acx")         = pcm_land(j,"forestry") * p32_plantedforest(j);
  p32_land_start_ac(j,"other_planted","acx") = pcm_land(j,"forestry") * (1-p32_plantedforest(j));

elseif s32_initial_distribution = 1,
** Initialize with equal distribution among rotation age classes
** Timber plantations: the FAO 2006 survey structure (f32_planted_ageclass, zero where a country does not report, so
** the regional shares sum to the reporting share) truncated at the rotation; the unreported remainder, and the
** reported part where no class below the rotation has a share, is the uniform estate over the rotation.
  p32_plant_obs(j) = sum((cell(i,j),ac2), f32_planted_ageclass(i,"plantation",ac2));
  p32_plant_obs_rot(j) = sum((cell(i,j),ac2)$ini32(j,ac2), f32_planted_ageclass(i,"plantation",ac2));
  p32_plant_obs(j)$(p32_plant_obs_rot(j) <= 0) = 0;
  p32_land_start_ac(j,"plant",ac)$ini32(j,ac) = pm_land_start(j,"forestry") * p32_plantedforest(j)
    * ((sum(cell(i,j), f32_planted_ageclass(i,"plantation",ac)) * p32_plant_obs(j) / p32_plant_obs_rot(j))$(p32_plant_obs(j) > 0)
       + (1 - p32_plant_obs(j)) / p32_rotation_cellular_harvesting("y1995",j));
  p32_land_start_ac(j,"other_planted",ac)$(ac.off < p32_rotation_harvest("y1995",j,"other_planted")) =
    pm_land_start(j,"forestry") * (1-p32_plantedforest(j)) / p32_rotation_harvest("y1995",j,"other_planted");
** Other planted forest on the FAO 2006 survey structure (f32_planted_ageclass) where the region reports one.
  p32_land_start_ac(j,"other_planted",ac)$(sum((cell(i,j),ac2), f32_planted_ageclass(i,"other_planted",ac2)) > 0) =
    pm_land_start(j,"forestry") * (1-p32_plantedforest(j))
    * sum(cell(i,j), f32_planted_ageclass(i,"other_planted",ac)) / sum((cell(i,j),ac2), f32_planted_ageclass(i,"other_planted",ac2));

);

** Redistribute any residual (split not fully matching the LUH forestry area) to the youngest
** other-planted age class.
loop(j,
  if(pm_land_start(j,"forestry") > sum((type32,ac),p32_land_start_ac(j,type32,ac)),
    p32_land_start_ac(j,"other_planted","ac0") = p32_land_start_ac(j,"other_planted","ac0") + (pm_land_start(j,"forestry") - sum((type32,ac),p32_land_start_ac(j,type32,ac)));
    );
);

** Safety check: the forestry sub-pools must sum to the total forestry area.
p32_forestry_check = sum((j,type32,ac), p32_land_start_ac(j,type32,ac)) - sum(j, pm_land_start(j,"forestry"));
abort$(abs(p32_forestry_check) > 1e-6) "forestry sub-pool initialisation broke area conservation", p32_forestry_check;

** Initialize forestry land types
pc32_land(j,type32,ac) = p32_land_start_ac(j,type32,ac);

** Provide timber plantation area as interface for module 52 growing stock calibration
pm_land_plantation(j,ac) = pc32_land(j,"plant",ac);
pm_land_other_planted(j,ac) = pc32_land(j,"other_planted",ac);
** Observed removals and FRA area path of the plantation estate, also for the fit of the initial estate in module 52
pm_plant_harvest(i) = f32_plant_harvest(i);
pm_plant_area_index(t_all,i) = 0;
pm_plant_area_index(t_all,i)$(f32_plant_area("y1995",i) > 0) = f32_plant_area(t_all,i) / f32_plant_area("y1995",i);

** Afforestation policies NPI and NDCs
p32_aff_pol(t,j) = round(f32_aff_pol(t,j,"%c32_aff_policy%"),6);
** Share of natural forest locked by NPI/NDC afforestation (q32_ndc_aff_limit). The input is given per
** five-year period; for longer time steps the largest share of the periods within the step is used.
p32_aff_lock_share(t,j) = smax(t_all$(m_year(t_all) > m_year(t-1) AND m_year(t_all) <= m_year(t)),
                               f32_aff_lock_share(t_all,j,"%c32_aff_policy%"));


*fix bph effect to zero for all age classes except the ac that is chosen for the bph effect to occur after planting (e.g. canopy closure)
*fade-in from ac10 to ac30. First effect in ac10 (ord 3), last effect in ac30 (ord 7).
ac_bph(ac) = no;
ac_bph(ac) = yes$(ord(ac) >= 3 AND ord(ac) <= 7);
display ac_bph;

p32_aff_bgp(j,ac) = 0;
p32_tcre_glo(j) = 0;
if(s32_tcre_local = 1,
  p32_aff_bgp(j,ac_bph) = f32_aff_bgp(j,"%c32_aff_bgp%")/f32_tcre(j,"%c32_tcre_ctrl%")/card(ac_bph);
else
*m_weightedmean returns a global value, which is then used assigned to all j. We use land area as weight.
  p32_tcre_glo(j2) = m_weightedmean(f32_tcre(j,"%c32_tcre_ctrl%"),sum(land, pcm_land(j,land)),j);
  p32_aff_bgp(j,ac_bph) = f32_aff_bgp(j,"%c32_aff_bgp%")/p32_tcre_glo(j)/card(ac_bph);
);

** set bii coefficients
p32_bii_coeff(type32,bii_class_secd,potnatveg) = 0;
if(s32_aff_bii_coeff = 0,
 p32_bii_coeff("aff",bii_class_secd,potnatveg) = fm_bii_coeff(bii_class_secd,potnatveg)
elseif s32_aff_bii_coeff = 1,
 p32_bii_coeff("aff",bii_class_secd,potnatveg) = fm_bii_coeff("timber",potnatveg)
);
p32_bii_coeff("ndc",bii_class_secd,potnatveg) = fm_bii_coeff(bii_class_secd,potnatveg);
p32_bii_coeff("plant",bii_class_secd,potnatveg) = fm_bii_coeff("timber",potnatveg);
** other_planted is natveg-curve managed forest -> secondary (natveg) BII coefficient, like ndc.
p32_bii_coeff("other_planted",bii_class_secd,potnatveg) = fm_bii_coeff(bii_class_secd,potnatveg);

* initialize parameter
p32_land(t,j,type32,ac) = 0;
p32_plant_contr(t,i) = 0;
p32_plant_area_target(t,i) = 0;

* initialize forest disturbance losses
p32_disturbance_loss_ftype32(t,j,"aff",ac) = 0;

* Initialize biodiversity value
vm_bv.l(j,"aff_co2p",potnatveg) =
  sum(bii_class_secd, sum(ac_to_bii_class_secd(ac,bii_class_secd), pc32_land(j,"aff",ac)) *
  p32_bii_coeff("aff",bii_class_secd,potnatveg)) * fm_luh2_side_layers(j,potnatveg);

vm_bv.l(j,"aff_ndc",potnatveg) =
  sum(bii_class_secd, (sum(ac_to_bii_class_secd(ac,bii_class_secd), pc32_land(j,"ndc",ac)) *
    p32_bii_coeff("ndc",bii_class_secd,potnatveg)
  + sum(ac_to_bii_class_secd(ac,bii_class_secd), pc32_land(j,"other_planted",ac)) *
    p32_bii_coeff("other_planted",bii_class_secd,potnatveg))) * fm_luh2_side_layers(j,potnatveg);

vm_bv.l(j,"plant",potnatveg) =
  sum(bii_class_secd, sum(ac_to_bii_class_secd(ac,bii_class_secd), pc32_land(j,"plant",ac)) *
  p32_bii_coeff("plant",bii_class_secd,potnatveg)) * fm_luh2_side_layers(j,potnatveg);
