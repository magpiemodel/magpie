*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

equations
 q38_cost_prod_labor(i)            Regional labor input costs for crop production (mio USD17MER)
 q38_cost_prod_capital(i)          Regional capital input costs for crop production (mio USD17MER)
 q38_investment_immobile(j,kcr)    Cellular immobile investments into farm capital   (mio USD17MER)
 q38_investment_mobile(j)          Cellular mobile investments into farm capital   (mio USD17MER)
 q38_labor_share_target(j)         Enforces minimum labor cost share out of factor costs (1)
 q38_prod_tech(j,kcr)              Production as sum over the techniques of the CES (mio. tDM per yr)
;

positive variables
 vm_cost_prod_crop(i,factors)          Regional factor costs of capital and labor for crop production  (mio USD17MER  per yr)
 v38_investment_immobile(j,kcr)        Investment costs in immobile farm capital (mio USD17MER per yr)
 v38_investment_mobile(j)              Investment costs in mobile farm capital (mio USD17MER per yr)
 v38_prod_tech(j,kcr,tech38)           Production by technique of the CES (mio. tDM per yr)
;

parameters
 p38_labor_need(t,i,kcr)               Labor input costs per unit of output (USD17MER per ton DM)
 p38_capital_need(t,i,kcr,mobil38)     Capital requirements per unit of output (USD17MER per ton DM)
 p38_capital_immobile(t,j,kcr)         Preexisting immobile capital stocks before investment (mio USD17MER)
 p38_capital_mobile(t,j)               Preexisting mobile capital stocks before investment (mio USD17MER)

 p38_capital_cost_shares_iso(t,iso)    Capital shares of factor costs on iso level (1)
 p38_capital_share_calibration(iso)    Summation factor used to calibrate calculated capital shares with historical values (1)
 pm_factor_cost_shares(t,i,factors)    Capital and labor shares of factor costs on regional level (1) 
 p38_min_labor_share(t,j)              Minimum labor share out of labor plus capital needed (1)

 i38_ces_shr(j,kcr)                    Share parameter for CES function (1)
 i38_ces_scale(j,kcr)                  Scaling factor for total factor productivity (1)
 
 p38_intr_depr(t,i)                    Factor from interest and depreciation rate (1)

 i38_fac_req(t_all,i,kcr)              Factor requirements (USD17MER per tDM)

 p38_labor_eff(j)                      Labor efficiency from labor productivity and wages (1)
 p38_tech_pos(tech38)                  Position of the technique in its grid (1)
 p38_kl_ratio(j,kcr,tech38)            Capital per efficiency-weighted labor hour of the technique (USD17MER per hour)
 p38_tech_labor(j,kcr,tech38)          Labor need per unit of output of the technique (hours per ton DM)
 p38_tech_capital(j,kcr,tech38)        Capital need per unit of output of the technique (USD17MER per ton DM)
 p38_tech_on(j,kcr,tech38)             Technique available within the bounds of labor and capital need (1)
 p38_labor_min(j,kcr)                  Labor need at the upper bound of capital need (hours per ton DM)
 p38_laborhours_start(j,kcr)           Labor need per unit of output at the start point (hours per ton DM)
 p38_capital_start(j,kcr)              Capital need per unit of output at the start point (USD17MER per ton DM)

 o38_laborhours_need(t,j,kcr)          Labor need per unit of output averaged over techniques (hours per ton DM)
 o38_capital_need(t,j,kcr,mobil38)     Capital need per unit of output averaged over techniques (USD17MER per ton DM)
;

scalars
 s38_ces_elast_par                      Elasticity parameter for CES function (1)
;

*#################### R SECTION START (OUTPUT DECLARATIONS) ####################
parameters
 ov_cost_prod_crop(t,i,factors,type)     Regional factor costs of capital and labor for crop production  (mio USD17MER  per yr)
 ov38_investment_immobile(t,j,kcr,type)  Investment costs in immobile farm capital (mio USD17MER per yr)
 ov38_investment_mobile(t,j,type)        Investment costs in mobile farm capital (mio USD17MER per yr)
 ov38_prod_tech(t,j,kcr,tech38,type)     Production by technique of the CES (mio. tDM per yr)
 oq38_cost_prod_labor(t,i,type)          Regional labor input costs for crop production (mio USD17MER)
 oq38_cost_prod_capital(t,i,type)        Regional capital input costs for crop production (mio USD17MER)
 oq38_investment_immobile(t,j,kcr,type)  Cellular immobile investments into farm capital   (mio USD17MER)
 oq38_investment_mobile(t,j,type)        Cellular mobile investments into farm capital   (mio USD17MER)
 oq38_labor_share_target(t,j,type)       Enforces minimum labor cost share out of factor costs (1)
 oq38_prod_tech(t,j,kcr,type)            Production as sum over the techniques of the CES (mio. tDM per yr)
;
*##################### R SECTION END (OUTPUT DECLARATIONS) #####################
