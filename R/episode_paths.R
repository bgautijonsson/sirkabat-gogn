# ep_dir(): mappa þáttar, episodes/<slug>/.

ep_dir <- function(slug, ...) {
  d <- here::here("episodes", slug)
  if (!dir.exists(d)) {
    stop("ep_dir(\"", slug, "\"): engin mappa episodes/", slug, " \u00ed \u00feessari geymslu", call. = FALSE)
  }
  file.path(d, ...)
}
