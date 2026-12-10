# publish_figure.R (public): save a ggplot as a PNG with its alt text beside it.
#
# Same signature as the podcast's own helper, so the episodes' code runs unchanged. Writes
# episodes/<slug>/figures/<filename> (via ragg) and <filename>.alt.txt. `mirror_to_vault` is accepted
# and ignored; `logo = TRUE` is ignored with a message (the logo is not part of this repository).

publish_figure <- function(plot, filename, episode, alt, mirror_to_vault = FALSE,
                           width = 1200, height = 800, res = 144, logo = FALSE, part = NULL) {
  source(here::here("R/episode_paths.R"))
  if (logo) message("publish_figure(): logo = TRUE ignored in the public repository")
  fig_dir <- do.call(ep_dir, as.list(c(episode, part, "figures")))
  dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)
  fig_path <- file.path(fig_dir, filename)
  ragg::agg_png(fig_path, width = width, height = height, res = res)
  print(plot)
  grDevices::dev.off()
  writeLines(alt, paste0(fig_path, ".alt.txt"))
  message("Saved: ", fig_path)
  invisible(fig_path)
}
