*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

* Starting values for the first solve: regional livestock production (1995 level set in module 70)
* split to clusters. Monogastrics follow the urban area share as in q71_prod_mon_liv; ruminants follow
* the 1995 pasture biomass (area times yield), since forage cannot be traded between clusters (q71_feed_rum_liv).
if (ord(t) = 1,
  vm_prod.l(j,kli_mon) = sum(cell(i,j), i71_urban_area_share(j) * vm_prod_reg.l(i,kli_mon));
  vm_prod.l(j,kli_rum) = sum(cell(i,j), vm_prod_reg.l(i,kli_rum)
                         * pm_land_start(j,"past") * pm_yields_semi_calib(j,"pasture","rainfed")
                         / max(10**(-6), sum(cell2(i,j3), pm_land_start(j3,"past")
                                                          * pm_yields_semi_calib(j3,"pasture","rainfed"))));
);
