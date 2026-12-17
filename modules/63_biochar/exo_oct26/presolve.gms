*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de


* Calculate decay of biochar soil stocks over time, depending on the time-step m_timestep_length
p63_biochar_stock_decay_step(t) = s63_biochar_stock_decay_yr**m_timestep_length;

*' Start values for the first time step: with a zero biochar soil stock, the
*' yield response to biochar (q63_yld_response_biochar) equals one, and zero
*' stock times land area equals zero stock mass. Without these start values,
*' all levels start at zero, which violates the yield response equation at the
*' starting point and can keep the solver from finding a feasible solution.
*' Later time steps are warm started from the previous solution.
if(ord(t) = 1,
  vm_yld_response_biochar.l(j) = 1;
  v63_biochar_stock_area.l(j,bcland63) = pc63_biochar_stock_area(j,bcland63);
  v63_biochar_land_share.l(j,bcland63) = 1;
);
