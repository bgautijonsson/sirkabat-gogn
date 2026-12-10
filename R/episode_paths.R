# episode_paths.R (public): find an episode's folder by its slug.
#
# The podcast's private repository resolves episodes through its registry; this public copy only needs
# ep_dir(), so the episodes' code runs unchanged here. Episodes live in episodes/<slug>/.

ep_dir <- function(slug, ...) {
  d <- here::here("episodes", slug)
  if (!dir.exists(d)) {
    stop("ep_dir(\"", slug, "\"): no folder episodes/", slug, " in this repository", call. = FALSE)
  }
  file.path(d, ...)
}
