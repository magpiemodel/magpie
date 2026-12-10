*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

* Reference regional ruminant production: previous time step; historical time steps: historical production
p71_prod_reg_ref(i,kli_rum) = vm_prod_reg.l(i,kli_rum);
p71_prod_reg_ref(i,kli_rum)$((ord(t) = 1 OR sum(sameas(t_past,t),1) = 1)
    AND im_hist_prod_livst(t,i,kli_rum) > 10**(-6)) = im_hist_prod_livst(t,i,kli_rum);

* Input balance flow per unit of p71_prod_reg_ref (pasture left out where module 70 makes it endogenous);
* regions without production of a ruminant type with such a balance flow use q71_feed_balanceflow_lp_reg.
p71_prev_prod(i) = 1;
p71_prev_prod(i)$(sum(kli_rum$(p71_prod_reg_ref(i,kli_rum) <= 10**(-6)
    AND sum(kforage, fm_feed_balanceflow(t,i,kli_rum,kforage))
        - fm_feed_balanceflow(t,i,kli_rum,"pasture")$(pm_scavenging_ratio(i,kli_rum) > 0) <> 0), 1) > 0) = 0;
p71_bf_rate(i,kli_rum) = 0;
p71_bf_rate(i,kli_rum)$(p71_prod_reg_ref(i,kli_rum) > 10**(-6)) =
  (sum(kforage, fm_feed_balanceflow(t,i,kli_rum,kforage))
   - fm_feed_balanceflow(t,i,kli_rum,"pasture")$(pm_scavenging_ratio(i,kli_rum) > 0)) / p71_prod_reg_ref(i,kli_rum);
