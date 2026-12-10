# Sirkabát: gögn og kóði

Code, processed data and figures behind episodes of **Sirkabát**, an Icelandic podcast about the numbers
in the news: where a number comes from, how it is measured, what it tells us and how it is used.
Sirkabát is part of [Gímaldið](https://gimaldid.is).

This repository is generated from the podcast's working repository: each episode lists in its
`public.toml` exactly which files are published, and the data sources and licences behind them.
`episodes.json` lists the episodes here.

## Layout

| Path | What |
|---|---|
| `episodes/<slug>/` | one episode: its README (how to run it, its data and licences), `R/`, `data/`, `figures/` |
| `R/` | `run_episode.R` (runs an episode's scripts, below) and `metill_shim.R`; shared helpers: `theme_sirkabat.R` (the figures' look), `publish_figure.R`, `episode_paths.R` (`ep_dir()`), `fetch_px.R` |
| `episodes.json` | the episodes in this repository: slug, number, title, date, topic |

## Running an episode

R (4.4 or later) and the packages each episode's README names; most episodes fetch from the public Hagstofa
PX-Web API with the [{hagstofa}](https://github.com/bgautijonsson/hagstofa) package
(`remotes::install_github("bgautijonsson/hagstofa")`). Run the scripts from the repository root, in the order the
episode's README gives, through `R/run_episode.R`, e.g.

```bash
Rscript R/run_episode.R --project episodes/frjosemi/R/tfr_cohort.R
```

The scripts are published exactly as they ran for the episode, and `R/run_episode.R` runs them without changing
them:

- Some scripts load `metill`, a helper package that is not on CRAN; the runner gives them `R/metill_shim.R` instead (the
  same theme and number formats), so `metill` need not be installed.
- Gímaldið's logo is not in this repository; figures are drawn without it.
- An episode that ran as its own R project (`--project` in its README) runs in a scratch copy, `out/<slug>/`, so
  the published figures in `episodes/<slug>/figures/` stay as published and the fresh ones land in `out/<slug>/`.

Scripts that fetch live data draw today's data, which may differ from what aired; each episode's README says
what of its data was saved and what has changed since. Where a Hagstofa table can be cut back exactly to what the
episode could see, it is published as `episodes/<slug>/data/reconstructed/<TABLE>.csv`, labelled as made after the
episode aired, and the runner reads it in place of the live table (delete it to run on today's table).
Figures use the fonts their README names where installed.

## Licences

- Code: MIT (`LICENSE`).
- Our text and figures: CC BY 4.0 (`LICENSE-content`).
- Data: each provider's own licence (`DATA-LICENSES.md`); Hagstofa Íslands publishes under CC BY 4.0.
