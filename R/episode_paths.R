# episode_paths.R (birt): finnur möppu þáttar eftir auðkenni hans (slug).
#
# Vinnugeymsla hlaðvarpsins finnur þætti í skrá sinni yfir þá; þetta birta afrit þarf aðeins ep_dir(), svo kóði
# þáttanna keyri hér óbreyttur. Þættirnir eru í episodes/<slug>/.

ep_dir <- function(slug, ...) {
  d <- here::here("episodes", slug)
  if (!dir.exists(d)) {
    stop("ep_dir(\"", slug, "\"): engin mappa episodes/", slug, " \u00ed \u00feessari geymslu", call. = FALSE)
  }
  file.path(d, ...)
}
