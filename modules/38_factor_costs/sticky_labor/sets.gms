*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

sets
  mobil38 types of capital
  / mobile, immobile /

 reg regression parameters for dynamic sticky
 /slope, intercept/

factors factors included in factor requirements
 / labor, capital /

 tech38 techniques on the CES isoquant (start point plus price and capital-rich points)
 / start, p1*p5, k1*k4 /

 tech38_p(tech38) techniques at cost-minimising points for a grid of price ratios
 / p1*p5 /

 tech38_k(tech38) capital-rich techniques for capital below the existing stocks
 / k1*k4 /
 ;

*** EOF sets.gms ***
