*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

*' @equations

*' Agricultural production is calculated by multiplying the area under
*' production with corresponding yields. Production from rainfed and irrigated
*' areas is summed up:

  q30_prod(j2,kcr) ..
    vm_prod(j2,kcr) =e= sum(w, vm_area(j2,kcr,w) * vm_yld(j2,kcr,w));

*' Rotational constraints prevent over-specialization. In this realization they
*' are implemented as penalty payments which are due if a constraint is
*' exceeded. Crops can therefore still be grown beyond the rotational limit, but
*' only if the additional revenue outweighs the penalty. See [30_croparea] realization
*' `rules_sep26` for the same constraints implemented as hard limits.

  q30_rotation_penalty(i2) ..
    vm_rotation_penalty(i2) =g=
      sum(cell(i2,j2),
        sum(rota30, v30_penalty(j2,rota30) * sum(ct, i30_rotation_incentives(ct,i2,rota30)))
      + sum(rotamax_red30, v30_penalty_max_irrig(j2,rotamax_red30) 
      * sum(ct, i30_rotation_incentives(ct,i2,rotamax_red30)))
      );

*' The penalty applies to the areas which exceed a certain maximum
*' share of the land. Below this share, negative benefits are
*' avoided by defining the penalty to be positive.

  q30_rotation_max(j2,rotamax_red30) ..
    v30_penalty(j2,rotamax_red30) =g=
      sum((rota_kcr30(rotamax_red30,kcr),w),vm_area(j2,kcr,w))
      - vm_land(j2,"crop") * f30_rotation_rules(rotamax_red30);

*' Minimum constraints apply penalties when a certain mimimum
*' share of a group is not achieved. This is used to guarantee a minimum
*' crop group diversity withing cells.

  q30_rotation_min(j2,rotamin_red30) ..
    v30_penalty(j2,rotamin_red30) =g=
      vm_land(j2,"crop") * f30_rotation_rules(rotamin_red30)
      - sum((rota_kcr30(rotamin_red30,kcr),w), vm_area(j2,kcr,w));

*' The following maximum constraint avoids over-specialization in irrigated systems:
*' irrigated area of a crop group above a share of the total irrigated area is penalized.
*' No minimum constraint is included for irrigated areas for computational
*' reasons. Minimum constraints just need to be met on total areas.

  q30_rotation_max_irrig(j2,rotamax_red30) ..
    v30_penalty_max_irrig(j2,rotamax_red30) =g=
      sum((rota_kcr30(rotamax_red30,kcr)), vm_area(j2,kcr,"irrigated"))
      - sum(kcr, vm_area(j2,kcr,"irrigated")) * f30_rotation_rules(rotamax_red30);

*' The carbon stocks of the above ground carbon pools are calculated based on croparea and related carbon density.

  q30_carbon(j2,ag_pools) ..
    vm_carbon_stock_croparea(j2,ag_pools) =e=
      sum((kcr,w), vm_area(j2,kcr,w)) * sum(ct, fm_carbon_density(ct,j2,"crop",ag_pools));


*' The biodiversity value for cropland is calculated separately for annual and perennial crops:

  q30_bv_ann(j2,potnatveg) ..
    vm_bv(j2,"crop_ann",potnatveg) =e=
      sum((crop_ann30,w), vm_area(j2,crop_ann30,w)) * fm_bii_coeff("crop_ann",potnatveg) 
      * fm_luh2_side_layers(j2,potnatveg);

  q30_bv_per(j2,potnatveg) .. vm_bv(j2,"crop_per",potnatveg) =e=
    sum((crop_per30,w), vm_area(j2,crop_per30,w)) * fm_bii_coeff("crop_per",potnatveg) 
    * fm_luh2_side_layers(j2,potnatveg);


*' regional cropland area is calculated for the cropland growth constraint
 q30_crop_reg(i2) .. v30_crop_area(i2)
   =e=
   sum((cell(i2,j2), kcr, w), vm_area(j2,kcr,w));
