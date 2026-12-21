*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

*' @description In this realization, aggregated timber demand for wood and woodfuel
*' `pm_demand_forestry` is calculated based on demand equation from @lauri_timber_demand
*' and income elasticities from @morland2018supply. See @mishra_forestry_2021 for more details.
*' This realization can also account for construction wood demand based on
*' @churkina2020buildings which is added on top of industrial roundwood demand (see @mishra_timbercities_2022).
*' FAO demand volumes (m3) are converted to dry matter (tDM) using IPCC climate-zone-specific
*' basic wood density (`im_vol_conv`).
*' Timber can be produced from both timber plantations `vm_prod_forestry` provided by [32_forestry]
*' and natural vegetation `vm_prod_natveg` provided by [35_natveg]. Production costs
*' differentiate between plantation and natural vegetation sources, with natveg paying
*' a per-tDM premium reflecting higher extraction costs. Logging residues from both
*' roundwood and woodfuel harvest can contribute to woodfuel supply.
*' Wood fuel can also come from woody biomass outside the modelled land stocks, such as trees on farmland and dead
*' wood [@bailis_getting_2017; @ghilardi_spatiotemporal_2016]. This wood fuel covers at most the renewable share of
*' the region's wood fuel demand (1 - fNRB, the fraction of non-renewable biomass [@bailis_carbon_2015];
*' `f73_woodfuel_nonforest`) from MoFuSS [@ghilardi_spatiotemporal_2016; @ghilardi_mofuss_2025], minus the share that
*' the modelled increment of secondary forest and other land supplies. The subtraction is our assumption: MoFuSS
*' counts this regrowth as renewable, while MAgPIE models it itself.
*' Natural-vegetation harvest capacity (primary forest, secondary forest and other land) is treated as a
*' depreciating capital stock (`s73_sticky_harvest`), so ramping a harvest source up or down carries an
*' annuitized cost. This damps the timestep-to-timestep switching between harvest sources while leaving
*' the FRA-pinned wood volume and the carbon curves unchanged.

*' @limitations Timber demand cannot be determined endogenously
*' The renewable share of wood fuel is the MoFuSS value of 2020 to 2030, held constant, and countries without MoFuSS
*' simulation count as 0. MoFuSS counts as renewable only the harvest that regrowth covers where wood fuel is
*' collected, on any land. The subtraction instead uses the increment of all secondary forest and other land,
*' whether collectors reach it or not, and none of the increment in planted forest.

*####################### R SECTION START (PHASES) ##############################
$Ifi "%phase%" == "sets" $include "./modules/73_timber/default/sets.gms"
$Ifi "%phase%" == "declarations" $include "./modules/73_timber/default/declarations.gms"
$Ifi "%phase%" == "input" $include "./modules/73_timber/default/input.gms"
$Ifi "%phase%" == "equations" $include "./modules/73_timber/default/equations.gms"
$Ifi "%phase%" == "scaling" $include "./modules/73_timber/default/scaling.gms"
$Ifi "%phase%" == "preloop" $include "./modules/73_timber/default/preloop.gms"
$Ifi "%phase%" == "presolve" $include "./modules/73_timber/default/presolve.gms"
$Ifi "%phase%" == "postsolve" $include "./modules/73_timber/default/postsolve.gms"
*######################## R SECTION END (PHASES) ###############################
