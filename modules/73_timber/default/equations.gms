*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

*' @equations

*' Timber production cost has seven components:
*' 1. Base production cost: all timber (plantation + natveg) pays `im_timber_prod_cost(i)`
*'    per tDM, regionalized via wood density (source: 89/44 USD17MER/m3 for wood/woodfuel).
*' 2. Natveg cost premium: natveg timber pays an additional `s73_natveg_cost_premium` (15%)
*'    on top of the base cost. This reflects higher processing costs for heterogeneous
*'    natural forest timber. When premium is zero, the term vanishes.
*' 3. Residue removal cost: `s73_residue_removal_cost` (2.7 USD17MER/tDM) for
*'    collecting logging residues (branches, tops) from the harvest site.
*' 4. Slack variable cost: `s73_free_prod_cost` (1e6 USD17MER/tDM) — prohibitively
*'    high cost for the slack variable `v73_prod_heaven_timber`, used only as a last
*'    resort to ensure technical feasibility when timber demand cannot be met from
*'    available forest resources.
*' 5. Slacks of the sawlog and natural-forest floors at `s73_free_prod_cost`. Wood fuel from sources outside the
*'    modelled stocks is part of `vm_prod` and pays the base production cost of component 1.

q73_cost_timber(i2)..
                    vm_cost_timber(i2)
                    =e=
                      sum((cell(i2,j2),kforestry), vm_prod(j2,kforestry) * im_timber_prod_cost(i2,kforestry))
                    + sum((cell(i2,j2),land_natveg,kforestry), vm_prod_natveg(j2,land_natveg,kforestry)
                        * (i73_timber_prod_cost_natveg(i2,kforestry) - im_timber_prod_cost(i2,kforestry)))
                    + sum(cell(i2,j2), v73_prod_residues(j2)) * s73_residue_removal_cost
                    + sum((cell(i2,j2),kforestry), v73_prod_heaven_timber(j2,kforestry) * s73_free_prod_cost)
                    + (v73_sawlog_slack(i2) + v73_natforest_slack(i2)) * s73_free_prod_cost
*' 6. Sticky harvest-capacity investment: annuitized cost of expanding natveg harvest capacity
*'    (see `q73_invest_harvest`). Zero when `s73_sticky_harvest`=0 or at the ord(t)=1 seed step.
                    + sum((cell(i2,j2),land_natveg), v73_invest_harvest(j2,land_natveg))
                        * sum(ct, (pm_interest(ct,i2) + s73_hvcapital_depreciation) / (1+pm_interest(ct,i2)))
*' 7. Symmetric down-ramp penalty: annuitized cost of reducing natveg harvest below the existing capacity
*'    (see `q73_disinvest_harvest`), at the same per-unit rate as the up-ramp.
                    + sum((cell(i2,j2),land_natveg), v73_disinvest_harvest(j2,land_natveg))
                        * sum(ct, (pm_interest(ct,i2) + s73_hvcapital_depreciation) / (1+pm_interest(ct,i2)))
                    ;

*' Natveg harvest of each source needs a capital stock proportional to production (`p73_hvcapital_need`);
*' investment covers the gap above the pre-existing (depreciated) stock, so ramping up is costly while
*' steady/falling harvest is free. `p73_sticky_active` zeroes it at the ord(t)=1 seed step or when the switch is off.

q73_invest_harvest(j2,land_natveg)..
  v73_invest_harvest(j2,land_natveg)
  =g=
  ( sum(kforestry, vm_prod_natveg(j2,land_natveg,kforestry))
      * sum(cell(i2,j2), sum(ct, p73_hvcapital_need(ct,i2,land_natveg)))
    - sum(ct, p73_hvcapital(ct,j2,land_natveg)) )
  * sum(ct, p73_sticky_active(ct))
  ;

*' Symmetric down-ramp penalty: shedding capacity faster than it naturally retires is penalized like
*' building it, damping the free down-leg of the sawtooth. Zeroed with the up-ramp at the ord(t)=1 seed step / when off.

q73_disinvest_harvest(j2,land_natveg)..
  v73_disinvest_harvest(j2,land_natveg)
  =g=
  ( sum(ct, p73_hvcapital(ct,j2,land_natveg))
    - sum(kforestry, vm_prod_natveg(j2,land_natveg,kforestry))
        * sum(cell(i2,j2), sum(ct, p73_hvcapital_need(ct,i2,land_natveg))) )
  * sum(ct, p73_sticky_active(ct))
  ;

*' The following equations describes cellular level production (in dry matter) of
*' woody biomass `vm_prod` as the sum of the cluster level production of
*' timber coming from 'vm_prod_forestry' and 'vm_prod_natveg'. When production
*' capabilities are exhausted, the model can produce roundwood without using any
*' land resources but by paying a very high cost ('s73_free_prod_cost').
*' Timber production equation is split in two parts, one each for industrial roundwood
*' and wood fuel production. Woodfuel production, in addition to usual production
*' channels, can also use residues left from industrial roundwood harvest for meeting
*' overall wood fuel production targets.

q73_prod_wood(j2)..
  vm_prod(j2,"wood")
  =e=
  vm_prod_forestry(j2,"wood")
  +
  sum((land_natveg),vm_prod_natveg(j2,land_natveg,"wood"))
  +
  v73_prod_heaven_timber(j2,"wood");

q73_prod_woodfuel(j2)..
  vm_prod(j2,"woodfuel")
  =e=
  vm_prod_forestry(j2,"woodfuel")
  +
  sum((land_natveg),vm_prod_natveg(j2,land_natveg,"woodfuel"))
  +
  v73_prod_residues(j2)
  +
  v73_prod_nonforest(j2)
  +
  v73_prod_heaven_timber(j2,"woodfuel");

*' Wood fuel from sources outside the modelled stocks (trees outside forests, dead wood, residues from other land):
*' up to the share set in presolve, at the wood fuel production cost, without land use.

q73_prod_nonforest(i2)..
  sum(cell(i2,j2), v73_prod_nonforest(j2))
  =l=
  sum(ct, p73_woodfuel_nonforest(ct,i2) * pm_demand_forestry(ct,i2,"woodfuel"));

*' Residues for wood fuel: the recovered share (`s73_residue_recovery`) of the woody non-stem wood of all felled stands
*' (modules 32 and 35, `f73_nonstem_woody_share`) and of the under-bark felling losses of industrial roundwood (`f73_felling_loss`).

q73_prod_residues(j2)..
  v73_prod_residues(j2)
  =l=
  s73_residue_recovery *
  ( p73_nonstem_woody_share(j2) * (vm_prod_branch_natveg(j2) + vm_prod_branch_forestry(j2))
  + (vm_prod_forestry(j2,"wood") + sum(land_natveg, vm_prod_natveg(j2,land_natveg,"wood")))
    * sum(cell(i2,j2), f73_felling_loss(i2,"wood") / (1 - f73_felling_loss(i2,"wood"))) )
  ;

*' Sawlog floor: sawlog-grade wood (modules 35 and 32) plus a slack at the heaven cost covers the FAO share of sawlogs and
*' veneer logs in the region's industrial roundwood outside plantations; plantation wood counts at its own sawlog fraction.

q73_sawlog(i2)$(s73_sawlog_floor = 1)..
  sum(cell(i2,j2), vm_prod_sawlog_natveg(j2) + vm_prod_sawlog_forestry(j2)) + v73_sawlog_slack(i2)
  =g=
  min(sum(ct, f73_sawlog_share(ct,i2)), s73_sawlog_share_max)
  * sum(cell(i2,j2), vm_prod_forestry(j2,"wood") - vm_prod_wood_plant(j2) + sum(land_natveg, vm_prod_natveg(j2,land_natveg,"wood")))
  + sum(cell(i2,j2), pm_sawlog_frac_plant(j2) * vm_prod_wood_plant(j2));

*' Natural-forest floor (`f73_natforest_share`, given where selective logging is modelled): secondary and primary forest
*' supply at least the observed non-plantation share of the region's industrial roundwood; a slack at the heaven cost keeps it feasible.

q73_natforest(i2)$(f73_natforest_share(i2) > 0)..
  sum(cell(i2,j2), vm_prod_natveg(j2,"secdforest","wood") + vm_prod_natveg(j2,"primforest","wood")) + v73_natforest_slack(i2)
  =g=
  f73_natforest_share(i2) * sum(cell(i2,j2), vm_prod_forestry(j2,"wood") + sum(land_natveg, vm_prod_natveg(j2,land_natveg,"wood")));

*** EOF equations.gms ***
