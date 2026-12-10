# theme_sirkabat.R
# ggplot2-útlit Sirkabáts og íslenskt talnasnið (birt afrit af útliti hlaðvarpsins sjálfs).
# Stíll Gímaldisins: IBM Plex Serif í fyrirsögnum, IBM Plex Sans í öllu öðru, texti #231F20 á #F8F7EF
# og #F75426 sem áherslulitur.
#
# Letur: IBM Plex Serif og IBM Plex Sans (SIL Open Font License), sem fastar .ttf-skrár, frá
# https://github.com/IBM/plex eða `brew install --cask font-ibm-plex-serif font-ibm-plex-sans`.
# Án þeirra notar útlitið steinskriftarletur kerfisins (sans) og gefur viðvörun: myndirnar eru þá aðeins
# frábrugðnar í leturgerð.

library(ggplot2)
library(scales)

# --- Letur --------------------------------------------------------------------

# HVERS VEGNA: "IBM Plex Sans" passar líka við breytilegu leturskrána sem er sett upp við hlið þeirra
# föstu, svo hvaða þykkt mynd fengi færi eftir vélinni. Útlitið skráir föstu skrárnar undir eigin
# fjölskylduheitum: venjulegt og feitt merkja þá alltaf sömu skrárnar (feitt = SemiBold, því Gímaldið
# notar aldrei 700). Fyrirsagnir nota Medium-þykkt fótaletursins (serif), fyrirsagnaþykkt Gímaldisins.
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
    warning("IBM Plex-letur fannst ekki (", paste(need[is.na(found)], collapse = ", "),
            "); steinskriftarletur kerfisins notað", call. = FALSE)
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

# --- Litir --------------------------------------------------------------------

sirkabat_colours <- c(
  "Skráð atvinnuleysi" = "#e41a1c",
  "Vinnumarkaðsrannsókn" = "#377eb8"
)

# Aðallitur Gímaldisins: fyrir það eina sem mynd beinir sjónum að.
sirkabat_accent <- "#F75426"

scale_colour_sirkabat <- function(...) {
  scale_colour_manual(values = sirkabat_colours, ...)
}

scale_fill_sirkabat <- function(...) {
  scale_fill_manual(values = sirkabat_colours, ...)
}

# --- Útlit --------------------------------------------------------------------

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

# --- Íslenskt talnasnið --------------------------------------------------------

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
