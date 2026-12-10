library(here)
library(tidyverse)
library(hagstofa)
library(metill)
library(patchwork)
library(ggtext)
library(geomtextpath)
library(gt)
library(gtExtras)
theme_set(theme_gimaldid())


url_births <- "https://px.hagstofa.is:443/pxis/api/v1/is/Ibuar/Faeddirdanir/Faeddir/faedingar/MAN05101.px"
births <- hg_data(url_births) |> collect()

url_pop <- "https://px.hagstofa.is:443/pxis/api/v1/is/Ibuar/mannfjoldi/3_bakgrunnur/Faedingarland/MAN12103.px"

pop <- hg_data(url_pop) |>
  filter(
    Fæðingarland %in% c(
      "Ísland",
      "Alls"
    )
  ) |>
  collect()



births_q_url <- "https://px.hagstofa.is:443/pxis/api/v1/is/Ibuar/mannfjoldi/1_yfirlit/arsfjordungstolur/MAN10002.px"

births_q <- births_q_url |>
  hg_data() |>
  filter(
    Atburður == "Fæddir",
    Landsvæði == "Alls"
  ) |>
  collect()


frjosemi_total <- "https://px.hagstofa.is:443/pxis/api/v1/is/Ibuar/Faeddirdanir/Faeddir/faedingar/MAN05202.px" |>
  hg_data() |>
  collect() |>
  filter(
    Eining == "Lifandi fædd börn á ævi hverrar konu"
  ) |>
  janitor::clean_names() |>
  rename(group = eining, frjosemi = 3) |>
  mutate(
    ar = parse_number(ar),
    group = "Samtals"
  )

url <- "https://px.hagstofa.is:443/pxis/api/v1/is/Ibuar/mannfjoldi/3_bakgrunnur/Uppruni/MAN43005.px"

popm <- url |>
  hg_data() |>
  filter(
    Sveitarfélag == "Alls",
    Aldur != "Alls",
    Aldur != "óþekktur",
    Kyn == "Konur"
  ) |>
  filter(
    parse_number(Aldur) >= 15,
    parse_number(Aldur) <= 49,
    parse_number(Ár) >= 1998
  ) |>
  collect()

innfl <- popm |>
  janitor::clean_names() |>
  rename(
    innfl = 5
  ) |>
  summarise(
    innfl = sum(innfl),
    .by = ar
  )

url2 <- "https://px.hagstofa.is:443/pxis/api/v1/is/Ibuar/mannfjoldi/2_byggdir/sveitarfelog/MAN02005.px"


popm2 <- url2 |>
  hg_data() |>
  filter(
    Sveitarfélag == "Alls",
    Aldur != "Alls",
    Aldur != "óþekktur",
    Kyn == "Konur"
  ) |>
  filter(
    parse_number(Aldur) >= 15,
    parse_number(Aldur) <= 49,
    parse_number(Ár) >= 1998
  ) |>
  collect()

col_samtals <- "#4daf4a"
col_isl <- "#377eb8"
col_innfl <- "#e41a1c"

here("data", "frjosemi_124.csv") |> 
  read_csv() |> 
  bind_rows(
    frjosemi_total
  ) |> 
  filter(
    ar >= 1998
  ) |> 
  mutate(
    group = fct_relevel(
      group,
      "Innflytjendur",
      "Annað",
      "Samtals"
    )
  ) |> 
  filter(
    ar >= 2000
  ) |> 
  ggplot(aes(ar, frjosemi, col = group)) +
  geom_hline(
    yintercept = c(1, 1.5, 2, 2.3),
    lty = 3,
    alpha = 0.5,
    linewidth = 0.1
  ) +
  geom_hline(
    yintercept = 2.1,
    lty = 2,
    alpha = 0.5,
    linewidth = 0.4
  ) +
  geom_line(
    linewidth = 1.4
  ) +
  geom_point(
    data = ~filter(.x, ar == 2024),
    size = 4
  ) +
  geom_text(
    data = ~filter(.x, ar == 2024),
    size = 4,
    aes(label = number(frjosemi)),
    nudge_y = 0.08,
    nudge_x = 0.09
  ) +
  annotate(
    geom = "text",
    label = "Íslenskar",
    x = 2018,
    y = 1.96,
    col = "#377eb8",
    size = 5,
    hjust = 0.5,
    angle = 15,
    family = "Lato"
  ) +
  annotate(
    geom = "text",
    label = "Innflytjendur",
    x = 2019,
    y = 1.34,
    col = "#e41a1c",
    size = 5,
    hjust = 0.5,
    angle = 0,
    family = "Lato"
  ) +
  annotate(
    geom = "text",
    label = "Allar",
    x = 2019.5,
    y = 1.735,
    col = "#4daf4a",
    size = 5,
    hjust = 0.5,
    angle = -5,
    family = "Lato"
  ) +
  scale_x_continuous(
    guide = guide_axis(cap = "both"),
    breaks = breaks_width(2)
  ) +
  scale_y_continuous(
    guide = guide_axis(cap = "both"),
    breaks = c(0, 0.5, 1, 1.5, 2, 2.1, 2.3),
    limits = c(0, NA)
  ) +
  scale_colour_brewer(
    palette = "Set1"
  ) +
  theme(
    legend.position = "none",
    plot.subtitle = element_markdown(),
    plot.caption = element_markdown()
  ) +
  labs(
    x = NULL,
    y = "Frjósemi",
    title = "Mikill munur sést á frjósemi kvenna eftir bakgrunni",
    subtitle = glue::glue(str_c(
      "Árleg fæðingartíðni <span style='color:{col_innfl};'>innflytjenda</span> er lægri en kvenna með <span style='color:{col_isl};'>íslenskan</span> bakgrunn"
    )),
    caption = glue::glue(str_c(
      "Á myndinni eru <span style='color:{col_isl};'>íslenskar</span> konur þær konur sem fæddust á Íslandi, foreldrar þeirra fæddust á Íslandi og afar og ömmur þeirra fæddust á Íslandi.",
      "<br>",
      "<span style='color:{col_innfl};'>Innflytjendur</span> eru þær konur þar sem ekkert þessara á við."
    ))
  ) -> p1

p1

ggsave(
  plot = p1 +
    coord_cartesian(clip = "off") +
    annotation_custom(
      svgparser::read_svg("Gimaldid_Logo.svg"),
      xmin = 1997.5, xmax = 2002,
      ymin = -0.38, ymax = -0.2
    ),
  here("Figures", "frjosemi.png"),
  width = 8,
  height = 0.621 * 8,
  scale = 1.3
)

# here("data", "frjosemi_124.csv") |> 
#   read_csv() |> 
#   bind_rows(
#     frjosemi_total
#   ) |> 
#   filter(
#     ar >= 1998
#   ) |> 
#   mutate(
#     group = fct_relevel(
#       group,
#       "Innflytjendur",
#       "Annað",
#       "Samtals"
#     )
#   ) |> 
#   pivot_wider(names_from = group, values_from = frjosemi) |> 
#   select(ar, Annað, Innflytjendur, Samtals) |> 
#   filter(
#     ar %in% c(2000, 2005, 2010, 2015, 2020, 2024)
#   ) |> 
#   gt() |> 
#   cols_label(
#     ar = "Ár",
#     Annað = "Íslenskar"
#   ) |> 
#   tab_spanner(
#     "Frjósemi",
#     columns = -ar
#   ) |> 
#   fmt_number(
#     columns = -ar,
#     decimals = 1
#   ) |> 
#   gt_theme_538() -> t1
# 
# t1 |> 
#  gtsave(here("Figures", "frjosemi_tafla.png"))





popm2 |> 
  janitor::clean_names() |> 
  rename(
    tot = 5
  ) |> 
  summarise(
    tot = sum(tot),
    .by = ar
  ) |> 
  inner_join(
    innfl
  ) |> 
  mutate(
    perc = innfl / tot,
    ar = parse_number(ar)
  ) |> 
  filter(
    ar >= 2000,
    ar <= 2024
  ) |> 
  ggplot(aes(ar, perc)) +
  geom_hline(
    yintercept = c(0.05, 0.1, 0.15, 0.2, 0.25, 0.3),
    lty = 3,
    alpha = 0.5,
    linewidth = 0.1
  ) +
  geom_line(
    linewidth = 1.3
  ) +
  geom_point(
    data = ~filter(.x, ar == 2024),
    size = 4
  ) +
  geom_text(
    data = ~filter(.x, ar == 2024),
    size = 4,
    aes(label = hlutf(perc)),
    nudge_x = -0.5,
    nudge_y = 0.01
  ) +
  geom_point(
    data = ~filter(.x, ar == 2000),
    size = 4
  ) +
  geom_text(
    data = ~filter(.x, ar == 2000),
    size = 4,
    aes(label = hlutf(perc)),
    nudge_x = 0.5,
    nudge_y = -0.01
  ) +
  scale_x_continuous(
    guide = guide_axis(cap = "both"),
    breaks = breaks_width(4)
  ) +
  scale_y_continuous(
    limits = c(0, 0.3),
    guide = guide_axis(cap = "both"),
    breaks = breaks_width(0.05),
    labels = label_percent()
  ) +
  labs(
    title = "Hlutfall innflytjenda meðal kvenna á aldrinum 15 - 49",
    subtitle = "Hlutfallið hefur fimmfaldast frá 2000 til 2024",
    y = "Hlutfall (%)",
    x = NULL,
    caption = "Innflytjandi er einstaklingur sem fæddist utan Íslands og á foreldri og stórforeldri sem öll fæddust utan Íslands"
  ) -> p2

p2

ggsave(
  plot = p2,
  "hlutf_erlendar.png",
  width = 8,
  height = 0.621 * 8,
  scale = 1.3
)


p3 <- (
  p1 +
    scale_x_continuous(
      breaks = breaks_width(4),
      limits = c(2000, 2024.2),
      guide = guide_axis(cap = "both")
    ) +
    labs(
      title = NULL,
      subtitle = "Þróun frjósemis eftir bakgrunni móður",
      caption = NULL
    )
) + 
  (
    p2 +
      scale_x_continuous(
        breaks = breaks_width(4),
        guide = guide_axis(cap = "both"),
        limits = c(2000, 2024.2)
      ) +
      labs(
        title = NULL,
        subtitle = "Hlutfall innflytjenda meðal kvenna á aldrinum 15 - 49 ára",
        caption = NULL
      )
  ) +
  plot_annotation(
    title = "Mikill munur sést á frjósemi kvenna eftir bakgrunni",
    subtitle = "Konur fæddar utan Íslands eignast færri börn á Íslandi | Þegar fjölgar svo í þeim hóp lækkar frjósemin þegar á heildina er litið",
    caption = str_c(
      "Á myndinni eru íslenskar konur þær konur sem fæddust á Íslandi, foreldrar þeirra fæddust á Íslandi, og afar og ömmur þeirra fæddust á Íslandi.",
      "\n",
      "Innflytjendur eru þær konur þar sem eitt eða fleiri ofangreidra atriða á ekki við."
    )
  ) +
  coord_cartesian(clip = "off") +
  annotation_custom(
    svgparser::read_svg("Gimaldid_Logo.svg"),
    xmin = 1966.2, xmax = 2006,
    ymin = -0.05, ymax = -0.03
  )


p3 

ggsave(
  plot = p3,
  here("Figures", "saman.png"),
  width = 8,
  height = 0.621 * 8,
  scale = 1.6
)

