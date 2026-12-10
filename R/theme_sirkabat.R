# theme_sirkabat.R
# Sirkabát's ggplot2 theme and Icelandic number formatters (public copy of the podcast's own theme).
# Gímaldið's style: IBM Plex Serif for titles, IBM Plex Sans for everything else, text #231F20 on #F8F7EF,
# and #F75426 as the accent.
#
# Fonts: IBM Plex Serif and IBM Plex Sans (SIL Open Font License), as static .ttf files, from
# https://github.com/IBM/plex or `brew install --cask font-ibm-plex-serif font-ibm-plex-sans`.
# Without them the theme falls back to the system sans font with a warning: the figures then differ
# only in typeface.

library(ggplot2)
library(scales)

# --- Fonts --------------------------------------------------------------------

# WHY: "IBM Plex Sans" also matches the variable-font file installed beside the static cuts, so
# which weight a figure gets would depend on the machine. The theme registers the static files
# under its own family names: plain and bold then always mean the same cuts (bold = SemiBold, as
# Gímaldið never sets 700). Titles use the serif's Medium, Gímaldið's heading weight.
sirkabat_sans <- "Sirkabat Sans"
sirkabat_serif <- "Sirkabat Serif"

register_sirkabat_fonts <- function() {
  dirs <- c(file.path(Sys.getenv("HOME"), "Library", "Fonts"), "/Library/Fonts",
            file.path(Sys.getenv("HOME"), ".local", "share", "fonts"), "/usr/share/fonts/truetype/ibm-plex")
  find <- function(file) {
    path <- file.path(dirs, file)
    path[file.exists(path)][1]
  }
  need <- c("IBMPlexSans-Regular.ttf", "IBMPlexSans-SemiBold.ttf", "IBMPlexSans-Italic.ttf",
            "IBMPlexSans-SemiBoldItalic.ttf", "IBMPlexSerif-Medium.ttf", "IBMPlexSerif-SemiBold.ttf",
            "IBMPlexSerif-MediumItalic.ttf", "IBMPlexSerif-SemiBoldItalic.ttf")
  found <- vapply(need, find, character(1))
  if (anyNA(found)) {
    warning("IBM Plex fonts not found (", paste(need[is.na(found)], collapse = ", "),
            "); using the system sans font", call. = FALSE)
    sirkabat_sans <<- "sans"
    sirkabat_serif <<- "sans"
    return(invisible(c(sirkabat_sans, sirkabat_serif)))
  }
  have <- systemfonts::registry_fonts()$family
  if (!sirkabat_sans %in% have) {
    systemfonts::register_font(sirkabat_sans, plain = found[[1]], bold = found[[2]],
                               italic = found[[3]], bolditalic = found[[4]])
  }
  if (!sirkabat_serif %in% have) {
    systemfonts::register_font(sirkabat_serif, plain = found[[5]], bold = found[[6]],
                               italic = found[[7]], bolditalic = found[[8]])
  }
  invisible(c(sirkabat_sans, sirkabat_serif))
}
register_sirkabat_fonts()

# --- Colour palette -----------------------------------------------------------

sirkabat_colours <- c(
  "Skráð atvinnuleysi" = "#e41a1c",
  "Vinnumarkaðsrannsókn" = "#377eb8"
)

# Gímaldið's main colour: for the one thing a figure points at.
sirkabat_accent <- "#F75426"

scale_colour_sirkabat <- function(...) {
  scale_colour_manual(values = sirkabat_colours, ...)
}

scale_fill_sirkabat <- function(...) {
  scale_fill_manual(values = sirkabat_colours, ...)
}

# --- Theme --------------------------------------------------------------------

theme_sirkabat <- function(base_size = 14) {
  ink <- "#231F20"
  title <- ink
  subtitle <- ink
  caption <- "#374151"
  axis_text <- "#374151"
  axis_line_col <- "#374151"
  strip_background <- "#e0e0e0"
  strip_text <- ink
  background <- "#F8F7EF"
  header_font <- sirkabat_serif
  body_font <- sirkabat_sans

  theme_classic(base_size = base_size) %+replace%
    theme(
      text = element_text(
        family = body_font,
        size = base_size
      ),
      plot.title = element_text(
        face = "plain",
        family = header_font,
        colour = title,
        size = base_size * 1.4,
        hjust = 0,
        margin = margin(t = 5, r = 0, b = 5, l = 0)
      ),
      plot.subtitle = element_text(
        colour = subtitle,
        size = base_size,
        hjust = 0,
        margin = margin(t = 0, r = 0, b = 5, l = 5)
      ),
      plot.caption = element_text(
        colour = caption,
        hjust = 1,
        size = base_size * 0.5,
        margin = margin(t = 7, r = 5, b = 5, l = 5)
      ),
      plot.caption.position = "panel",
      panel.background = element_rect(
        fill = background,
        colour = NA
      ),
      plot.background = element_rect(
        fill = background,
        colour = NA
      ),
      panel.grid = element_blank(),
      axis.title = element_text(
        size = base_size,
        color = ink,
        vjust = 1,
        margin = margin(t = 0, r = 0, b = 0, l = 0)
      ),
      axis.text = element_text(
        size = base_size * 0.7,
        colour = axis_text
      ),
      axis.line = element_line(
        colour = ink
      ),
      axis.ticks = element_line(
        linewidth = 0.6,
        colour = axis_line_col
      ),
      strip.background = element_rect(
        fill = strip_background,
        colour = axis_line_col,
        linewidth = 0.8
      ),
      strip.text = element_text(
        size = base_size * 0.7,
        margin = margin(t = 2, r = 3, b = 2, l = 3),
        colour = strip_text
      ),
      plot.margin = margin(t = 5, r = 5, b = 5, l = 5),
      legend.background = element_rect(
        fill = background,
        colour = NA
      )
    )
}

# --- Icelandic label formatters -----------------------------------------------

label_hlutf <- function(accuracy = 0.1, ...) {
  label_percent(
    accuracy = accuracy,
    big.mark = ".",
    decimal.mark = ",",
    ...
  )
}

label_tala <- function(accuracy = 1, ...) {
  label_number(
    accuracy = accuracy,
    big.mark = ".",
    decimal.mark = ",",
    ...
  )
}
