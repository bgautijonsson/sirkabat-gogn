# metill_shim.R (public): the few functions of the `metill` package that the published scripts call.
#
# Some episodes ran with `library(metill)`, Brynjólfur's helper package, not on CRAN (its theme and Icelandic
# number formatters). R/run_episode.R attaches this file in its place, so those scripts run unchanged without
# metill installed. The functions are copied from metill as installed on 2026-12-10, which redraws the aired figures
# of episode 1 byte for byte. Adding one here is how a later episode that calls another metill function gets to run.

# metill's Depends: R/run_episode.R attaches these when a script calls library(metill), just before the shim, as
# library(metill) did. The functions below are evaluated with ggplot2's namespace in scope, so they work either way.
metill_depends <- c("ggplot2", "scales")

# Every function metill exported. A script that calls one not defined below is stopped with its name
# (R/run_episode.R checks before it runs), never left to fail halfway.
metill_exports <- c(
  "label_tala", "isk", "hlutf", "metill_ggplotly", "tala", "label_isk", "theme_visbending", "flokkar_palette",
  "theme_metill", "upload_to_database", "gogn_kosningarannsokn", "country_names", "init_db", "theme_gimaldid",
  "label_hlutf"
)

# Icelandic number formatting: "." for thousands, "," for decimals.
hlutf <- function(x, accuracy = 0.1, ...) {
  scales::percent(x, big.mark = ".", decimal.mark = ",", accuracy = accuracy, ...)
}
label_hlutf <- function(accuracy = 0.1, ...) {
  scales::label_percent(big.mark = ".", decimal.mark = ",", accuracy = accuracy, ...)
}
tala <- function(x, accuracy = 0.1, ...) {
  scales::number(x, big.mark = ".", decimal.mark = ",", accuracy = accuracy, ...)
}
label_tala <- function(accuracy = 0.1, ...) {
  scales::label_number(big.mark = ".", decimal.mark = ",", accuracy = accuracy, ...)
}

# Gímaldið's figure style as the episodes used it: IBM Plex Serif titles, Roboto text, a cream background.
# Without those fonts installed, R draws in its default font.
theme_gimaldid <- function() {
  title <- "#111827"
  subtitle <- "#111827"
  caption <- "#374151"
  axis_text <- "#374151"
  strip_background <- "#e0e0e0"
  background <- "#F8F7EF"
  header_font <- "IBM Plex Serif"
  body_font <- "Roboto"
  axis_title_font <- NULL
  axis_line_col <- "#374151"
  strip_text <- "#111827"
  base_size <- 14

  theme_classic() %+replace%
    theme(
      text = element_text(family = body_font, size = base_size),
      plot.title = element_text(
        face = "bold", family = header_font, colour = title,
        size = base_size * 1.4,
        hjust = 0, margin = margin(t = 5, r = 0, b = 5, l = 0)
      ),
      plot.subtitle = element_text(
        colour = subtitle, size = base_size * 1,
        hjust = 0, margin = margin(t = 0, r = 0, b = 5, l = 5)
      ),
      plot.caption = element_text(
        colour = caption, hjust = 1, size = 0.5 * base_size,
        margin = margin(t = 7, r = 5, b = 5, l = 5)
      ),
      plot.caption.position = "panel",
      panel.background = element_rect(fill = background, colour = NA),
      plot.background = element_rect(fill = background, colour = NA),
      panel.grid = element_blank(),
      axis.title = element_text(
        size = base_size, family = axis_title_font, color = "black",
        vjust = 1, margin = margin(t = 0, r = 0, b = 0, l = 0)
      ),
      axis.text = element_text(size = base_size * 0.7, colour = axis_text),
      axis.line = element_line(colour = "black"),
      axis.ticks = element_line(linewidth = 0.6, colour = axis_line_col),
      strip.background = element_rect(
        fill = strip_background, colour = axis_line_col, linewidth = 0.8
      ),
      strip.text = element_text(
        size = 0.7 * base_size,
        margin = margin(t = 2, r = 3, b = 2, l = 3), colour = strip_text
      ),
      plot.margin = margin(t = 5, r = 5, b = 5, l = 5),
      legend.background = element_rect(fill = background, colour = NA)
    )
}
