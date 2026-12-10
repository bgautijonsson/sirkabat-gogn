library(here)
library(tidyverse)
library(hagstofa)
library(metill)
library(patchwork)
library(ggtext)
library(geomtextpath)
library(gt)
library(gtExtras)
library(glue)

theme_set(theme_gimaldid())

col_yearly <- "#e41a1c"
col_cohort <- "#377eb8"


cfr_url <- "https://px.hagstofa.is:443/pxis/api/v1/is/Ibuar/Faeddirdanir/Faeddir/faedingar/MAN05301.px"

cfr <- cfr_url |>
  hg_data() |>
  collect()

tfr_url <- "https://px.hagstofa.is:443/pxis/api/v1/is/Ibuar/Faeddirdanir/Faeddir/faedingar/MAN05202.px"

tfr <- tfr_url |>
  hg_data() |>
  collect()


tfr |> 
  janitor::clean_names() |> 
  filter(
    eining == "Lifandi fædd börn á ævi hverrar konu"
  ) |> 
  select(year = 1, value = 3) |> 
  mutate(
    year = parse_number(year)
  ) |> 
  ggplot(aes(year, value)) +
  geom_hline(
    yintercept = 2.1,
    lty = 2,
    alpha = 0.5,
    linewidth = 0.4
  ) +
  geom_hline(
    yintercept = 0:5,
    linewidth = 0.08,
    alpha = 0.4,
    lty = 3
  ) +
  geom_line(
    col = col_yearly,
    linewidth = 1.4
  ) +
  geom_line(
    data = cfr |> 
      janitor::clean_names() |> 
      select(year = 1, value = 3) |> 
      mutate(
        year = parse_number(year) + 30
      ) |> 
      filter(
        year - 30 <= 1975
      ),
    col = col_cohort,
    linewidth = 1.4
  ) +
  geom_line(
    data = cfr |> 
      janitor::clean_names() |> 
      select(year = 1, value = 3) |> 
      mutate(
        year = parse_number(year) + 30
      ) |> 
      filter(
        year - 30 >= 1975
      ),
    col = col_cohort,
    linewidth = 1.4,
    alpha = 0.4
  ) +
  annotate(
    geom = "richtext",
    label = str_c(
      "**Árgangsfrjósemi**",
      "<br>",
      "Meðalfjöldi barna sem konur í<br>hverjum árgangi eignast"
    ),
    col = col_cohort,
    size = 4,
    x = 1997,
    y = 2.48,
    label.colour = NA,
    fill = NA,
    hjust = 0,
    vjust = 0,
    family = "IBM Plex Serif"
  ) +
  annotate(
    geom = "richtext",
    label = str_c(
      "**Spá Hagstofu**",
      "<br>",
      "Spá fyrir árganga 1976-1990<br>",
      "byggir á jafnöldrum úr fyrri árgöngum"
    ),
    col = col_cohort,
    size = 2.5,
    x = 2020,
    y = 2.47,
    label.colour = NA,
    fill = NA,
    hjust = 0,
    vjust = 1
  ) +
  annotate(
    geom = "richtext",
    label = str_c(
      "**Árleg frjósemi**",
      "<br>",
      "Mæling byggð á frjósemi allra<br>aldurshópa á tilteknu ári"
    ),
    col = col_yearly,
    size = 4,
    x = 1990,
    y = 1.7,
    label.colour = NA,
    fill = NA,
    hjust = 0,
    vjust = 1
  ) +
  scale_x_continuous(
    guide = guide_axis(cap = "both"),
    labels = function(x) {
      if_else(
        x == 2024,
        glue(
          str_c(
            "<span style='color:{col_yearly};'>{x} </span><span style='color:{col_yearly};font-weight:bold'>**Ár**</span>",
            "<br>",
            "<span style='color:{col_cohort};'>{x - 30} **Árgangur**</span><br><span style='color:#F8F7EF;'>{x - 30} </span><span style='color:{col_cohort};'>(hliðraður um 30 ár)</span>"
          )
        ),
        glue(
          str_c(
            "<span style='color:{col_yearly};'>{x}</span>",
            "<br>",
            "<span style='color:{col_cohort};'>{x - 30}</span>"
          )
        )
      )
    },
    breaks = c(1850, 1875, 1900, 1925, 1950, 1975, 2000, 2024),
    limits = c(1850, 2057)
  ) +
  scale_y_continuous(
    guide = guide_axis(cap = "both"),
    limits = c(0, NA),
    breaks = breaks_width(1),
    # expand = c(0, 0)
  ) +
  theme(
    axis.text.x = element_markdown(hjust = 0),
    plot.title = element_markdown(),
    plot.subtitle = element_markdown()
  ) +
  coord_cartesian(clip = "off") +
  labs(
    x = NULL,
    y = "Frjósemi",
    title = glue(str_c(
      "Samanburður á <span style='color:{col_cohort};'>árgangsfrjósemi</span> og <span style='color:{col_yearly};'>árlegri frjósemi</span> ",
      "á Íslandi"
    )),
    subtitle = glue(str_c(
      "Gildum á <span style='color:{col_cohort};'>árgangsfrjósemi</span> er hliðrað áfram um 30 ár til að auðvelda samanburð við <span style='color:{col_yearly};'>árlega frjósemi</span>"
    )),
    caption = str_c(
      "Myndin er byggð á samskonar mynd frá Our World in Data: https://ourworldindata.org/total-fertility-rate-births-per-woman"
    )
  ) +
  annotation_custom(
    svgparser::read_svg("Gimaldid_Logo.svg"),
    xmin = 1830.5, xmax = 1875,
    ymin = -1.15, ymax = -0.75
  )

ggsave(
  filename = here::here("Figures", "cfr_tfr.png"),
  width = 8,
  height = 0.621 * 8,
  scale = 1.4
)

