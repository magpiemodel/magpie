# Collection of helper functions

#' Save a quitte report to the results archive
#'
#' Ensures that run statistics have a valid id, saves the quitte object as an
#' RDS file named after that id in the results archive, and updates the file
#' list used by shinyresults.
#' If an inbox folder (`paste0(normalizePath(resultsarchive), "-inbox")`)
#' exists the rds file is put there instead. This is useful to then sync only
#' the inbox files to another machine, before moving them to the actual
#' results archive, potentially via cronjob.
#'
#' @param qu A quitte object to be saved.
#' @param runstatistics Path to the runstatistics.rda file.
#' @param submit Value passed to \code{lucode2::runstatistics(submit = ...)},
#'   typically \code{cfg$runstatistics}.
#' @param resultsarchive Path to the results archive directory. Can also be set
#' via the env variable MAGPIE_RESULTS_ARCHIVE_PATH
saveToResultsArchive <- function(qu, runstatistics, submit,
                                 resultsarchive = Sys.getenv("MAGPIE_RESULTS_ARCHIVE_PATH")) {
  if (!(file.exists(runstatistics) && dir.exists(resultsarchive))) {
    # We only run in environments that are set up with a results archive
    return(NULL)
  }

  stats <- list()
  load(runstatistics)
  if (is.null(stats$id)) {
    # create an id if it does not exist (which means that statistics have not
    # been saved to the archive before) and save statistics to the archive
    message("No id found in runstatistics.rda. Calling lucode2::runstatistics() to create one.")
    stats <- lucode2::runstatistics(file = runstatistics, submit = submit)
    message("Created the id ", stats$id)
    # save stats locally (including id) otherwise it would generate a new id (and
    # resubmit the results and the statistics) next time rds_report is executed
    save(stats, file = runstatistics, compress = "xz")
  }

  inbox <- paste0(normalizePath(resultsarchive), "-inbox")
  if (dir.exists(inbox)) {
    resultsarchive <- inbox
  }

  # Save report to results archive
  saveRDS(qu, file = paste0(resultsarchive, "/", stats$id, ".rds"), version = 2)
}

# Check for renv package updates and package version requirements, and apply
# them if requested. Skipped without renv, when sourced (source_include) or
# inside a SLURM job.
updatesAndRequirements <- function(callerEnv = parent.frame()) {
  # source_include must be looked up where this is called from, not here:
  # callers can be sys.source()d into an environment whose parent holds it.
  if (is.null(renv::project()) || exists("source_include", envir = callerEnv) ||
        Sys.getenv("SLURM_JOB_ID") != "") {
    return(invisible(NULL))
  }

  ask <- function(question) {
    if (!isatty(stdin())) {
      return(FALSE)
    }
    message(question, appendLF = FALSE)
    return(tolower(gms::getLine()) %in% c("", "y", "yes"))
  }

  message("Checking for updates... ", appendLF = FALSE)
  if (getOption("autoRenvUpdates", FALSE) ||
        (!is.null(piamenv::showUpdates()) && ask("Update now? (Y/n): "))) {
    updates <- piamenv::updateRenv()
    piamenv::stopIfLoaded(names(updates))
  }
  message("Update check done.")

  message("Checking package version requirements... ", appendLF = FALSE)
  updates <- piamenv::fixDeps(ask = isatty(stdin()))
  piamenv::stopIfLoaded(names(updates))
  message("Requirements check done.")
}

chooseSubmit <- function(title, slurmModes) {
  modes <- c("Direct execution",
             "Background execution",
             "Debug mode")

  #Is SLURM available?
  slurm <- lucode2::SystemCommandAvailable("srun")
  if(slurm) {
    slurmModes <- yaml::read_yaml(slurmModes)$slurmjobs
    modes <- c(modes, names(slurmModes))
    if(lucode2::SystemCommandAvailable("sclass")) {
      cat("\nCurrent cluster utilization:\n")
      system("sclass")
      cat("\n")
    }
  }
  cat("\n",title,":\n", sep="")
  cat(paste(seq_along(modes), modes, sep=": " ),sep="\n")
  cat("Number: ")
  identifier <- gms::getLine()
  identifier <- as.integer(strsplit(identifier,",")[[1]])
  comp <- modes[identifier]
  if(is.null(comp) || is.na(comp)) stop("This type is invalid. Please choose a valid type")
  return(comp)
}
