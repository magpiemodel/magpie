*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

* Regional ruminant production of the previous time step; historical production in the first time step
p71_prod_reg_prev(i,kli_rum) = vm_prod_reg.l(i,kli_rum);
p71_prod_reg_prev(i,kli_rum)$(ord(t) = 1) = im_hist_prod_livst(t,i,kli_rum);

* Balance flow per unit of p71_prod_reg_prev for q71_feed_balanceflow_lp:
* current input balance flow plus the endogenous part (scavenging) of the previous time step.
* Regions without production of a ruminant type with balance flow use q71_feed_balanceflow_lp_reg instead.
p71_prev_prod(i) = 1;
p71_prev_prod(i)$(sum(kli_rum$(p71_prod_reg_prev(i,kli_rum) <= 10**(-6)
    AND sum(kforage, fm_feed_balanceflow(t,i,kli_rum,kforage)) + p71_bf_endo(i,kli_rum) <> 0), 1) > 0) = 0;
p71_bf_rate(i,kli_rum) = 0;
p71_bf_rate(i,kli_rum)$(p71_prod_reg_prev(i,kli_rum) > 10**(-6)) =
  (sum(kforage, fm_feed_balanceflow(t,i,kli_rum,kforage)) + p71_bf_endo(i,kli_rum)) / p71_prod_reg_prev(i,kli_rum);
