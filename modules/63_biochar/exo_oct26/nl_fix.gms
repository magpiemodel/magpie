*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

* ### nl_fix ###
* Fix the nonlinear terms of this module for the linear solve to their values
* from the previous time step. Stock and yield response follow from them
* through q63_biochar_stock_area and q63_yld_response_biochar, with the yield
* response precalculated in presolve.gms because 14_yields reads it.
v63_biochar_app_rate_area.fx(j,bcland63) = v63_biochar_app_rate_area.l(j,bcland63);
v63_biochar_land_share.fx(j,bcland63)    = v63_biochar_land_share.l(j,bcland63);
vm_yld_response_biochar.fx(j)            = pm_biochar_yld_response_lin(j);
