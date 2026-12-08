*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

*** EOF presolve.gms ***

* calculate carbon density

*** HARVESTABLE GROWING STOCK

*' `pm_carbon_density_plantation_ac` for vegetation carbon is above- and belowground
*' carbon density. We convert Carbon density in tC/ha to tDM/ha by using carbon
*' fraction of `sm_carbon_fraction` in tC/tDM. For assessing wood harvesting
*' we need only aboveground biomass information, therefore we multiply with
*' aboveground `fm_aboveground_fraction`. Additionally, we divide aboveground
*' tree biomass by the Biomass Expansion Factor (BEF, dimensionless) to get
*' stem biomass in tDM/ha. BEF = AGB (aboveground biomass) / stem_biomass (always > 1).

*' @code

** biomass expansion factor of the cell and of its plantation estate
p14_bef(j) = sum(clcl, pm_climate_class(j,clcl) * fm_ipcc_bef(clcl));
p14_bef_plant(j) = sum(clcl, fm_plant_clcl(j,clcl) * fm_ipcc_bef(clcl));

im_growing_stock(t,j,ac,"forestry") =
    (
     pm_carbon_density_plantation_ac(t,j,ac,"vegc")
     / sm_carbon_fraction
     * fm_aboveground_fraction("forestry")
     / p14_bef_plant(j)
    )
    ;

im_growing_stock(t,j,ac,"primforest") =
    (
     fm_carbon_density(t,j,"primforest","vegc")
     / sm_carbon_fraction
     * fm_aboveground_fraction("primforest")
     / p14_bef(j)
    )
    ;

im_growing_stock(t,j,ac,"secdforest") =
    (
     pm_carbon_density_secdforest_eff(t,j,ac,"vegc")
     / sm_carbon_fraction
     * fm_aboveground_fraction("secdforest")
     / p14_bef(j)
    )
    ;

im_growing_stock(t,j,ac,"other") =
    (
     pm_carbon_density_other_ac(t,j,ac,"vegc")
     / sm_carbon_fraction
     * fm_aboveground_fraction("other")
     / p14_bef(j)
    )
    ;

*' @stop

** Wood-only niche floor (module 52): lift arid low-asymptote cells' harvestable growing stock in step with
** the m52 lambda denominators so lambda stays FRA-exact; carbon untouched. Applied to all three pools below.
im_growing_stock(t,j,ac,"forestry")   = im_growing_stock(t,j,ac,"forestry")   * pm_gs_niche_fac(j);
im_growing_stock(t,j,ac,"secdforest") = im_growing_stock(t,j,ac,"secdforest") * pm_gs_niche_fac(j);
im_growing_stock(t,j,ac,"primforest") = im_growing_stock(t,j,ac,"primforest") * pm_gs_niche_fac(j);

** Wood-only FRA calibration: scale harvestable growing stock to the FRA target via the m52 multipliers
** (carbon untouched), before the floors. Plantation uses pm_lambda_pla; secdforest and primforest share
** pm_lambda_nrf - FRA's single "naturally regenerating forest" category - so mature secondary == primary.
im_growing_stock(t,j,ac,"forestry")   = im_growing_stock(t,j,ac,"forestry")   * pm_lambda_pla(j);
im_growing_stock(t,j,ac,"secdforest") = im_growing_stock(t,j,ac,"secdforest") * sum(cell(i,j), pm_lambda_nrf(i));
im_growing_stock(t,j,ac,"primforest") = im_growing_stock(t,j,ac,"primforest") * sum(cell(i,j), pm_lambda_nrf(i));

** Other-land wood cap: other land has no FRA target and sits at raw LPJmL potential. Where natural forest is
** calibrated DOWN (pm_lambda_nrf < 1, e.g. the tropics) uncalibrated other land would out-yield forest, so
** apply the same downward correction, capped at 1 (never inflated). Wood only; carbon untouched.
im_growing_stock(t,j,ac,"other") = im_growing_stock(t,j,ac,"other") * min(1, sum(cell(i,j), pm_lambda_nrf(i)));

** Other-planted forest wood: the secdforest (natveg) conversion chain on the other_planted carbon curve,
** scaled by its own FRA multiplier pm_lambda_opl. Dedicated param - other_planted lives inside
** forestry, not in `land`.
im_growing_stock_oplant(t,j,ac) =
    ( pm_carbon_density_other_planted_ac(t,j,ac,"vegc")
     / sm_carbon_fraction
     * fm_aboveground_fraction("secdforest")
     / p14_bef(j) )
    * pm_gs_niche_fac(j)
    * sum(cell(i,j), pm_lambda_opl(i));
** other_planted growing stock needs no positive floor (only a multiplier in q32_prod_forestry; GS=0 harmless).

** Thinning yields (module 52) in wood units: the conversion chain and multiplier of the pool.
im_thin_yield_secdforest(t,j,ac) = pm_thin_yield_secdforest(t,j,ac) / sm_carbon_fraction * fm_aboveground_fraction("secdforest")
    / p14_bef(j) * pm_gs_niche_fac(j) * sum(cell(i,j), pm_lambda_nrf(i));
im_thin_yield_oplant(t,j,ac) = pm_thin_yield_oplant(t,j,ac) / sm_carbon_fraction * fm_aboveground_fraction("secdforest")
    / p14_bef(j) * pm_gs_niche_fac(j) * sum(cell(i,j), pm_lambda_opl(i));
im_thin_yield_plant(t,j,ac) = pm_thin_yield_plant(t,j,ac) / sm_carbon_fraction * fm_aboveground_fraction("forestry")
    / p14_bef_plant(j) * pm_gs_niche_fac(j) * pm_lambda_pla(j);

** Non-stem wood of a felled stand per unit stem stock: the above-ground biomass of the carbon chain beyond the calibrated
** stem, at most the BEF remainder. Other land carries no stem multiplier above 1, so it holds the BEF remainder.
im_nonstem_frac(t,j,"forestry") = max(0, min(p14_bef_plant(j) - 1, p14_bef_plant(j) / (pm_gs_niche_fac(j) * pm_lambda_pla(j)) - 1))$(pm_lambda_pla(j) > 0);
im_nonstem_frac(t,j,land_forest)$(not sameas(land_forest,"forestry")) = max(0, min(p14_bef(j) - 1, p14_bef(j) / (pm_gs_niche_fac(j) * sum(cell(i,j), pm_lambda_nrf(i))) - 1))$(sum(cell(i,j), pm_lambda_nrf(i)) > 0);
im_nonstem_frac(t,j,"other") = max(0, p14_bef(j) - 1);
im_nonstem_frac_oplant(t,j) = max(0, min(p14_bef(j) - 1, p14_bef(j) / (pm_gs_niche_fac(j) * sum(cell(i,j), pm_lambda_opl(i))) - 1))$(sum(cell(i,j), pm_lambda_opl(i)) > 0);

** Hard constraint to always have a positive number in im_growing_stock
im_growing_stock(t,j,ac,land_timber) = im_growing_stock(t,j,ac,land_timber)$(im_growing_stock(t,j,ac,land_timber) > 0) + 0.0001$(im_growing_stock(t,j,ac,land_timber) = 0);
** Set growing stock to 0 where it does not exceed a minimum for harvest
im_growing_stock(t,j,ac,land_natveg)$(im_growing_stock(t,j,ac,land_natveg) < s14_minimum_growing_stock) = 0;
