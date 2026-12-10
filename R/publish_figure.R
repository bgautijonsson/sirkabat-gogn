# publish_figure.R (birt): vistar ggplot-mynd sem PNG með lýsingartexta (alt-texta) við hliðina.
#
# Sömu færibreytur og í hjálparfalli hlaðvarpsins sjálfs, svo kóði þáttanna keyri óbreyttur. Skrifar
# episodes/<slug>/figures/<filename> (með ragg) og <filename>.alt.txt. tekið er við `mirror_to_vault` en það hunsað;
# `logo = TRUE` er hunsað með skilaboðum (merkið er ekki hluti af þessari geymslu).

publish_figure <- function(plot, filename, episode, alt, mirror_to_vault = FALSE,
                           width = 1200, height = 800, res = 144, logo = FALSE, part = NULL) {
  source(here::here("R/episode_paths.R"))
  if (logo) message("publish_figure(): logo = TRUE hunsa\u00f0 \u00ed \u00feessari geymslu")
  fig_dir <- do.call(ep_dir, as.list(c(episode, part, "figures")))
  dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)
  fig_path <- file.path(fig_dir, filename)
  ragg::agg_png(fig_path, width = width, height = height, res = res)
  print(plot)
  grDevices::dev.off()
  writeLines(alt, paste0(fig_path, ".alt.txt"))
  message("Vista\u00f0: ", fig_path)
  invisible(fig_path)
}
