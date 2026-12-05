*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

*' Removals under bark per felled stem volume over bark: bark ratio times the share not lost at felling.
*' Set before the preloops (module 52 uses it there).
pm_removal_factor(i,kforestry) = s73_bark_ratio * (1 - f73_felling_loss(i,kforestry));
pm_bark_ratio(i,kforestry) = s73_bark_ratio;
