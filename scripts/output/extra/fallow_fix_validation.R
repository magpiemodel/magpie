# |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
# |  authors, and contributors see CITATION.cff file. This file is part
# |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
# |  AGPL-3.0, you are granted additional permissions described in the
# |  MAgPIE License Exception, version 1.0 (see LICENSE file).
# |  Contact: magpie@pik-potsdam.de

# --------------------------------------------------------------
# description: Checks the s29_fallow_fix switch of module 29_cropland. With the
#              switch on, fallow land must equal the fixed share of cropland in
#              every cluster and time step, and the fallow penalty charged on the
#              remaining shortfall is reported. With the switch off, it reports how
#              far fallow drifts from that share instead.
# comparison script: FALSE
# ---------------------------------------------------------------

library(gdx2)
library(magclass)
library(lucode2)

# =============================================
# Basic configuration
# =============================================
if (!exists("source_include")) {
  outputdir <- "output/fallowfix_on"
  readArgs("outputdir")
}

# Fallow is pinned by an equality constraint, so the residual is solver noise
# rather than a modelling difference. One hectare on a cluster holding millions.
tolMha <- 1e-6

gdx <- file.path(outputdir, "fulldata.gdx")
stopifnot(file.exists(gdx))

# =============================================
# Read
# =============================================
fallow   <- collapseNames(readGDX(gdx, "ov_fallow")[, , "level"])
cropland <- collapseNames(readGDX(gdx, "ov_land")[, , "crop"][, , "level"])
shareFix <- readGDX(gdx, "i29_fallow_share_fix")
penLong  <- readGDX(gdx, "i29_fallow_long_penalty")
penShort <- readGDX(gdx, "i29_fallow_short_penalty")
thrLong  <- as.numeric(readGDX(gdx, "s29_fallow_long_threshold"))
thrShort <- as.numeric(readGDX(gdx, "s29_fallow_short_threshold"))
switchOn <- as.numeric(readGDX(gdx, "s29_fallow_fix"))

years    <- getYears(fallow)
shareFix <- shareFix[, years, ]
cluster  <- getItems(fallow, dim = 1)
region   <- sub("\\..*", "", cluster)

message("fallow_fix_validation: ", basename(outputdir),
        "  (s29_fallow_fix = ", switchOn, ")")

# =============================================
# The check: fallow == cropland * fixed share
# =============================================
target <- cropland * shareFix
resid  <- fallow - target
maxAbs <- max(abs(resid))

worst <- which(abs(as.array(resid)) == maxAbs, arr.ind = TRUE)[1, ]
message("  largest deviation: ", signif(maxAbs, 3), " Mha",
        "  (", cluster[worst[1]], ", ", years[worst[2]], ")")

if (isTRUE(switchOn == 1)) {
  if (maxAbs <= tolMha) {
    message("  PASS: fallow equals the fixed share everywhere ",
            "(tolerance ", tolMha, " Mha)")
  } else {
    warning("FAIL: fallow deviates from the fixed share by up to ",
            signif(maxAbs, 3), " Mha")
  }

  # A fixed share sits below the rule thresholds by a constant fraction of cropland,
  # which the model cannot act on. The rules are therefore dropped from the model and
  # both missing-fallow variables are held at zero, so nothing is charged for the gap.
  # pmax() would drop the magclass attributes, so the floor is applied in place.
  missLong <- cropland * thrLong - fallow
  missLong[missLong < 0] <- 0
  message("  fallow below the long threshold: ",
          paste0(sub("^y", "", years[c(1, length(years))]), " = ",
                 round(as.numeric(dimSums(missLong, dim = 1)[, c(1, length(years)), ]), 1),
                 " Mha", collapse = ", "), " (not penalised)")

  charged <- max(abs(readGDX(gdx, "ov29_fallow_short_missing")[, , "level"]),
                 abs(readGDX(gdx, "ov29_fallow_long_missing")[, , "level"]))
  if (charged <= tolMha) {
    message("  PASS: fallow rules carry no penalty while the share is fixed ",
            "(penalty rates left at ", max(penLong[, years, ]), "/",
            max(penShort[, years, ]), " USD17MER per ha, but unused)")
  } else {
    warning("FAIL: missing fallow reaches ", signif(charged, 3), " Mha, so the fallow ",
            "rules are still being priced despite the fixed share")
  }
} else {
  message("  switch is off, so this is the drift the switch would remove, ",
          "not an error")
}

# =============================================
# Regional summary
# =============================================
agg <- function(x) {
  m <- matrix(as.numeric(x), nrow = length(cluster), ncol = length(years))
  rbind(rowsum(m, region), World = colSums(m))
}

fallowReg   <- agg(fallow)
croplandReg <- agg(cropland)
targetReg   <- agg(target)

out <- data.frame(region = rownames(fallowReg), check.names = FALSE)
for (k in seq_along(years)) {
  y <- sub("^y", "", years[k])
  out[[paste0("fallow_", y)]] <- round(fallowReg[, k], 2)
  out[[paste0("target_", y)]] <- round(targetReg[, k], 2)
  out[[paste0("share_", y)]]  <- round(fallowReg[, k] / croplandReg[, k], 4)
}

f <- file.path(outputdir, "fallow_fix_validation.csv")
write.csv(out, f, row.names = FALSE, na = "")
message("  wrote ", f)

# Compact view of the first and last model year
show <- c(1, length(years))
cat("\nFallow area and share of cropland (Mha, 1):\n")
cat(sprintf("%-7s %10s %10s %10s %10s\n", "region",
            paste0("fallow", sub("^y", "", years[show[1]])),
            paste0("share",  sub("^y", "", years[show[1]])),
            paste0("fallow", sub("^y", "", years[show[2]])),
            paste0("share",  sub("^y", "", years[show[2]]))))
for (r in rownames(fallowReg)) {
  cat(sprintf("%-7s %10.2f %10.4f %10.2f %10.4f\n", r,
              fallowReg[r, show[1]], fallowReg[r, show[1]] / croplandReg[r, show[1]],
              fallowReg[r, show[2]], fallowReg[r, show[2]] / croplandReg[r, show[2]]))
}
