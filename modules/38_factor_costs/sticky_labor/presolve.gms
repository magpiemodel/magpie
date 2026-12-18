*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

* choosing between regional (+time dependent) or global (from 2005) factor requirements
$if "%c38_fac_req%" == "glo" i38_fac_req(t,i,kcr) = f38_fac_req(kcr);
$if "%c38_fac_req%" == "reg" i38_fac_req(t,i,kcr) = f38_fac_req_fao_reg(t,i,kcr);

* factor requirements are kept constant before 1995 and after the last historical year
if (m_year(t)<=1995,
 i38_fac_req(t,i,kcr) = i38_fac_req("y1995",i,kcr);
elseif m_year(t) > sum(t_past$(ord(t_past) eq card(t_past)), m_year(t_past)),
 i38_fac_req(t,i,kcr) = sum(t_past$(ord(t_past) eq card(t_past)), i38_fac_req(t_past,i,kcr));
);

p38_labor_need(t,i,kcr) = i38_fac_req(t,i,kcr)  * pm_factor_cost_shares(t,i,"labor");
p38_capital_need(t,i,kcr,"mobile") = i38_fac_req(t,i,kcr) * pm_factor_cost_shares(t,i,"capital") / (pm_interest(t,i)+s38_depreciation_rate) * (1-s38_immobile);
p38_capital_need(t,i,kcr,"immobile") = i38_fac_req(t,i,kcr)  * pm_factor_cost_shares(t,i,"capital") / (pm_interest(t,i)+s38_depreciation_rate) * s38_immobile;

* minimum labor share based on target and adjustment factor
if (m_year(t) <= s38_startyear_labor_substitution,
  p38_min_labor_share(t,j) = 0;
elseif m_year(t) <= s38_targetyear_labor_share,
  p38_min_labor_share(t,j) = sum(cell(i,j),
        max(pm_factor_cost_shares(t,i,"labor"), pm_factor_cost_shares(t,i,"labor") + 
        ((m_year(t)-s38_startyear_labor_substitution)/(s38_targetyear_labor_share-s38_startyear_labor_substitution) *
        (s38_target_fulfillment * (s38_target_labor_share - sum(t2$(m_year(t2) = s38_targetyear_labor_share),
                                                                pm_factor_cost_shares(t2,i,"labor")))))));
else 
  p38_min_labor_share(t,j)$(sum(t2$(m_year(t2) = s38_targetyear_labor_share), 
                                sum(cell(i,j), pm_factor_cost_shares(t2,i,"labor"))) <= s38_target_labor_share) 
                    =  sum(t2$(m_year(t2) = s38_targetyear_labor_share), p38_min_labor_share(t2,j));
  p38_min_labor_share(t,j)$(sum(t2$(m_year(t2) = s38_targetyear_labor_share),
                                sum(cell(i,j), pm_factor_cost_shares(t2,i,"labor"))) > s38_target_labor_share)  
                    =  max(sum(cell(i,j), pm_factor_cost_shares(t,i,"labor")), s38_target_labor_share);
);

* overwrite with 0 in case target labor share is 0 (i.e. off)
if (s38_target_labor_share = 0,
  p38_min_labor_share(t,j) = 0;
);


*** Variable labor costs BEGIN

* baseline laborhours need and capital need
p38_laborhours_start(j,kcr) = sum(cell(i,j), p38_labor_need(t,i,kcr) / pm_hourly_costs(t,i,"baseline"));
p38_capital_start(j,kcr) = sum((cell(i,j),mobil38), p38_capital_need(t,i,kcr,mobil38));

* update CES parameters (calibrating to baseline labor and capital needs):
* The calibration assumes the full annuity price of capital (p38_intr_depr) and the baseline wage. The resulting
* labor and capital needs are therefore only the cost-minimizing choice at these prices. They can change in the
* optimization with any change in the effective prices of labor or capital (e.g. productivity change due to heat 
* stress or wage changes, or capital that is already available from previous investments).
i38_ces_shr(j,kcr) = sum(cell(i,j), (p38_intr_depr(t,i) * p38_capital_start(j,kcr)**(1 + s38_ces_elast_par)) / (p38_intr_depr(t,i) * p38_capital_start(j,kcr)**(1 + s38_ces_elast_par) + pm_hourly_costs(t,i,"baseline") * p38_laborhours_start(j,kcr)**(1 + s38_ces_elast_par)));
i38_ces_scale(j,kcr) = sum(cell(i,j), 1/([i38_ces_shr(j,kcr) * p38_capital_start(j,kcr)**(-s38_ces_elast_par) + (1 - i38_ces_shr(j,kcr)) * p38_laborhours_start(j,kcr)**(-s38_ces_elast_par)]**(-1/s38_ces_elast_par)));

* in case of labor share target: start point from assuming that the regional target shares would be enforced in each cell
if ((m_year(t) > s38_startyear_labor_substitution) and (s38_target_labor_share <> 0),
  p38_laborhours_start(j,kcr) =  sum(cell(i,j), (1/i38_ces_scale(j,kcr)) * (i38_ces_shr(j,kcr) * (((1-p38_min_labor_share(t,j))*pm_hourly_costs(t,i,"scenario"))/(p38_min_labor_share(t,j)*(pm_interest(t,i)+s38_depreciation_rate)))**(-s38_ces_elast_par) +
                                                                            (1-i38_ces_shr(j,kcr)) * (pm_labor_prod(t,j) * pm_productivity_gain_from_wages(t,i))**(-s38_ces_elast_par))**(1/s38_ces_elast_par));
  p38_capital_start(j,kcr) = sum(cell(i,j), ((1-p38_min_labor_share(t,j))*p38_laborhours_start(j,kcr)*pm_hourly_costs(t,i,"scenario")) / (p38_min_labor_share(t,j)*(pm_interest(t,i)+s38_depreciation_rate)));
);

* techniques on the CES isoquant (see equations)
p38_tech_labor(j,kcr,tech38) = 0;
p38_tech_capital(j,kcr,tech38) = 0;
p38_labor_min(j,kcr) = 0;
p38_labor_eff(j) = sum(cell(i,j), pm_labor_prod(t,j) * pm_productivity_gain_from_wages(t,i));
* start: capital at its start level, labor from the CES
p38_tech_capital(j,kcr,"start") = p38_capital_start(j,kcr);
p38_tech_labor(j,kcr,"start")$(p38_tech_capital(j,kcr,"start") > 0
    AND i38_ces_scale(j,kcr)**s38_ces_elast_par > i38_ces_shr(j,kcr) * p38_tech_capital(j,kcr,"start")**(-s38_ces_elast_par))
  = ((i38_ces_scale(j,kcr)**s38_ces_elast_par - i38_ces_shr(j,kcr) * p38_tech_capital(j,kcr,"start")**(-s38_ces_elast_par))
     / (1 - i38_ces_shr(j,kcr)))**(-1 / s38_ces_elast_par) / p38_labor_eff(j);
* price points: cost minimum at the current price ratio of an efficiency-weighted hour to capital, times range**position
p38_kl_ratio(j,kcr,tech38_p) = sum(cell(i,j), (i38_ces_shr(j,kcr) / (1 - i38_ces_shr(j,kcr))
    * pm_hourly_costs(t,i,"scenario") / (p38_labor_eff(j) * p38_intr_depr(t,i))
    * s38_tech_range**p38_tech_pos(tech38_p))**(1 / (1 + s38_ces_elast_par)));
p38_tech_labor(j,kcr,tech38_p) = ((i38_ces_shr(j,kcr) * p38_kl_ratio(j,kcr,tech38_p)**(-s38_ces_elast_par)
    + 1 - i38_ces_shr(j,kcr)) / i38_ces_scale(j,kcr)**s38_ces_elast_par)**(1 / s38_ces_elast_par) / p38_labor_eff(j);
p38_tech_capital(j,kcr,tech38_p) = p38_kl_ratio(j,kcr,tech38_p) * p38_tech_labor(j,kcr,tech38_p) * p38_labor_eff(j);
* capital-rich points (capital below the existing stocks is free): labor equally spaced from the most capital-rich
* price point down to the labor need at the upper bound of capital need (10 times the start)
p38_labor_min(j,kcr)$(i38_ces_scale(j,kcr)**s38_ces_elast_par
    > i38_ces_shr(j,kcr) * (10 * p38_capital_start(j,kcr))**(-s38_ces_elast_par))
  = ((i38_ces_scale(j,kcr)**s38_ces_elast_par
      - i38_ces_shr(j,kcr) * (10 * p38_capital_start(j,kcr))**(-s38_ces_elast_par))
     / (1 - i38_ces_shr(j,kcr)))**(-1 / s38_ces_elast_par) / p38_labor_eff(j);
p38_tech_labor(j,kcr,tech38_k)$(p38_labor_min(j,kcr) > 0)
  = smin(tech38_p, p38_tech_labor(j,kcr,tech38_p))
    - p38_tech_pos(tech38_k) * (smin(tech38_p, p38_tech_labor(j,kcr,tech38_p)) - p38_labor_min(j,kcr));
p38_tech_capital(j,kcr,tech38_k)$(p38_tech_labor(j,kcr,tech38_k) > 0
    AND i38_ces_scale(j,kcr)**s38_ces_elast_par
        > (1 - i38_ces_shr(j,kcr)) * (p38_labor_eff(j) * p38_tech_labor(j,kcr,tech38_k))**(-s38_ces_elast_par))
  = ((i38_ces_scale(j,kcr)**s38_ces_elast_par
      - (1 - i38_ces_shr(j,kcr)) * (p38_labor_eff(j) * p38_tech_labor(j,kcr,tech38_k))**(-s38_ces_elast_par))
     / i38_ces_shr(j,kcr))**(-1 / s38_ces_elast_par);
* available within 0.1 to 10 times the start labor and capital need (relative tolerance 1e-6), from
* s38_startyear_labor_substitution on; the start point always
p38_tech_on(j,kcr,tech38) = 0;
if (m_year(t) > s38_startyear_labor_substitution,
  p38_tech_on(j,kcr,tech38)$(p38_tech_labor(j,kcr,tech38) > 0 AND p38_tech_capital(j,kcr,tech38) > 0
      AND p38_tech_labor(j,kcr,tech38) >= 0.1 * p38_laborhours_start(j,kcr) * (1 - 1e-6)
      AND p38_tech_labor(j,kcr,tech38) <= 10 * p38_laborhours_start(j,kcr) * (1 + 1e-6)
      AND p38_tech_capital(j,kcr,tech38) >= 0.1 * p38_capital_start(j,kcr) * (1 - 1e-6)
      AND p38_tech_capital(j,kcr,tech38) <= 10 * p38_capital_start(j,kcr) * (1 + 1e-6)) = 1;
);
p38_tech_on(j,kcr,"start")$(p38_tech_labor(j,kcr,"start") > 0) = 1;
* points equal to the start point are dropped (no duplicate columns)
p38_tech_on(j,kcr,tech38)$(not sameas(tech38,"start") AND p38_tech_on(j,kcr,"start")
    AND abs(p38_tech_labor(j,kcr,tech38) - p38_tech_labor(j,kcr,"start")) <= 1e-6 * p38_tech_labor(j,kcr,"start")
    AND abs(p38_tech_capital(j,kcr,tech38) - p38_tech_capital(j,kcr,"start")) <= 1e-6 * p38_tech_capital(j,kcr,"start")) = 0;
if (sum((j,kcr)$(sum(tech38, p38_tech_on(j,kcr,tech38)) = 0), 1) > 0,
  abort "No CES technique within the bounds of labor and capital need for some cell and crop";
);
v38_prod_tech.l(j,kcr,tech38) = 0;
v38_prod_tech.l(j,kcr,"start")$p38_tech_on(j,kcr,"start") = vm_prod.l(j,kcr);

*** Variable labor costs END

if (ord(t) = 1,

*' Estimate capital stock based on capital remuneration. We assume that in 1994 and 1995 production is the same and the stocks gets depreciated from 1994.
  p38_capital_immobile(t,j,kcr)    = sum(cell(i,j), p38_capital_need(t,i,kcr,"immobile")*pm_prod_init(j,kcr))*(1-s38_depreciation_rate);
  p38_capital_mobile(t,j)    = sum((cell(i,j),kcr), p38_capital_need(t,i,kcr,"mobile")*pm_prod_init(j,kcr))*(1-s38_depreciation_rate);

else

*' Update of existing stocks

    p38_capital_immobile(t,j,kcr)=p38_capital_immobile(t,j,kcr)*(1-s38_depreciation_rate)**(m_timestep_length);
    p38_capital_mobile(t,j)=p38_capital_mobile(t,j)*(1-s38_depreciation_rate)**(m_timestep_length);

    );
