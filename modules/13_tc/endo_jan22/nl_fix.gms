*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

* ### nl_fix ###

p13_tau_core_lo(h,tautype) = v13_tau_core.lo(h,tautype);
v13_tau_core.fx(h,tautype) = max(v13_tau_core.lo(h,tautype), min(v13_tau_core.up(h,tautype), v13_tau_core.l(h,tautype)));
* vm_tau.l from the fixed v13_tau_core, as in q13_tau; used by 14 nl_fix
v13_tau_consv.l(h,tautype) = max(v13_tau_consv.lo(h,tautype), min(v13_tau_consv.up(h,tautype), p13_croparea_consv_tau_factor(h) * v13_tau_core.l(h,tautype)));
vm_tau.l(j,tautype) = sum((ct,cell(i,j),supreg(h,i)), (1-p13_cropland_consv_shr(ct,j)) * v13_tau_core.l(h,tautype) + p13_cropland_consv_shr(ct,j) * v13_tau_consv.l(h,tautype));
