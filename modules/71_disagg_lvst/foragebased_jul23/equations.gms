*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

*' @equations

*' Ruminant livestock production within a cell is determined by the production of the non-transportable
*' feed items grazed pasture and fodder (`kforage`). Forage production must be larger than the ruminant feed requirements
*' (`v71_feed_forage`) adjusted by a balance flow (`v71_feed_forage`).

q71_feed_rum_liv(j2,kforage) ..
                 vm_prod(j2,kforage) =g=
                  v71_feed_forage(j2,kforage)
                 + v71_feed_balanceflow(j2,kforage);

*' Ruminant feed requirements are given by the product of ruminant production and the respective feed baskets.

q71_feed_forage(j2) ..
                 sum(kforage, v71_feed_forage(j2,kforage)) =e=
                  sum((kli_rum,kforage), vm_prod(j2,kli_rum)
                 * sum((ct,cell(i2,j2)),im_feed_baskets(ct,i2,kli_rum,kforage)));

*' The above equation contains a split of pasture and fodder fed ruminant feed requirements, since we assume
*' that depending on the intensity level of the livestock production, ruminants will graze on pastures (extensive systems)
*' or will be fed via harvested fodder crops (intensive systems).

*' The balance flow for pasture and fodder production (`kforage`) accounts as in [70_livestock] `q70_feed(i2,kap,kall)`
*' for inconsistencies with the FAO inventory of national feed use. In each cluster the balance flow is constrained by
*' its share of livestock production regarding the regional level by

q71_feed_balanceflow_nlp(j2)$(s71_lp_fix=0) ..
             sum(kforage, v71_feed_balanceflow(j2,kforage)) =e=
             sum((ct,cell(i2,j2),kli_rum,kforage), vm_feed_balanceflow(i2,kli_rum,kforage)
             * (vm_prod(j2,kli_rum) / (vm_prod_reg(i2,kli_rum))));

*' @stop

* With `s71_lp_fix=1` the cellular balance flow is proportional to the cell's ruminant production at the regional
* rate `p71_bf_rate`; an endogenous pasture balance flow (module 70, scavenging) follows `q70_feed_balanceflow` per cell.

q71_feed_balanceflow_lp(j2)$(s71_lp_fix=1 AND sum(cell(i2,j2), p71_prev_prod(i2)) = 1) ..
             sum(kforage, v71_feed_balanceflow(j2,kforage)) =e=
             sum((cell(i2,j2),kli_rum), vm_prod(j2,kli_rum) * p71_bf_rate(i2,kli_rum))
           - sum((ct,cell(i2,j2),kli_rum), vm_prod(j2,kli_rum) * pm_scavenging_ratio(i2,kli_rum)
                                         * im_feed_baskets(ct,i2,kli_rum,"pasture"));

* In regions without production of a ruminant type with balance flow (see `p71_prev_prod`), only the regional
* sum is constrained.

q71_feed_balanceflow_lp_reg(i2)$(s71_lp_fix=1 AND p71_prev_prod(i2)=0) ..
            sum((cell(i2,j2),kforage), v71_feed_balanceflow(j2,kforage)) =e=
            sum((ct,kli_rum,kforage), vm_feed_balanceflow(i2,kli_rum,kforage));

* Note that for fixation to linear behaviour `q71_feed_balanceflow_lp` and `q71_feed_balanceflow_lp_reg`
* replace `q71_feed_balanceflow_nlp`.

*' @equations

*' To account for the above mentioned fact that monogastric livestock are held close to the population, it is
*' distributed based on urban area by the formula

q71_prod_mon_liv(j2,kli_mon) ..
                 vm_prod(j2,kli_mon) =l=
                  i71_urban_area_share(j2) * s71_scale_mon * sum(cell(i2,j2),vm_prod_reg(i2,kli_mon))
                  + v71_additional_mon(j2,kli_mon)
                 ;

*' Note that s71_scale_mon relaxes the constraint (per default by 10%) and v71_additional_mon ensures
*' feasability by punishing additonal monogastric production within a cluster.

*' The punishmment of additional monogastric livestock production are calculated via

q71_punishment_mon(i2) ..
                vm_costs_additional_mon(i2) =e=
                sum((cell(i2,j2),kli_mon), v71_additional_mon(j2,kli_mon)) *  s71_punish_additional_mon
                ;

*' Note that the punishment costs are based on transport costs and scaled up by one order of magnitude
*' of the average transport costs to account for additional transport between clusters.
