# Frjósemi

Þáttur 1 of Sirkabát, published 2025-11-11.

Episode 1 compared Iceland's annual total fertility rate (TFR) with completed cohort fertility (CFR), with each
cohort shifted 30 years forward, after a similar chart by Our World in Data, and compared the fertility of
immigrant women with that of other women. `R/tfr_cohort.R` draws `figures/cfr_tfr.png` from Hagstofa's MAN05202
and MAN05301 (its figures for the cohorts 1976-1990 are Hagstofa's own projection from earlier cohorts).
`R/mynd_124_vs_rest.R` draws `figures/frjosemi.png` from `data/frjosemi_124.csv`, a table Hagstofa prepared on
request for the episode, and MAN05202; it also draws two figures that are not published here. Heimild: Hagstofa
Íslands.

## As aired

Everything here is the analysis as it was in the episode: code, data and figures come from production commit `e046ff6`, and the data are as of 2025-11-11. Later revisions, if any, are published separately and never replace this folder.

Both scripts fetch Hagstofa tables live from the PX-Web API, and the extracts they ran on (2025-11-11) were not
saved; the API serves only the current version. Run today, neither redraws the aired figure exactly:

- `figures/frjosemi.png`: the immigrant and other-women lines come from `data/frjosemi_124.csv`, saved as aired.
  The line for all women is Hagstofa's MAN05202, which now includes 2025. `data/reconstructed/MAN05202.csv` is
  MAN05202 reconstructed on 2026-12-10 by limiting it to years up to 2024, the data available when the episode
  aired on 2025-11-11. It is not a file saved at broadcast. `R/run_episode.R` reads it in place of the live table,
  and the script then redraws the aired figure byte for byte with Gímaldið's logo in place (checked 2026-12-10;
  without the logo the figure is the same but for it). Delete it to run on today's table.
- `figures/cfr_tfr.png`: Hagstofa has since revised MAN05301 (updated 2026-05-05): it added the 1991 cohort and
  revised its projection for the cohorts 1976-1990 (read off the aired figure, the 1990 cohort was about 2.40; the
  table now gives 2.48). MAN05202 comes from the reconstruction above, but MAN05301 is fetched live, so today's run
  draws today's projection.

The scripts are exactly as they ran then, from the episode's own project folder, with the `metill` R package and
Gímaldið's logo. `R/run_episode.R` runs them unchanged without either (see Run); with today's data and the same
logo (drawn with the `svgparser` package, github.com/coolbutuseless/svgparser) it gives files byte-identical to
running them with `metill` (checked 2026-12-10). The figures use the fonts
IBM Plex Serif, Roboto and Lato where installed (all free, from Google Fonts); R falls back to its default font.

## Run

The R packages the scripts load:

```r
install.packages(c("here", "tidyverse", "patchwork", "ggtext", "geomtextpath", "gt", "gtExtras", "glue", "janitor", "ragg", "remotes"))
remotes::install_github("bgautijonsson/hagstofa")
```

From the repository root, in this order (`R/run_episode.R` runs each script unchanged; see the repository README, and the fresh figures land in `out/frjosemi/`):

```bash
Rscript R/run_episode.R --project episodes/frjosemi/R/tfr_cohort.R
Rscript R/run_episode.R --project episodes/frjosemi/R/mynd_124_vs_rest.R
```

## Data

| Dataset | Provider | Tables | Licence | Files |
|---|---|---|---|---|
| Fertility by mother's background, 1998-2024 | Hagstofa Íslands |  | Published with Hagstofa Íslands's agreement; not one of its published tables | `data/frjosemi_124.csv` |
| Fertility and reproduction rates, 1853-2024 (reconstructed) | Hagstofa Íslands | MAN05202 | CC BY 4.0 | `data/reconstructed/MAN05202.csv` |

- **Fertility by mother's background, 1998-2024**: Heimild: Hagstofa Íslands (unnið að beiðni Sirkabáts). Rights: Hagstofa agreed to publication (per Brynjólfur, 2026-12-10). A table Hagstofa prepared on request for the episode: annual total fertility of immigrant women and of all other women
- **Fertility and reproduction rates, 1853-2024 (reconstructed)**: Heimild: Hagstofa Íslands (MAN05202, takmörkuð við árin til 2024). Rights: Hagstofa Íslands publishes its content under CC BY 4.0, crediting Statistics Iceland (statice.is/publications/open-data-access). Reconstructed: 2026-12-10, by limiting MAN05202 to years up to 2024, the data available when the episode aired on 2025-11-11. Not a file saved at broadcast. The column names are today's table's

Code: MIT (`LICENSE`). Text and figures: CC BY 4.0 (`LICENSE-content`). Data: each provider's own licence (`DATA-LICENSES.md`).
