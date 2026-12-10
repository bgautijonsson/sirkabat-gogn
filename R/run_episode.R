# Keyrir forskrift þáttar óbreytta:
#
#   Rscript R/run_episode.R [--project] episodes/<slug>/R/<script>.R
#
# Með --project er keyrt í afriti, out/<slug>/, svo birtu myndirnar haldist. `library(metill)` fær
# R/metill_shim.R, merki Gímaldisins er sleppt ef það vantar og töflur í data/reconstructed/ eru lesnar
# í stað þess að sækja þær á vefinn.

local({
  args <- commandArgs(trailingOnly = TRUE)
  project <- identical(args[1], "--project")
  if (project) args <- args[-1]
  if (length(args) != 1) stop("notkun: Rscript R/run_episode.R [--project] episodes/<slug>/R/<script>.R", call. = FALSE)

  if (!isTRUE(l10n_info()[["UTF-8"]])) {
    for (loc in c("en_US.UTF-8", "C.UTF-8")) if (nzchar(suppressWarnings(Sys.setlocale("LC_ALL", loc)))) break
  }

  # Rscript kóðar bil í slóðinni sem "~+~".
  self <- gsub("~+~", " ", sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1]), fixed = TRUE)
  root <- normalizePath(file.path(dirname(self), ".."), mustWork = TRUE)
  script <- normalizePath(args[1], mustWork = TRUE)
  rel <- substring(script, nchar(root) + 2)
  parts <- strsplit(rel, "/", fixed = TRUE)[[1]]
  if (!startsWith(script, paste0(root, "/")) || length(parts) < 3 || parts[1] != "episodes") {
    stop("run_episode.R: ", args[1], " er ekki forskrift undir episodes/<slug>/", call. = FALSE)
  }
  slug <- parts[2]
  episode <- file.path(root, "episodes", slug)

  if (project) {
    # Afritið er geymt milli forskrifta. Eyddu out/<slug>/ til að byrja upp á nýtt.
    out <- file.path(root, "out", slug)
    published <- setdiff(
      list.files(episode, all.files = TRUE, no.. = TRUE, recursive = TRUE),
      c("README.md", "public.toml")
    )
    published <- published[!startsWith(published, "figures/")]
    for (f in published) {
      to <- file.path(out, f)
      if (!file.exists(to)) {
        dir.create(dirname(to), recursive = TRUE, showWarnings = FALSE)
        file.copy(file.path(episode, f), to)
      }
    }
    file.create(file.path(out, ".here"))
    for (d in c("Figures", "figures")) dir.create(file.path(out, d), showWarnings = FALSE)
    logo <- file.path(root, "Gimaldid_Logo.svg")
    if (file.exists(logo)) file.copy(logo, out, overwrite = TRUE) else unlink(file.path(out, basename(logo)))
  } else {
    out <- root
  }

  shim_file <- file.path(root, "R", "metill_shim.R")
  load_shim <- function() {
    shim <- new.env(parent = asNamespace("ggplot2"))
    sys.source(shim_file, envir = shim)
    shim
  }
  shim <- load_shim()
  provided <- setdiff(ls(shim), c("metill_exports", "metill_depends"))

  helpers <- new.env()
  helpers$.sirkabat_metill <- function(value) {
    for (p in shim$metill_depends) library(p, character.only = TRUE)
    if (!"metill (R/metill_shim.R)" %in% search()) {
      attach(mget(provided, envir = shim), name = "metill (R/metill_shim.R)", warn.conflicts = FALSE)
    }
    invisible(value)
  }
  helpers$.sirkabat_metill_fn <- function(name) get(name, envir = shim)
  helpers$.sirkabat_logo <- function(path, ...) {
    if (file.exists(path) && requireNamespace("svgparser", quietly = TRUE)) {
      return(svgparser::read_svg(path, ...))
    }
    message("run_episode.R: ", path, " er ekki h\u00e9r (e\u00f0a svgparser er ekki uppsettur); myndin er teiknu\u00f0 \u00e1n \u00feess")
    grid::nullGrob()
  }
  helpers$.sirkabat_hg_data <- function(url, ...) {
    table <- sub("[.]px$", "", basename(url))
    file <- file.path(episode, "data", "reconstructed", paste0(table, ".csv"))
    if (!file.exists(file)) {
      return(hagstofa::hg_data(url, ...))
    }
    message("run_episode.R: ", table, " er lesin \u00far episodes/", slug, "/data/reconstructed/", basename(file),
      ", ekki s\u00f3tt \u00e1 vefinn")
    n <- length(readr::spec_csv(file, n_max = 0)$cols)
    d <- readr::read_csv(file,
      col_types = paste0(strrep("c", n - 1), "d"), na = "", progress = FALSE,
      locale = readr::locale(encoding = "UTF-8")
    )
    attr(d, "spec") <- NULL
    attr(d, "problems") <- NULL
    class(d) <- c("tbl_df", "tbl", "data.frame")
    d
  }
  attach(helpers, name = "sirkabat:run_episode", warn.conflicts = FALSE)

  called <- character()
  defined <- character()
  is_metill_ref <- function(x) {
    is.call(x) && (identical(x[[1]], quote(`::`)) || identical(x[[1]], quote(`:::`))) &&
      identical(as.character(x[[2]]), "metill")
  }
  rewrite <- function(x) {
    if (is.pairlist(x) && length(x)) {
      for (i in seq_along(x)) if (is.call(x[[i]]) || (is.pairlist(x[[i]]) && length(x[[i]]))) x[[i]] <- rewrite(x[[i]])
      return(x)
    }
    if (!is.call(x)) {
      return(x)
    }
    if (is_metill_ref(x)) {
      called <<- c(called, as.character(x[[3]]))
      return(call(".sirkabat_metill_fn", as.character(x[[3]])))
    }
    f <- x[[1]]
    lib <- identical(f, quote(library)) || identical(f, quote(base::library))
    req <- identical(f, quote(require)) || identical(f, quote(base::require))
    if ((lib || req) && length(x) >= 2 && identical(as.character(x[[2]]), "metill")) {
      return(if (req) quote(.sirkabat_metill(TRUE)) else quote(.sirkabat_metill(NULL)))
    }
    if (identical(f, quote(svgparser::read_svg))) x[[1]] <- quote(.sirkabat_logo)
    if (identical(f, quote(hg_data)) || identical(f, quote(hagstofa::hg_data))) x[[1]] <- quote(.sirkabat_hg_data)
    if (is.symbol(f)) called <<- c(called, as.character(f))
    if ((identical(f, quote(`<-`)) || identical(f, quote(`=`)) || identical(f, quote(`<<-`))) && is.symbol(x[[2]])) {
      defined <<- c(defined, as.character(x[[2]]))
    }
    for (i in seq_along(x)) if (is.call(x[[i]]) || (is.pairlist(x[[i]]) && length(x[[i]]))) x[[i]] <- rewrite(x[[i]])
    x
  }
  exprs <- lapply(as.list(parse(script, encoding = "UTF-8")), rewrite)

  missing <- setdiff(intersect(setdiff(shim$metill_exports, provided), called), defined)
  if (length(missing)) {
    stop("run_episode.R: ", rel, " kallar \u00e1 metill-f\u00f6ll sem R/metill_shim.R hefur ekki: ", paste(unique(missing), collapse = ", "),
      call. = FALSE
    )
  }

  options(device = if (requireNamespace("ragg", quietly = TRUE)) {
    function(...) ragg::agg_png(tempfile(fileext = ".png"))
  } else {
    function(...) grDevices::png(tempfile(fileext = ".png"), type = "cairo")
  })

  stamp <- Sys.time()
  setwd(out)
  for (e in exprs) eval(e, globalenv())
  made <- list.files(out, recursive = TRUE, full.names = FALSE)
  made <- made[file.mtime(file.path(out, made)) >= stamp]
  message(
    "run_episode.R: ", rel, " b\u00fain; skrifa\u00f0 \u00ed ", if (project) paste0("out/", slug, "/") else "geymsluna", ": ",
    if (length(made)) paste(made, collapse = ", ") else "ekkert"
  )
})
