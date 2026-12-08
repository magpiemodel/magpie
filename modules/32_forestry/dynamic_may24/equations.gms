*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

*' @equations

*------------------
****** Costs ******
*------------------

*' The direct costs for timber plantations and re/afforestation `vm_cost_fore` include
*' establishment cost for new forests, recurring maintenance and monitoring
*' costs for standing forests as well as harvesting costs for timber plantations.
*' In addition, this type of forest management
*' (including re/afforestation) may cause costs in other parts of the model such as costs
*' for technological change [13_tc] or land expansion [39_landconversion].

q32_cost_total(i2) .. vm_cost_fore(i2) =e=
                   v32_cost_recur(i2)
                   + v32_cost_establishment(i2)
                   + v32_cost_hvarea(i2)
                   + sum(cell(i2,j2), v32_land_missing(j2)) * s32_free_land_cost
                   + sum(cell(i2,j2), v32_ndc_area_missing(j2)) * s32_free_land_cost
                   ;

*-----------------------------------------------
****** Carbon price induced afforestation ******
*-----------------------------------------------
*' The interface `vm_cdr_aff` provides the projected biogeochemical (bgc) carbon sequestration
*' and the local biophysical (bph) warming/cooling effects of an afforestation
*' activity for a planning horizon of 50 years `s32_planning_horizon` to the [56_ghg_policy] module.

q32_cdr_aff(j2,ac) ..
vm_cdr_aff(j2,ac,"bgc") =e=
sum(ac_est, v32_land(j2,"aff",ac_est)) * sum(ct, p32_cdr_ac(ct,j2,ac))
;

q32_bgp_aff(j2,ac) ..
vm_cdr_aff(j2,ac,"bph") =e=
sum(ac_est, v32_land(j2,"aff",ac_est)) * p32_aff_bgp(j2,ac);

*' ac_est can only increase if total afforested land increases
q32_aff_est(j2) ..
sum(ac_est, v32_land(j2,"aff",ac_est)) =l= sum(ac, v32_land(j2,"aff",ac)) - sum((ct,ac), p32_land(ct,j2,"aff",ac));

*-----------------------------------------------
****************** Land ************************
*-----------------------------------------------

*' The interface `vm_land` provides aggregated forestry land pools (`type32`) to other modules.

 q32_land(j2) ..
 vm_land(j2,"forestry") =e= sum((type32,ac), v32_land(j2,type32,ac));

 q32_land_type32(j2,type32) ..
 vm_land_forestry(j2,type32) =e= sum(ac, v32_land(j2,type32,ac));

 q32_land_expansion_forestry(j2,type32) ..
 vm_landexpansion_forestry(j2,type32) =e= v32_land_expansion(j2,type32) - sum(harvest32$sameas(type32,harvest32), v32_land_replant(j2,harvest32));

 q32_land_reduction_forestry(j2,type32) ..
 vm_landreduction_forestry(j2,type32) =e= sum(ac_sub, v32_land_reduction(j2,type32,ac_sub)) - sum(harvest32$sameas(type32,harvest32), v32_land_replant(j2,harvest32));

 q32_land_replant(j2,harvest32) ..
  v32_land_replant(j2,harvest32)
  =e=
  sum(ac_sub, v32_hvarea_forestry(j2,harvest32,ac_sub)) * sum(cell(i2,j2), min(1, sum(ct, p32_future_to_current_demand_ratio(ct,i2))))$s32_establishment_dynamic;

*' The constraint `q32_aff_pol` accounts for the exogenous re/afforestation prescribed by NPI/NDC policies.

 q32_aff_pol(j2) ..
 sum(ac_est, v32_land(j2,"ndc",ac_est)) + v32_ndc_area_missing(j2) =e= sum(ct, p32_aff_pol_timestep(ct,j2));

*' The NPI/NDC afforestation lock `q32_ndc_aff_limit` (`s32_ndc_aff_limit`: 0 = off, 1 = on) makes sure that NPI/NDC
*' re/afforestation does not happen at the cost of natural forests in the policy regions that afforest. In a cluster
*' with NPI/NDC afforestation in the time step, natural forest conversion is limited to the natural forest outside
*' these regions (`p32_aff_lock_share`, from `scripts/npi_ndc/start_npi_ndc.R`); secondary forest can be harvested.

 q32_ndc_aff_limit(j2)$(s32_ndc_aff_limit = 1 AND sum(ct, p32_aff_pol_timestep(ct,j2)) > 0) ..
 vm_natforest_conversion(j2) =l=
   sum(ct, 1 - p32_aff_lock_share(ct,j2)) * (pcm_land(j2,"primforest") + pcm_land(j2,"secdforest"));

*' The annual upper limit for re-afforestation is based on an annual share (`s32_annual_aff_limit`) of the overall forest establishment potential (`pm_max_forest_est`).

 q32_co2p_aff_limit(j2) ..
  vm_landexpansion_forestry(j2,"aff") / m_timestep_length =l=
  s32_annual_aff_limit * sum(ct, pm_max_forest_est(ct,j2));

*' The regional planting capacity `q32_aff_cap` limits CO2-price re/afforestation to what is left after NPI/NDC
*' planting; the capacity grows with the area planted in the previous time step (see presolve).

 q32_aff_cap(i2) ..
  sum(cell(i2,j2), vm_landexpansion_forestry(j2,"aff")) / m_timestep_length =l= sum(ct, p32_aff_cap(ct,i2));

*' The constraint `q32_max_aff` accounts for the allowed maximum global endogenous
*' afforestation defined in `i32_max_aff_area_glo`.
*' The constraint `q32_max_aff_reg` accounts for the allowed maximum regional endogenous
*' afforestation defined in `i32_max_aff_area_reg`.
*' Only one of the two constraints is active, depending on `s32_max_aff_area_glo`.

 q32_max_aff$(s32_max_aff_area_glo=1) ..
  sum((j2,ac), v32_land(j2,"aff",ac))
      =l= sum(ct, p32_max_aff_area_glo(ct));

 q32_max_aff_reg(i2)$(s32_max_aff_area_glo=0) ..
  sum((cell(i2,j2),ac), v32_land(j2,"aff",ac))
        =l= sum(ct, p32_max_aff_area_reg(ct,i2));

*-----------------------------------------------
************** Carbon stock ********************
*-----------------------------------------------
*' Forestry above ground carbon stocks are calculated as the product of forestry land (`v32_land`) and the area
*' weighted mean of carbon density for carbon pools (`p32_carbon_density_ac`), plus the gain of unthinned stands
*' minus the gain forgone by thinning, as for secondary forest.

 q32_carbon(j2,ag_pools,stockType) .. vm_carbon_stock(j2,"forestry",ag_pools,stockType) =e=
            m_carbon_stock_ac(v32_land,p32_carbon_density_ac,"type32,ac","type32,ac_sub")
          + sum((harvest32,ac_sub), v32_land(j2,harvest32,ac_sub) * sum(ct, p32_carbon_accum(ct,j2,harvest32,ac_sub,ag_pools)))
          - v32_prod_thin_forestry(j2) * sum(ct, p32_thin_closs(ct,j2,"other_planted",ag_pools))
          - v32_prod_thin_plant(j2) * sum(ct, p32_thin_closs(ct,j2,"plant",ag_pools));

*' Forestry land expansion and reduction is calculated as follows:

 q32_land_diff .. vm_landdiff_forestry =e= sum((j2,type32),
            v32_land_expansion(j2,type32)
          + sum(ac_sub, v32_land_reduction(j2,type32,ac_sub)));

 q32_land_expansion(j2,type32) ..
    v32_land_expansion(j2,type32) =e=
    sum(ac_est, v32_land(j2,type32,ac_est));

 q32_land_reduction(j2,type32,ac_sub) ..
  v32_land_reduction(j2,type32,ac_sub) =e= pc32_land(j2,type32,ac_sub) - v32_land(j2,type32,ac_sub);

*------------------------------------------
*********** Biodiversity value ************
*------------------------------------------

q32_bv_aff(j2,potnatveg) .. vm_bv(j2,"aff_co2p",potnatveg)
          =e=
          sum(bii_class_secd, sum(ac_to_bii_class_secd(ac,bii_class_secd), v32_land(j2,"aff",ac)) *
          p32_bii_coeff("aff",bii_class_secd,potnatveg)) * fm_luh2_side_layers(j2,potnatveg);

q32_bv_ndc(j2,potnatveg) .. vm_bv(j2,"aff_ndc",potnatveg)
          =e=
          sum(bii_class_secd, (sum(ac_to_bii_class_secd(ac,bii_class_secd), v32_land(j2,"ndc",ac)) *
            p32_bii_coeff("ndc",bii_class_secd,potnatveg)
          + sum(ac_to_bii_class_secd(ac,bii_class_secd), v32_land(j2,"other_planted",ac)) *
            p32_bii_coeff("other_planted",bii_class_secd,potnatveg))) * fm_luh2_side_layers(j2,potnatveg);

q32_bv_plant(j2,potnatveg) .. vm_bv(j2,"plant",potnatveg)
          =e=
          sum(bii_class_secd, sum(ac_to_bii_class_secd(ac,bii_class_secd), v32_land(j2,"plant",ac)) *
          p32_bii_coeff("plant",bii_class_secd,potnatveg)) * fm_luh2_side_layers(j2,potnatveg);


************************************************************
**** Timber production related equations in plantations ****
************************************************************

**** Cost calculations
*---------------------

*' Cost of new plantations establishment `v32_cost_establishment` is the investment
*' made in setting up new plantations but also accounts for the expected value of
*' future harvesting costs. This makes sure that the model sticks to reasonable plantation
*' patterns over time. Present value of harvesting costs is (1+`pm_interest`)^`p32_rotation_regional`
*' and annuity factor of `pm_interest`/(1+`pm_interest`) averages the cost of this
*' investment over time.
*'
*' Replanted plantation area (`v32_land_replant`) receives a reduced establishment cost
*' (`s32_est_cost_plant_reest` = 1230 USD/ha, 50% of full `p32_est_cost("plant")` = 2460 USD/ha).
*' This reflects that replanting on recently harvested plantation land is cheaper than
*' new establishment: no land clearing needed, existing road infrastructure, known site
*' productivity. The cost reduction is implemented by subtracting the difference
*' `(p32_est_cost("plant") - s32_est_cost_plant_reest)` for replanted area from the
*' total establishment cost.

q32_cost_establishment(i2)..
  v32_cost_establishment(i2)
  =e=
   (sum((cell(i2,j2),type32,ac_est), v32_land(j2,type32,ac_est) * p32_est_cost(type32))
    - sum((cell(i2,j2),harvest32), v32_land_replant(j2,harvest32) * (p32_est_cost(harvest32) - s32_est_cost_plant_reest))
   ) * sum(ct,pm_interest(ct,i2)/(1+pm_interest(ct,i2)))
   + sum((ct,kforestry), v32_prod_forestry_future(i2) * p32_forestry_product_dist(ct,i2,kforestry) * im_timber_prod_cost(i2,kforestry))
     / ((1+sum(ct,pm_interest(ct,i2)))**sum(ct, p32_rotation_regional(ct,i2)*5));


*' Recurring costs are paid for plantations where the trees have to be regularly monitored
*' and maintained. These costs are only calculated because we see active human intervention
*' in commercial plantations. These costs are paid for trees used for timber production or
*' trees established for re/afforestation purposes.

q32_cost_recur(i2) .. v32_cost_recur(i2) =e=
                    sum((cell(i2,j2),type32,ac_sub), v32_land(j2,type32,ac_sub) * i32_recurring_cost(type32));


**** Plantation establishment decision
*------------------------------
*' New plantations are established in the optimization step based on a certain
*' percentage (`p32_plant_contr`) of expected future demand (`p32_demand_forestry_future`).
*' As plantation establishment decisions should
*' also know some indication of expected future growing stock, we calculate how much
*' harvestable biomass newly established plantations can realize based on rotation lengths.
*' This is defined as the expected growing stock at harvest (`i32_growing_stock_at_harvest`).

*' Future expected production of the newly established areas (expected growing stock at harvest) enters the
*' establishment cost above.

q32_prod_forestry_future(i2) ..
              v32_prod_forestry_future(i2)
              =e=
              sum(cell(i2,j2), (sum(ac_est, v32_land(j2,"plant",ac_est)) + v32_land_missing(j2)) * sum(ct, i32_growing_stock_at_harvest(ct,j2))) / m_timestep_length_forestry
              ;

*' The sustainable supply of the plantation estate (area / rotation x stock at rotation age) covers at least the
*' plantation share of future demand.

q32_establishment_demand(i2)$(s32_establishment_dynamic = 1 AND sum(ct, p32_plant_contr(ct,i2)) > 0) ..
              sum(cell(i2,j2), (sum(ac, v32_land(j2,"plant",ac)) + v32_land_missing(j2))
                * sum(ct, i32_growing_stock_at_harvest(ct,j2) / (p32_rotation_cellular_harvesting(ct,j2) * s32_ageclass_length)))
              =g=
              sum((ct,kforestry), p32_demand_forestry_future(ct,i2,kforestry)) * sum(ct, p32_plant_contr(ct,i2))
              ;

*' In the years with FRA data the plantation estate follows the FRA plantation area (scaled to the model's initial
*' estate); the demand-based constraint above applies only after the FRA period.

q32_establishment_area(i2)$(s32_establishment_dynamic = 1 AND sum(ct, p32_plant_area_target(ct,i2)) > 0) ..
              sum((cell(i2,j2),ac), v32_land(j2,"plant",ac)) + sum(cell(i2,j2), v32_land_missing(j2))
              =g=
              sum(ct, p32_plant_area_target(ct,i2))
              ;

*' After the FRA period the estate's sustainable supply is at most the larger of the demand-based need and the standing
*' estate's supply, so plantations are established for wood demand only.

q32_establishment_cap(i2)$(s32_establishment_dynamic = 1 AND sum(ct, p32_plant_area_target(ct,i2)) = 0) ..
              sum(cell(i2,j2), sum(ac, v32_land(j2,"plant",ac))
                * sum(ct, i32_growing_stock_at_harvest(ct,j2) / (p32_rotation_cellular_harvesting(ct,j2) * s32_ageclass_length)))
              =l=
              sum(ct, p32_plant_supply_cap(ct,i2))
              ;

*' In the years with observed data the harvest of the timber plantation estate is limited to the observed wood
*' removals per ha of estate (`f32_plant_harvest`).

q32_plant_harvest_bound(i2)$(s32_hvarea = 2 AND sum(ct, p32_plant_harvest_bound(ct,i2)) > 0) ..
              sum(cell(i2,j2), vm_prod_wood_plant(j2))
              =l=
              sum(ct, p32_plant_harvest_bound(ct,i2))
              ;

*' Other planted forest does not expand: its area per cell stays at or below the area of the previous time step. With
*' `q32_establishment_hvarea` it re-establishes exactly its harvested area while demand does not fall.

q32_oplant_hold(j2)$s32_establishment_dynamic ..
              sum(ac, v32_land(j2,"other_planted",ac)) =l= sum(ac, pc32_land(j2,"other_planted",ac));

*' The clear-cut harvest of each managed pool is limited to its sustained yield (stock above the harvest age over one
*' harvest age, plus the increment of the younger stands).

q32_sustained_yield(j2,harvest32)$(s32_hvarea = 2) ..
              sum(ac_sub, v32_hvarea_forestry(j2,harvest32,ac_sub) * p32_gs_forestry(j2,ac_sub,harvest32)) / m_timestep_length_forestry
              =l=
              p32_sustained_yield(j2,harvest32)
              ;

*' Harvested areas are fully re-established at cell level, unless the ratio of future and current demand drops below 1.

q32_establishment_hvarea(j2,harvest32)$s32_establishment_dynamic ..
              sum(ac_est, v32_land(j2,harvest32,ac_est))
              =g=
              sum(ac_sub, v32_hvarea_forestry(j2,harvest32,ac_sub)) * sum(cell(i2,j2), min(1, sum(ct, p32_future_to_current_demand_ratio(ct,i2))))
              ;

*' If plantations should be static (defined by `s32_establishment_static`) then
*' the model simply establishes the amount of plantations which are harvested.
*' this keeps the plantation area static but accounts for age-class changes and
*' regrowth during every time step.

q32_establishment_fixed(j2,harvest32)$s32_establishment_static ..
  sum(ac, v32_land(j2,harvest32,ac)) =e= sum(ac, pc32_land(j2,harvest32,ac));


*' This constraint distributes additions to forestry land over ac_est,
*' which depends on the time step length (e.g. ac0 and ac5 for a 10 year time step).

q32_forestry_est(j2,type32,ac_est) ..
v32_land(j2,type32,ac_est) =e= sum(ac_est2, v32_land(j2,type32,ac_est2))/card(ac_est2);

*' Change in forestry area is the difference between plantation area from previous time
*' step ('pc32_land') and optimized plantation area from current time step ('v32_land')

q32_hvarea_forestry(j2,harvest32,ac_sub) ..
                          v32_hvarea_forestry(j2,harvest32,ac_sub)
                          =e=
                          v32_land_reduction(j2,harvest32,ac_sub);

** Timber plantation and other planted forest
*' Woody biomass production from the harvestable managed-forestry pools (timber plantations and other
*' planted forest) is calculated by multiplying the area under production with the corresponding growing
*' stock, divided by the timestep length.

q32_prod_forestry(j2)..
                         sum(kforestry, vm_prod_forestry(j2,kforestry) / sum(cell(i2,j2), pm_removal_factor(i2,kforestry)))
                         =e=
                         sum((harvest32,ac_sub), v32_hvarea_forestry(j2,harvest32,ac_sub) * p32_gs_forestry(j2,ac_sub,harvest32))
                         / m_timestep_length_forestry
                       + v32_prod_thin_forestry(j2) + v32_prod_thin_plant(j2);

*' Thinning, as for secondary forest: other planted forest from the minimum thinning age, timber plantations in the
*' temperate and boreal classes from half the rotation; stands yield the thinning share of their increment and stay in their age class.

q32_thin_forestry(j2)..
                         v32_prod_thin_forestry(j2)
                         =l=
                         sum(ac_sub, v32_land(j2,"other_planted",ac_sub) * sum(ct, p32_thin_yield(ct,j2,"other_planted",ac_sub)));

q32_thin_plant(j2)..
                         v32_prod_thin_plant(j2)
                         =l=
                         sum(ac_sub, v32_land(j2,"plant",ac_sub) * sum(ct, p32_thin_yield(ct,j2,"plant",ac_sub)));

*' Sawlog-grade wood for the floor of module 73, at most the sawlog content of the harvest (module 52 fractions) and the
*' part of it sold as industrial roundwood.

q32_prod_sawlog(j2)..
                         vm_prod_sawlog_forestry(j2)
                         =l=
                         sum(cell(i2,j2), pm_removal_factor(i2,"wood")) * (
                         sum(ac_sub, v32_hvarea_forestry(j2,"plant",ac_sub) * p32_gs_forestry(j2,ac_sub,"plant")) * pm_sawlog_frac_plant(j2) / m_timestep_length_forestry
                       + sum(ac_sub, v32_hvarea_forestry(j2,"other_planted",ac_sub) * p32_gs_forestry(j2,ac_sub,"other_planted") * pm_sawlog_frac(j2,ac_sub)) / m_timestep_length_forestry
                       + (v32_prod_thin_forestry(j2) + v32_prod_thin_plant(j2)) * pm_sawlog_frac_thin);

q32_sawlog_wood(j2)..
                         vm_prod_sawlog_forestry(j2)
                         =l=
                         vm_prod_forestry(j2,"wood") - (1 - pm_sawlog_frac_plant(j2)) * vm_prod_wood_plant(j2)
                       + (pm_sawlog_frac_thin - pm_sawlog_frac_plant(j2)) * sum(cell(i2,j2), pm_removal_factor(i2,"wood")) * v32_prod_thin_plant(j2);

*' Plantation wood (clear-cut and thinning) as industrial roundwood volume, for the sawlog floor of module 73.

q32_prod_wood_plant(j2)..
                         vm_prod_wood_plant(j2)
                         =e=
                         sum(cell(i2,j2), pm_removal_factor(i2,"wood"))
                         * (sum(ac_sub, v32_hvarea_forestry(j2,"plant",ac_sub) * p32_gs_forestry(j2,ac_sub,"plant")) / m_timestep_length_forestry
                            + v32_prod_thin_plant(j2));

*' Plantation harvest is sold as industrial roundwood, so wood fuel from the managed pools comes only from other planted
*' forest (harvest and thinning).

q32_woodfuel_oplant(j2)..
                         vm_prod_forestry(j2,"wood")
                         =g=
                         vm_prod_wood_plant(j2);

*' Harvesting cost in plantations is defined as the cost incurred while removing
*' biomass from such forests.

q32_cost_hvarea(i2)..
                    v32_cost_hvarea(i2)
                    =e=
                    sum((ct,cell(i2,j2),harvest32,ac_sub), v32_hvarea_forestry(j2,harvest32,ac_sub))   * s32_harvesting_cost
                    ;

*' Non-stem wood of the felled stands (wood fuel residue pool of module 73): felled stem times the non-stem share of module 14.

q32_prod_branch(j2)..
                         vm_prod_branch_forestry(j2)
                         =e=
                         (sum(ac_sub, v32_hvarea_forestry(j2,"plant",ac_sub) * p32_gs_forestry(j2,ac_sub,"plant")) / m_timestep_length_forestry
                          + v32_prod_thin_plant(j2)) * sum(ct, im_nonstem_frac(ct,j2,"forestry"))
                       + (sum(ac_sub, v32_hvarea_forestry(j2,"other_planted",ac_sub) * p32_gs_forestry(j2,ac_sub,"other_planted")) / m_timestep_length_forestry
                          + v32_prod_thin_forestry(j2)) * sum(ct, im_nonstem_frac_oplant(ct,j2));

*** EOF equations.gms ***
