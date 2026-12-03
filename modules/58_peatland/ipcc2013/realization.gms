*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

*' @description In this realization, the state of peatlands is modelled based on the 
*' methodology described in @humpenoder_peatland_2020.  
*' The initial map for intact, degraded and rewetted peatland is based on the 
*' [Global Peatland Map 2.0](https://globalpeatlands.org/resource-library/global-peatland-map-20) 
*' and the [Global Peatland Database](https://greifswaldmoor.de/global-peatland-database-en.html), both for the year 2022. 
*' Therefore, it is advised to set `s58_fix_peatland` to `2020` when using this realisation (2022 is not available as time step in MAgPIE). 
*' Future peatland dynamics follow changes in managed land, multiplied with peatland scaling factors; reduction of managed land can in addition target drained peatland.
*' GHG emissions from drained and rewetted peatlands as well as from peat extraction are calculated based on GHG emission factors.
*' Peatland GHG emission factors are the Tier 1 values of @IPCC_wetland_2013 and @wilson_2016, including CH4 from drainage ditches.
*' Optionally (`s58_ef_tiemeyer`), temperate peatland uses the factors of @tiemeyer_peatland_2020, weighted by the peatland area share of `ef_countries58` in each region.
*' 
*' Assumed rules for changes in peatland area: 
*' 
*'   * Sum over total peatland area (degraded, intact, rewetted) is assumed constant. 
*'   * Intact peatland area can only decrease. 
*'   * Degraded peatland area (crop, past, forestry and unused) depends on managed land. 
*'   * Area for peat extraction (peatExtract) is fixed. 
*'   * Rewetted and intact peatland have the same GHG emission factors, which avoids that intact is converted to rewetted peatland area.
*'   * Drained unused peatland keeps the GHG emission factors of its former land use.
*'   * Drained peatland on managed land becomes drained unused peatland where it exceeds that land, or where that land is below `s58_min_manland`.
*'
*' @stop


*'
*' @limitations Peatland area and GHG emissions are fixed to 2022 levels for the historic period, 
*' depending on `s58_fix_peatland`. Organic carbon stocks in peatlands are not accounted for. 

*####################### R SECTION START (PHASES) ##############################
$Ifi "%phase%" == "sets" $include "./modules/58_peatland/ipcc2013/sets.gms"
$Ifi "%phase%" == "declarations" $include "./modules/58_peatland/ipcc2013/declarations.gms"
$Ifi "%phase%" == "input" $include "./modules/58_peatland/ipcc2013/input.gms"
$Ifi "%phase%" == "equations" $include "./modules/58_peatland/ipcc2013/equations.gms"
$Ifi "%phase%" == "scaling" $include "./modules/58_peatland/ipcc2013/scaling.gms"
$Ifi "%phase%" == "preloop" $include "./modules/58_peatland/ipcc2013/preloop.gms"
$Ifi "%phase%" == "presolve" $include "./modules/58_peatland/ipcc2013/presolve.gms"
$Ifi "%phase%" == "postsolve" $include "./modules/58_peatland/ipcc2013/postsolve.gms"
*######################## R SECTION END (PHASES) ###############################
