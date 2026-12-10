# Sirkabát: gögn og kóði

Gögn og R-kóði að baki þáttum [Sirkabáts](https://gimaldid.is), hlaðvarps Gímaldisins um tölurnar í fréttunum og fréttirnar í tölunum.

Hver þáttur á sína möppu undir `episodes/`. Kóðinn er eins og hann var keyrður fyrir þáttinn.

## Keyrsla

```bash
Rscript R/run_episode.R --project episodes/frjosemi/R/tfr_cohort.R
```

Flestir þættir sækja gögn til Hagstofunnar með pakkanum [hagstofa](https://github.com/bgautijonsson/hagstofa). Gögnin geta hafa breyst síðan þátturinn fór í loftið.

## Leyfi

Kóði: MIT. Texti og myndir: CC BY 4.0, getið Sirkabáts. Gögn: leyfi hvers veitanda, sjá `DATA-LICENSES.md`.
