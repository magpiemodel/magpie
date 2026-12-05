*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

sets
 rcp52 climate change impact sceanrios
    / RCP19, RCP26, RCP34, RCP45, RCP60, RCPBU /

 clcl_mnet52(clcl) Koeppen classes whose natveg curve of secondary forest is read as the net stock of managed stands
    / Cfa, Cfb, Cfc, Csa, Csb, Csc, Cwa, Cwb, Cwc, Dfa, Dfb, Dfc, Dfd, Dsa, Dsb, Dsc, Dsd, Dwa, Dwb, Dwc, Dwd /

 sawlog52 columns of the sawlog table
    / frac_natural, frac_plant, age_full /

 obs_par52 parameters of the observed plantation curve
    / plateau, rate, shape /

 fra52 FRA forest categories with a growing-stock series
    / nat_reg, plantation, other_planted /

 pool52 Planted pools with a fit of the initial estate
    / plant, oplant /

 rate52 Candidate age rates of the initial estate in the fit
    / r1*r25 /

 iter52 Bisection steps of the multiplier in the fit
    / 1*16 /
;
