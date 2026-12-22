*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

* ### nl_fix ###
* Fix variables of nonlinear terms for the linear solve
* Application rate and land-kept share are fixed to their previous values.
* The fix values for stock and yield response are calculated for the current
* time step, so that both equations hold for the fixed values: the stock
* follows from the fixed share and application rate through
* q63_biochar_stock_area, and the response from the stock through
* q63_yld_response_biochar.
v63_biochar_app_rate_area.fx(j,bcland63)  = max(v63_biochar_app_rate_area.lo(j,bcland63), min(v63_biochar_app_rate_area.up(j,bcland63), v63_biochar_app_rate_area.l(j,bcland63)));
v63_biochar_land_share.fx(j,bcland63)     = max(v63_biochar_land_share.lo(j,bcland63), min(v63_biochar_land_share.up(j,bcland63), v63_biochar_land_share.l(j,bcland63)));
v63_biochar_stock_area.fx(j,bcland63)     = sum(ct, p63_biochar_stock_decay_step(ct))
                                            * v63_biochar_land_share.l(j,bcland63)
                                            * pc63_biochar_stock_area(j,bcland63)
                                            + v63_biochar_app_rate_area.l(j,bcland63) * m_timestep_length;
vm_yld_response_biochar.fx(j)$(v63_biochar_stock_area.l(j,"crop") + i63_yield_response_k(j) > 0)
                                          = 1
                                            + i63_yield_response_max(j)
                                            * v63_biochar_stock_area.l(j,"crop")
                                            / (v63_biochar_stock_area.l(j,"crop") + i63_yield_response_k(j));
