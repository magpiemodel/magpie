*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

*' Wood-only calibration (carbon untouched): per region, multiplier = FRA growing stock in 1995 over the stock the carbon
*' curve gives on the initial estate, for natural forest, plantations and other planted forest; applied in module 14.
*'   GS = C_density / carbon_fraction * aboveground_fraction / BEF / D  (D = wood density tDM/m3, BEF = expansion factor)

* Compute regional wood density (always needed, also used in M73 for demand conversion and cost regionalization)
im_vol_conv(i) = sum((cell(i,j), clcl), pm_climate_class(j,clcl) * f52_volumetric_conversion(clcl)) / sum(cell(i,j), 1);

* Default: identity wood multiplier (no wood recalibration when growing-stock calib is off)
pm_lambda_nrf(i) = 1;
i52_lambda_pla_reg(i) = 1;
pm_lambda_pla(j) = 1;
pm_lambda_opl(i) = 1;
pm_gs_niche_fac(j) = 1;

* Plantation carbon ceiling by s52_plant_asymp_anchor (modes in config/default.cfg): 1 and 2 re-level the curve per
* climate class by the Bukoski 2022 plateau over the plantation-area-weighted LPJmL value; 3 is set in the block below.
p52_plant_asymp_agc_eff(clcl) = 0;
if(s52_plant_asymp_anchor = 1 or s52_plant_asymp_anchor = 2, p52_plant_asymp_agc_eff(clcl) = f52_plant_asymp_agc(clcl); );

* Plantation-area-weighted mean LPJmL AGC asymptote per climate class in the base year 1995, as the
* lambda block below; pm_land_plantation is the static base-year estate.
p52_lpjml_asymp_agc(clcl)$(
    sum(j, sum(ac, pm_land_plantation(j,ac)) * fm_plant_clcl(j,clcl)) > 0) =
    sum(j,
        sum(ac, pm_land_plantation(j,ac)) * fm_plant_clcl(j,clcl)
      * fm_carbon_density("y1995",j,"secdforest","vegc") * fm_aboveground_fraction("forestry"))
  / sum(j,
        sum(ac, pm_land_plantation(j,ac)) * fm_plant_clcl(j,clcl));

* Re-levelling factor (default 1; only where an anchor target and a positive LPJmL mean exist)
p52_plant_asymp_factor(clcl) = 1;
p52_plant_asymp_factor(clcl)$(p52_plant_asymp_agc_eff(clcl) > 0 and p52_lpjml_asymp_agc(clcl) > 0) =
    p52_plant_asymp_agc_eff(clcl) / p52_lpjml_asymp_agc(clcl);
if(s52_plant_asymp_anchor = 1, p52_plant_asymp_factor(clcl) = min(1, p52_plant_asymp_factor(clcl)); );

* Rescale the plantation vegc curve by the per-cell effective factor (climate-share weighted).
* Multiplying A*shape by the factor = (A*factor)*shape: asymptote re-levelled, shape untouched.
pm_carbon_density_plantation_ac(t_all,j,ac,"vegc") =
    pm_carbon_density_plantation_ac(t_all,j,ac,"vegc")
  * sum(clcl, fm_plant_clcl(j,clcl) * p52_plant_asymp_factor(clcl));

* 3: a stand is harvested before its own plateau; it reaches the LPJmL potential at the rotation age and stays there.
if(s52_plant_asymp_anchor = 3,
  p52_plant_rot_frac(t_all,j) = 0;
  p52_plant_rot_frac(t_all,j)$(i52_plant_asymptote(t_all,j) > 0) =
    sum(ac$(ac.off = pm_rotation_cellular_estb("y1995",j)), pm_carbon_density_plantation_ac(t_all,j,ac,"vegc")) / i52_plant_asymptote(t_all,j);
  pm_carbon_density_plantation_ac(t_all,j,ac,"vegc")$(p52_plant_rot_frac(t_all,j) > 0) =
    min(i52_plant_asymptote(t_all,j), pm_carbon_density_plantation_ac(t_all,j,ac,"vegc") / p52_plant_rot_frac(t_all,j));
);

* Classes in clcl_trop: plantation carbon on the observed Bukoski 2022 curve (plateau f52_plant_asymp_agc above ground) whatever
* the natural potential of the site; mixed cells combine it with the curve above by class share.
i52_plant_obs_shr(j)$(sum(clcl, fm_plant_clcl(j,clcl)) > 0) = sum(clcl_trop, fm_plant_clcl(j,clcl_trop)) / sum(clcl, fm_plant_clcl(j,clcl));
i52_plant_obs_par(j,"plateau")$(i52_plant_obs_shr(j) > 0) = sum(clcl_trop, fm_plant_clcl(j,clcl_trop) * f52_plant_asymp_agc(clcl_trop))
  / sum(clcl_trop, fm_plant_clcl(j,clcl_trop)) / fm_aboveground_fraction("forestry");
i52_plant_obs_par(j,"rate")$(i52_plant_obs_shr(j) > 0) = sum(clcl_trop, fm_plant_clcl(j,clcl_trop) * f52_growth_par(clcl_trop,"k","plantations"))
  / sum(clcl_trop, fm_plant_clcl(j,clcl_trop));
i52_plant_obs_par(j,"shape")$(i52_plant_obs_shr(j) > 0) = sum(clcl_trop, fm_plant_clcl(j,clcl_trop) * f52_growth_par(clcl_trop,"m","plantations"))
  / sum(clcl_trop, fm_plant_clcl(j,clcl_trop));
p52_plant_curve_obs(t_all,j,ac)$(i52_plant_obs_shr(j) > 0) = m_growth_vegc(pc52_carbon_density_start(t_all,j,"vegc"),i52_plant_obs_par(j,"plateau"),i52_plant_obs_par(j,"rate"),i52_plant_obs_par(j,"shape"),(ord(ac)-1));
pm_carbon_density_plantation_ac(t_all,j,ac,"vegc")$(i52_plant_obs_shr(j) > 0) =
  i52_plant_obs_shr(j) * p52_plant_curve_obs(t_all,j,ac) + (1 - i52_plant_obs_shr(j)) * pm_carbon_density_plantation_ac(t_all,j,ac,"vegc");

pm_fit_plant(t_all,j) = 0;
pm_fit_oplant(t_all,j) = 0;
if(s52_growingstock_calib = 1,

* Compute regional averages for conversion factors
* The BEF cap below compares a regional multiplier with the cell BEF of module 14: weighted by the base-year forest area.
  i52_bef_avg(i) = sum((cell(i,j), clcl), pm_climate_class(j,clcl) * fm_ipcc_bef(clcl)) / sum(cell(i,j), 1);
  i52_bef_avg(i)$(sum(cell(i,j), pcm_land(j,"secdforest") + pcm_land(j,"primforest") + pcm_land(j,"forestry")) > 0) =
    sum((cell(i,j), clcl), pm_climate_class(j,clcl) * fm_ipcc_bef(clcl) * (pcm_land(j,"secdforest") + pcm_land(j,"primforest") + pcm_land(j,"forestry")))
    / sum(cell(i,j), pcm_land(j,"secdforest") + pcm_land(j,"primforest") + pcm_land(j,"forestry"));
* Plantation BEF as in module 14 (climate classes of the estate), weighted by the initial estate.
  i52_bef_pla(i) = i52_bef_avg(i);
  i52_bef_pla(i)$(sum((cell(i,j),ac), pm_land_plantation(j,ac)) > 0) =
    sum((cell(i,j),clcl), sum(ac, pm_land_plantation(j,ac)) * fm_plant_clcl(j,clcl) * fm_ipcc_bef(clcl))
    / sum((cell(i,j),ac), pm_land_plantation(j,ac));

* Wood-only niche floor (s52_gs_niche_floor, tC/ha): per-cell factor lifting arid low-asymptote cells' curve so
* mature stock >= the floor, applied identically to the lambda denominators (below) and the harvest base (module
* 14). Shape-preserving (one factor, no young-class inflation); fires only where the LPJmL asymptote is implausibly low. 0 disables.
  pm_gs_niche_fac(j)$(s52_gs_niche_floor > 0 and fm_carbon_density("y1995",j,"secdforest","vegc") > 1e-6) =
    max(1, s52_gs_niche_floor / fm_carbon_density("y1995",j,"secdforest","vegc"));

* Natural forest multiplier: FRA 1995 target over the curve's stock on the initial natural forest (cell BEF), shifted by
* one class because the first step ages every pool before its solve.
  i52_land_nrf(j,ac) = 0;
  i52_land_nrf(j,ac)$(ord(ac) > 1) = pm_land_secdforest(j,ac-1);
  i52_land_nrf(j,"acx") = i52_land_nrf(j,"acx") + pm_land_secdforest(j,"acx");
  i52_land_opl(j,ac) = 0;
  i52_land_opl(j,ac)$(ord(ac) > 1) = pm_land_other_planted(j,ac-1);
  i52_land_opl(j,"acx") = i52_land_opl(j,"acx") + pm_land_other_planted(j,"acx");
* Other planted stands at or above the harvest age after that shift are cut in the first step and restart at age zero.
  i52_land_opl(j,"ac0") = sum(ac$(ac.off >= pm_rotation_oplant(j)), i52_land_opl(j,ac))$(pm_rotation_oplant(j) > 0);
  i52_land_opl(j,ac)$(pm_rotation_oplant(j) > 0 AND ac.off >= pm_rotation_oplant(j)) = 0;
  i52_land_pla(j,ac) = 0;
  i52_land_pla(j,ac)$(ord(ac) > 1) = pm_land_plantation(j,ac-1);
  i52_land_pla(j,"acx") = i52_land_pla(j,"acx") + pm_land_plantation(j,"acx");
  i52_gs_curve_nrf(i)$(sum(cell(i,j), sum(ac, i52_land_nrf(j,ac)) + pcm_land(j,"primforest")) > 0) =
    sum(cell(i,j),
      pm_gs_niche_fac(j) / sum(clcl, pm_climate_class(j,clcl) * fm_ipcc_bef(clcl))
      * ( sum(ac, i52_land_nrf(j,ac) * pm_carbon_density_secdforest_eff("y1995",j,ac,"vegc")) * fm_aboveground_fraction("secdforest")
        + pcm_land(j,"primforest") * fm_carbon_density("y1995",j,"primforest","vegc") * fm_aboveground_fraction("primforest") )
    )
    / sum(cell(i,j), sum(ac, i52_land_nrf(j,ac)) + pcm_land(j,"primforest"))
    / sm_carbon_fraction
    / im_vol_conv(i)
  ;

  pm_lambda_nrf(i)$(i52_gs_curve_nrf(i) > 0) = f52_fra_gs("y1995",i,"nat_reg") / i52_gs_curve_nrf(i);

* Plantation wood multiplier (lambda): the carbon curve averaged over the initial plantation estate (module 32),
* so the standing estate reproduces FRA's growing stock per hectare.
  i52_gs_curve_pla_cell(j)$(sum(ac2, i52_land_pla(j,ac2)) > 0) =
    sum(ac2, i52_land_pla(j,ac2) * pm_carbon_density_plantation_ac("y1995",j,ac2,"vegc"))
    / sum(ac2, i52_land_pla(j,ac2));
  i52_gs_curve_pla(i)$(sum(cell(i,j), sum(ac, pm_land_plantation(j,ac))) > 0) =
    sum(cell(i,j)$(sum(clcl, fm_plant_clcl(j,clcl)) > 0),
      sum(ac, pm_land_plantation(j,ac))
      * i52_gs_curve_pla_cell(j)
      * pm_gs_niche_fac(j)
      / sum(clcl, fm_plant_clcl(j,clcl) * fm_ipcc_bef(clcl))
    )
    / sum(cell(i,j), sum(ac, pm_land_plantation(j,ac)))
    / sm_carbon_fraction
    * fm_aboveground_fraction("forestry")
    / im_vol_conv(i)
  ;

  i52_lambda_pla_reg(i)$(i52_gs_curve_pla(i) > 0) = f52_fra_gs("y1995",i,"plantation") / i52_gs_curve_pla(i);

* Other planted forest wood multiplier (lambda). The pool has no fixed harvest age, so the reference is the
* estate mean: the other_planted carbon curve weighted by the initial estate by age class (module 32).
  i52_gs_curve_opl(i)$(sum((cell(i,j),ac), i52_land_opl(j,ac)) > 0) =
    sum((cell(i,j), ac),
      i52_land_opl(j,ac)
      * pm_carbon_density_other_planted_ac("y1995",j,ac,"vegc")
      * pm_gs_niche_fac(j)
      / sum(clcl, pm_climate_class(j,clcl) * fm_ipcc_bef(clcl))
    )
    / sum((cell(i,j), ac), i52_land_opl(j,ac))
    / sm_carbon_fraction
    * fm_aboveground_fraction("secdforest")
    / im_vol_conv(i)
  ;

  pm_lambda_opl(i)$(i52_gs_curve_opl(i) > 0) = f52_fra_gs("y1995",i,"other_planted") / i52_gs_curve_opl(i);
* Fit of the initial planted estates where FRA measures the stock series: age shares exp(-rate x age) below the harvest
* age; per rate a multiplier meets the 1995 stock, and the rate with the smallest rms against the series is kept.
  i52_fit_unit("plant",t,j,ac)$(sum(clcl, fm_plant_clcl(j,clcl)) > 0) =
    pm_carbon_density_plantation_ac(t,j,ac,"vegc") * pm_gs_niche_fac(j)
    / sm_carbon_fraction * fm_aboveground_fraction("forestry")
    / (sum(clcl, fm_plant_clcl(j,clcl) * fm_ipcc_bef(clcl)) / sum(clcl, fm_plant_clcl(j,clcl)))
    / sum(cell(i,j), im_vol_conv(i));
  i52_fit_unit("oplant",t,j,ac) =
    pm_carbon_density_other_planted_ac(t,j,ac,"vegc") * pm_gs_niche_fac(j)
    / sm_carbon_fraction * fm_aboveground_fraction("secdforest")
    / sum(clcl, pm_climate_class(j,clcl) * fm_ipcc_bef(clcl))
    / sum(cell(i,j), im_vol_conv(i));
  i52_fit_rot("plant",j) = pm_rotation_cellular_estb("y1995",j);
  i52_fit_rot("oplant",j) = pm_rotation_oplant(j);
  i52_fit_area("plant",j) = sum(ac, pm_land_plantation(j,ac));
  i52_fit_area("oplant",j) = sum(ac, pm_land_other_planted(j,ac));
  i52_fit_fra("plant",t,i) = f52_fra_gs(t,i,"plantation");
  i52_fit_fra("oplant",t,i) = f52_fra_gs(t,i,"other_planted");
  i52_fit_cutvol(pool52,i) = 0;
  i52_fit_cutvol("plant",i) = pm_plant_harvest(i) / pm_removal_factor(i,"wood");
  i52_fit_reg(pool52,i) = 0;
  i52_fit_reg("plant",i)$(f52_fra_measured(i,"plantation") >= s52_fit_measured_shr AND pm_plant_harvest(i) > 0) = 1;
  i52_fit_reg("oplant",i)$(f52_fra_measured(i,"other_planted") >= s52_fit_measured_shr) = 1;
  i52_fit_reg(pool52,i)$(sum(t$(ord(t) = 1), i52_fit_fra(pool52,t,i)) = 0 OR sum(t$(ord(t) > 1), i52_fit_fra(pool52,t,i)) = 0
                         OR sum(cell(i,j), i52_fit_area(pool52,j)) = 0) = 0;
  s52_fit_end = smax(t$(sum((pool52,i), i52_fit_fra(pool52,t,i)) > 0), m_year(t));
  i52_fit_rate(rate52) = 0.01 * (ord(rate52) - 5);
  i52_fit_share(pool52,rate52,j,ac) = 0;
  i52_fit_share(pool52,rate52,j,ac)$(ac.off < i52_fit_rot(pool52,j)) =
    exp(-i52_fit_rate(rate52) * ac.off * 5) / sum(ac2$(ac2.off < i52_fit_rot(pool52,j)), exp(-i52_fit_rate(rate52) * ac2.off * 5));
* Multiplier and carbon lift as applied below: the multiplier up to the BEF, the lift above it (plantations per class).
  i52_bef_cap(clcl) = fm_ipcc_bef(clcl)$(s52_lambda_bef_cap = 1) + 1e9$(s52_lambda_bef_cap <> 1);
  p52_fit_eff(pool52,j) = 0;
  p52_fit_rms(pool52,i,rate52) = 0;
  loop(rate52$(sum((pool52,i), i52_fit_reg(pool52,i)) > 0),
    p52_fit_lo(pool52,i) = 0;
    p52_fit_hi(pool52,i) = 20;
    p52_fit_hi("plant",i)$(s52_lambda_bef_cap = 1) = smax(clcl, fm_ipcc_bef(clcl)) * s52_lift_max;
    p52_fit_hi("oplant",i)$(s52_lambda_bef_cap = 1) = i52_bef_avg(i) * s52_lift_max;
    loop(iter52,
      p52_fit_lam(pool52,i) = (p52_fit_lo(pool52,i) + p52_fit_hi(pool52,i)) / 2;
      p52_fit_eff("plant",j)$(sum(clcl, fm_plant_clcl(j,clcl)) > 0) =
        sum(clcl, fm_plant_clcl(j,clcl) * min(sum(cell(i,j), p52_fit_lam("plant",i)), i52_bef_cap(clcl)))
        * sum(clcl, fm_plant_clcl(j,clcl) * max(1, min(s52_lift_max, sum(cell(i,j), p52_fit_lam("plant",i)) / i52_bef_cap(clcl))))
        / sqr(sum(clcl, fm_plant_clcl(j,clcl)));
      p52_fit_eff("oplant",j) = sum(cell(i,j), p52_fit_lam("oplant",i));
      p52_fit_land(pool52,j,ac) = i52_fit_area(pool52,j) * i52_fit_share(pool52,rate52,j,ac);
      p52_fit_target(pool52,j) = i52_fit_area(pool52,j);
* the full period only with the final multiplier
      loop(t$(m_year(t) <= s52_fit_end AND (ord(t) = 1 OR ord(iter52) = card(iter52))),
        s52_fit_shift = m_yeardiff_forestry(t) / 5;
        p52_fit_prev(pool52,j,ac) = p52_fit_land(pool52,j,ac);
        p52_fit_land(pool52,j,ac) = 0;
        p52_fit_land(pool52,j,ac)$(ord(ac) > s52_fit_shift) = p52_fit_prev(pool52,j,ac-s52_fit_shift);
        p52_fit_land(pool52,j,"acx") = p52_fit_land(pool52,j,"acx") + sum(ac$(ord(ac) > card(ac) - s52_fit_shift), p52_fit_prev(pool52,j,ac));
        p52_fit_avail(pool52,i) = sum((cell(i,j),ac)$(ac.off >= i52_fit_rot(pool52,j)), p52_fit_land(pool52,j,ac) * p52_fit_eff(pool52,j) * i52_fit_unit(pool52,t,j,ac));
        p52_fit_cut(pool52,i) = 1;
        p52_fit_cut(pool52,i)$(i52_fit_cutvol(pool52,i) > 0 AND p52_fit_avail(pool52,i) > 0) =
          min(1, i52_fit_cutvol(pool52,i) * m_yeardiff_forestry(t) * sum((cell(i,j),ac), p52_fit_land(pool52,j,ac)) / p52_fit_avail(pool52,i));
        p52_fit_land(pool52,j,ac)$(ac.off >= i52_fit_rot(pool52,j)) = p52_fit_land(pool52,j,ac) * (1 - sum(cell(i,j), p52_fit_cut(pool52,i)));
* cut and new area enter the youngest class; a shrinking plantation estate is scaled
        p52_fit_tot(pool52,j) = sum(ac, p52_fit_land(pool52,j,ac));
        p52_fit_target("plant",j)$(sum(cell(i,j), pm_plant_area_index(t,i)) > 0) = i52_fit_area("plant",j) * sum(cell(i,j), pm_plant_area_index(t,i));
        p52_fit_land(pool52,j,ac)$(p52_fit_tot(pool52,j) > p52_fit_target(pool52,j)) = p52_fit_land(pool52,j,ac) * p52_fit_target(pool52,j) / p52_fit_tot(pool52,j);
        p52_fit_land(pool52,j,"ac0")$(p52_fit_tot(pool52,j) < p52_fit_target(pool52,j)) = p52_fit_land(pool52,j,"ac0") + p52_fit_target(pool52,j) - p52_fit_tot(pool52,j);
        p52_fit_gs(pool52,t,i)$(i52_fit_reg(pool52,i) = 1) =
          sum((cell(i,j),ac), p52_fit_land(pool52,j,ac) * p52_fit_eff(pool52,j) * i52_fit_unit(pool52,t,j,ac)) / sum((cell(i,j),ac), p52_fit_land(pool52,j,ac));
      );
      p52_fit_lo(pool52,i)$(sum(t$(ord(t) = 1), p52_fit_gs(pool52,t,i) - i52_fit_fra(pool52,t,i)) < 0) = p52_fit_lam(pool52,i);
      p52_fit_hi(pool52,i)$(sum(t$(ord(t) = 1), p52_fit_gs(pool52,t,i) - i52_fit_fra(pool52,t,i)) >= 0) = p52_fit_lam(pool52,i);
    );
    p52_fit_lambda(pool52,i,rate52) = p52_fit_lam(pool52,i);
    p52_fit_rms(pool52,i,rate52)$(i52_fit_reg(pool52,i) = 1) =
      sqrt(sum(t$(ord(t) > 1 AND i52_fit_fra(pool52,t,i) > 0), sqr(p52_fit_gs(pool52,t,i) / i52_fit_fra(pool52,t,i) - 1))
           / sum(t$(ord(t) > 1 AND i52_fit_fra(pool52,t,i) > 0), 1));
  );
  p52_fit_rmsmin(pool52,i) = smin(rate52, p52_fit_rms(pool52,i,rate52));
  i52_fit_best(pool52,i) = smin(rate52$(p52_fit_rms(pool52,i,rate52) = p52_fit_rmsmin(pool52,i)), ord(rate52))$(i52_fit_reg(pool52,i) = 1);
  put_utility "log" / "Fit of the initial estate of the planted pools (age rate per yr and multiplier and relative rms):";
  loop((pool52,i)$(i52_fit_reg(pool52,i) = 1),
    put_utility "log" / "  " pool52.tl:7 i.tl:4 sum(rate52$(ord(rate52) = i52_fit_best(pool52,i)), i52_fit_rate(rate52)):6:2
      sum(rate52$(ord(rate52) = i52_fit_best(pool52,i)), p52_fit_lambda(pool52,i,rate52)):8:3 p52_fit_rmsmin(pool52,i):7:3;
  );
  loop((pool52,i)$(i52_fit_best(pool52,i) = 1 OR i52_fit_best(pool52,i) = card(rate52)),
    put_utility "log" / "  not applied for " pool52.tl:7 i.tl:4 "(rate at the edge of the candidate range)";
  );
  i52_fit_reg(pool52,i)$(i52_fit_best(pool52,i) = 1 OR i52_fit_best(pool52,i) = card(rate52)) = 0;
* the fitted estates follow the FRA series up to its last year, so their stocking degree (module 32) starts after it
  pm_fit_plant(t_all,j)$(m_year(t_all) <= s52_fit_end) = sum(cell(i,j), i52_fit_reg("plant",i));
  pm_fit_oplant(t_all,j)$(m_year(t_all) <= s52_fit_end) = sum(cell(i,j), i52_fit_reg("oplant",i));
  i52_fit_lambda(pool52,i) = sum(rate52$(ord(rate52) = i52_fit_best(pool52,i)), p52_fit_lambda(pool52,i,rate52))$(i52_fit_reg(pool52,i) = 1);
  pm_plant_ageshare(j,ac) = sum((cell(i,j),rate52)$(i52_fit_reg("plant",i) = 1 AND ord(rate52) = i52_fit_best("plant",i)), i52_fit_share("plant",rate52,j,ac));
  pm_oplant_ageshare(j,ac) = sum((cell(i,j),rate52)$(i52_fit_reg("oplant",i) = 1 AND ord(rate52) = i52_fit_best("oplant",i)), i52_fit_share("oplant",rate52,j,ac));
  pm_lambda_opl(i)$(i52_fit_reg("oplant",i) = 1) = i52_fit_lambda("oplant",i);

* Carbon lift: where the fitted multiplier exceeds the BEF the estate holds more above-ground carbon than the curve
* gives; curve and thinning yield are raised by the ratio (at most s52_lift_max).
  i52_lift_opl(i) = 1;
  i52_lift_opl(i)$(s52_lambda_bef_cap = 1 AND i52_fit_reg("oplant",i) = 1 AND pm_lambda_opl(i) > i52_bef_avg(i)) =
    min(s52_lift_max, pm_lambda_opl(i) / i52_bef_avg(i));
  pm_carbon_density_other_planted_ac(t_all,j,ac,"vegc") = pm_carbon_density_other_planted_ac(t_all,j,ac,"vegc") * sum(cell(i,j), i52_lift_opl(i));
  pm_thin_yield_oplant(t_all,j,ac) = pm_thin_yield_oplant(t_all,j,ac) * sum(cell(i,j), i52_lift_opl(i));
  pm_lambda_opl(i)$(i52_lift_opl(i) > 1) = pm_lambda_opl(i) / i52_lift_opl(i);
  pm_lambda_opl(i)$(i52_lift_opl(i) > 1 AND i52_lift_opl(i) < s52_lift_max) = i52_bef_avg(i);
  loop(i$(i52_lift_opl(i) > 1),
    put_utility "log" / "  other planted carbon lift in " i.tl:3 ": " i52_lift_opl(i):8:3;
  );

* Cap lambda at the biomass expansion factor (BEF): lambda > BEF would harvest more stemwood than the
* stand aboveground biomass holds. It occurs where the FRA growing-stock target exceeds the LPJmL biomass
* (e.g. arid or intensively managed forest regions). The hard cap enforces this physical limit; the capped
* regions then no longer reproduce FRA GS.
  if(s52_lambda_bef_cap = 1,
    loop(i$(pm_lambda_nrf(i) > i52_bef_avg(i)),
      put_utility "log" / "  lambda_nrf capped at BEF in " i.tl:3 ": " pm_lambda_nrf(i):8:3 " -> " i52_bef_avg(i):8:3;
    );
    loop(i$(i52_lambda_pla_reg(i) > i52_bef_pla(i)),
      put_utility "log" / "  lambda_pla capped at BEF in " i.tl:3 ": " i52_lambda_pla_reg(i):8:3 " -> " i52_bef_pla(i):8:3;
    );
    loop(i$(pm_lambda_opl(i) > i52_bef_avg(i)),
      put_utility "log" / "  lambda_opl capped at BEF in " i.tl:3 ": " pm_lambda_opl(i):8:3 " -> " i52_bef_avg(i):8:3;
    );
    pm_lambda_nrf(i)$(pm_lambda_nrf(i) > i52_bef_avg(i)) = i52_bef_avg(i);
    i52_lambda_pla_reg(i)$(i52_lambda_pla_reg(i) > i52_bef_pla(i)) = i52_bef_pla(i);
    pm_lambda_opl(i)$(pm_lambda_opl(i) > i52_bef_avg(i)) = i52_bef_avg(i);
  );

* Plantation multiplier per climate class: FAO 2006 stand stock at the rotation over the curve's stock there, capped at
* the class BEF; classes without a value keep the regional FRA multiplier.
  i52_gs_rot_pla_cell(j)$(i52_fit_area("plant",j) > 0) = sum((t,ac)$(ord(t) = 1 AND ac.off = pm_rotation_cellular_estb("y1995",j)), i52_fit_unit("plant",t,j,ac));
  i52_gs_rot_pla(clcl)$(sum(j, sum(ac, pm_land_plantation(j,ac)) * fm_plant_clcl(j,clcl)) > 0) =
    sum(j, sum(ac, pm_land_plantation(j,ac)) * fm_plant_clcl(j,clcl) * i52_gs_rot_pla_cell(j))
    / sum(j, sum(ac, pm_land_plantation(j,ac)) * fm_plant_clcl(j,clcl));
  i52_lambda_pla_clcl(clcl) = 0;
  i52_lambda_pla_clcl(clcl)$(f52_plant_yield(clcl) > 0 AND i52_gs_rot_pla(clcl) > 0) = f52_plant_yield(clcl) / i52_gs_rot_pla(clcl);
  i52_lambda_pla_clcl(clcl)$(s52_lambda_bef_cap = 1 AND i52_lambda_pla_clcl(clcl) > fm_ipcc_bef(clcl)) = fm_ipcc_bef(clcl);
* Per region and class where national statistics give a stand yield: that yield over the stand stock at the region's rotation,
* pooled over the region's cells of the class, capped at the class BEF; elsewhere the global class value.
  i52_plant_yield_rc(i,clcl) = 0;
  i52_plant_yield_rc(i,clcl)$(f52_plant_yield_reg(i,clcl) > 0) = f52_plant_yield_reg(i,clcl);
  i52_gs_rot_pla_rc(i,clcl)$(sum(cell(i,j), sum(ac, pm_land_plantation(j,ac)) * fm_plant_clcl(j,clcl)) > 0) =
    sum(cell(i,j), sum(ac, pm_land_plantation(j,ac)) * fm_plant_clcl(j,clcl) * i52_gs_rot_pla_cell(j))
    / sum(cell(i,j), sum(ac, pm_land_plantation(j,ac)) * fm_plant_clcl(j,clcl));
* Regions with a fitted initial estate: the regional multiplier of the fit in every class.
  i52_plant_yield_rc(i,clcl)$(i52_fit_reg("plant",i) = 1 AND i52_gs_rot_pla_rc(i,clcl) > 0) = i52_fit_lambda("plant",i) * i52_gs_rot_pla_rc(i,clcl);
  i52_lambda_pla_rc(i,clcl) = i52_lambda_pla_clcl(clcl);
  i52_lambda_pla_rc(i,clcl)$(i52_plant_yield_rc(i,clcl) > 0 AND i52_gs_rot_pla_rc(i,clcl) > 0) = i52_plant_yield_rc(i,clcl) / i52_gs_rot_pla_rc(i,clcl);
* Carbon lift: where a regional stand yield needs a multiplier above the class BEF the stand holds more above-ground
* carbon than the curve gives; the plantation carbon of the cell is raised by the ratio (at most s52_lift_max), class-share weighted.
  i52_lift_pla_rc(i,clcl) = 1;
  i52_lift_pla_rc(i,clcl)$(s52_lambda_bef_cap = 1 AND i52_plant_yield_rc(i,clcl) > 0 AND i52_lambda_pla_rc(i,clcl) > fm_ipcc_bef(clcl)) =
    min(s52_lift_max, i52_lambda_pla_rc(i,clcl) / fm_ipcc_bef(clcl));
  i52_lift_pla(j) = 1;
  i52_lift_pla(j)$(sum(clcl, fm_plant_clcl(j,clcl)) > 0) =
    sum(clcl, fm_plant_clcl(j,clcl) * sum(cell(i,j), i52_lift_pla_rc(i,clcl))) / sum(clcl, fm_plant_clcl(j,clcl));
  pm_carbon_density_plantation_ac(t_all,j,ac,"vegc") = pm_carbon_density_plantation_ac(t_all,j,ac,"vegc") * i52_lift_pla(j);
  loop((i,clcl)$(i52_lift_pla_rc(i,clcl) > 1),
    put_utility "log" / "  plantation carbon lift in " i.tl:4 clcl.tl:4 ": " i52_lift_pla_rc(i,clcl):8:3;
  );
  i52_lambda_pla_rc(i,clcl)$(s52_lambda_bef_cap = 1 AND i52_lambda_pla_rc(i,clcl) > fm_ipcc_bef(clcl)) = fm_ipcc_bef(clcl);
  pm_lambda_pla(j) = sum(cell(i,j), i52_lambda_pla_reg(i));
  pm_lambda_pla(j)$(sum(clcl, fm_plant_clcl(j,clcl)) > 0) =
    sum(clcl, fm_plant_clcl(j,clcl) * sum(cell(i,j), i52_lambda_pla_rc(i,clcl)$(i52_lambda_pla_rc(i,clcl) > 0)
      + i52_lambda_pla_reg(i)$(i52_lambda_pla_rc(i,clcl) = 0)))
    / sum(clcl, fm_plant_clcl(j,clcl));
  put_utility "log" / "Plantation multiplier per region and class (stand yield, curve stock at the rotation in m3/ha, multiplier):";
  loop((i,clcl)$(i52_gs_rot_pla_rc(i,clcl) > 0 AND i52_plant_yield_rc(i,clcl) > 0),
    put_utility "log" / "  " i.tl:4 clcl.tl:4 i52_plant_yield_rc(i,clcl):7:0 i52_gs_rot_pla_rc(i,clcl):8:1 i52_lambda_pla_rc(i,clcl):8:3;
  );
  put_utility "log" / "Plantation multiplier per climate class (FAO 2006 stand stock at the rotation, m3/ha):";
  put_utility "log" / "  class  FAO   curve   lambda";
  loop(clcl$(i52_lambda_pla_clcl(clcl) > 0),
    put_utility "log" / "  " clcl.tl:4 f52_plant_yield(clcl):7:0 i52_gs_rot_pla(clcl):8:1 i52_lambda_pla_clcl(clcl):8:3;
  );

* Log wood-multiplier (lambda) calibration to FRA 2025
  put_utility "log" / "Wood multiplier (lambda) calibration to FRA 2025 (m3/ha):";
  put_utility "log" / "         NRF (nat.forest)               plantation                 other planted";
  put_utility "log" / "     target   curve GS  lambda     target   curve GS  lambda     target   curve GS  lambda";
  loop(i,
    put_utility "log" / "  " i.tl:3 f52_fra_gs("y1995",i,"nat_reg"):8:1 i52_gs_curve_nrf(i):8:1 pm_lambda_nrf(i):8:3 "  " f52_fra_gs("y1995",i,"plantation"):8:1 i52_gs_curve_pla(i):8:1 i52_lambda_pla_reg(i):8:3 "  " f52_fra_gs("y1995",i,"other_planted"):8:1 i52_gs_curve_opl(i):8:1 pm_lambda_opl(i):8:3;
  );

);

*** Plantation thinning on the final curve, temperate and boreal classes only (tropical and arid plantations are short-rotation
*** pulpwood); module 32 applies it from half the rotation to the rotation.
p52_plant_thin_shr(j) = 0;
p52_plant_thin_shr(j)$(sum(clcl, fm_plant_clcl(j,clcl)) > 0) =
  sum(clcl$(not clcl_trop(clcl) AND f52_thin_min_age(clcl) < 5 * (card(ac) - 2)), fm_plant_clcl(j,clcl)) / sum(clcl, fm_plant_clcl(j,clcl));
pm_thin_yield_plant(t_all,j,ac) = 0;
pm_thin_yield_plant(t_all,j,ac)$(ord(ac) < card(ac)) = s52_thin_share * p52_plant_thin_shr(j)
  * max(0, pm_carbon_density_plantation_ac(t_all,j,ac+1,"vegc") - pm_carbon_density_plantation_ac(t_all,j,ac,"vegc")) / 5;
