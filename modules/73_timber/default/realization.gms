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
*' basic wood density (`im_vol_conv`); FAO wood fuel is already in solid m3.
*' Timber can be produced from both timber plantations `vm_prod_forestry` provided by [32_forestry]
*' and natural vegetation `vm_prod_natveg` provided by [35_natveg]. Production costs
*' differentiate between plantation and natural vegetation sources, with natveg paying
*' a per-tDM premium reflecting higher extraction costs. Logging residues from both
*' roundwood and woodfuel harvest can contribute to woodfuel supply.
*' Production is counted under bark and net of felling losses (`pm_removal_factor`); the residues are the
*' recovered share of the non-stem wood of felled stands and of the felling losses.
*' Wood fuel can also come from sources outside the modelled stocks (trees outside forests, dead wood), up to the
*' renewable share of demand (`f73_woodfuel_nonforest`) that the secondary-forest and other planted increment does not supply.
*' A sawlog floor (`s73_sawlog_floor`) requires sawlog-grade wood to cover the FAO share of sawlogs and veneer logs
*' in a region's industrial roundwood outside plantations; where selective logging is modelled, natural forest
*' supplies at least `f73_natforest_share` of the region's industrial roundwood.
*' Natural-vegetation harvest capacity (primary forest, secondary forest and other land) is treated as a
*' depreciating capital stock (`s73_sticky_harvest`), so ramping a harvest source up or down carries an
*' annuitized cost. This damps the timestep-to-timestep switching between harvest sources while leaving
*' the FRA-pinned wood volume and the carbon curves unchanged.

*' @limitations Timber demand cannot be determined endogenously

*####################### R SECTION START (PHASES) ##############################
$Ifi "%phase%" == "sets" $include "./modules/73_timber/default/sets.gms"
$Ifi "%phase%" == "declarations" $include "./modules/73_timber/default/declarations.gms"
$Ifi "%phase%" == "input" $include "./modules/73_timber/default/input.gms"
$Ifi "%phase%" == "equations" $include "./modules/73_timber/default/equations.gms"
$Ifi "%phase%" == "scaling" $include "./modules/73_timber/default/scaling.gms"
$Ifi "%phase%" == "start" $include "./modules/73_timber/default/start.gms"
$Ifi "%phase%" == "preloop" $include "./modules/73_timber/default/preloop.gms"
$Ifi "%phase%" == "presolve" $include "./modules/73_timber/default/presolve.gms"
$Ifi "%phase%" == "postsolve" $include "./modules/73_timber/default/postsolve.gms"
*######################## R SECTION END (PHASES) ###############################
