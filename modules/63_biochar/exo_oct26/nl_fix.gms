*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

* ### nl_fix ###
* Fix variables of nonlinear terms to their current values for the linear solve
v63_biochar_app_rate_area.fx(j,bcland63)  = max(v63_biochar_app_rate_area.lo(j,bcland63), min(v63_biochar_app_rate_area.up(j,bcland63), v63_biochar_app_rate_area.l(j,bcland63)));
v63_biochar_land_share.fx(j,bcland63)     = max(v63_biochar_land_share.lo(j,bcland63), min(v63_biochar_land_share.up(j,bcland63), v63_biochar_land_share.l(j,bcland63)));
v63_biochar_stock_area.fx(j,bcland63)     = max(v63_biochar_stock_area.lo(j,bcland63), min(v63_biochar_stock_area.up(j,bcland63), v63_biochar_stock_area.l(j,bcland63)));
vm_yld_response_biochar.fx(j)             = max(vm_yld_response_biochar.lo(j), min(vm_yld_response_biochar.up(j), vm_yld_response_biochar.l(j)));
