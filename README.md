# Sirkabát: gögn og kóði

Hér eru kóðinn, unnin gögn og myndir að baki þáttum **Sirkabáts**, íslensks hlaðvarps um tölurnar í fréttunum:
hvaðan talan kemur, hvernig hún er mæld, hvað hún segir okkur og hvernig hún er notuð. Sirkabát er hluti af
[Gímaldinu](https://gimaldid.is).

Þessi geymsla er búin til úr vinnugeymslu hlaðvarpsins. Í `public.toml` hvers þáttar kemur nákvæmlega fram hvaða
skrár eru birtar, hvaðan gögnin koma og með hvaða leyfi. Í `episodes.json` er listi yfir þættina sem hér eru.

## Skipulag

| Slóð | Hvað |
|---|---|
| `episodes/<slug>/` | einn þáttur: README-skrá (hvernig hann er keyrður, gögnin og leyfin), `R/`, `data/`, `figures/` |
| `R/` | `run_episode.R` (keyrir forskriftir þáttar, sjá hér að neðan) og `metill_shim.R`; sameiginleg hjálparföll: `theme_sirkabat.R` (útlit myndanna), `publish_figure.R`, `episode_paths.R` (`ep_dir()`), `fetch_px.R` |
| `episodes.json` | þættirnir í þessari geymslu: auðkenni (slug), númer, titill, dagsetning, efni |

## Að keyra þátt

Það þarf R (4.4 eða nýrra) og pakkana sem nefndir eru í README-skrá hvers þáttar. Flestir þættir sækja gögn í
opið PX-Web-viðmót Hagstofunnar með pakkanum [{hagstofa}](https://github.com/bgautijonsson/hagstofa)
(`remotes::install_github("bgautijonsson/hagstofa")`). Forskriftirnar eru keyrðar úr rót geymslunnar, í þeirri röð
sem README-skrá þáttarins segir, með `R/run_episode.R`, til dæmis:

```bash
Rscript R/run_episode.R --project episodes/frjosemi/R/tfr_cohort.R
```

Forskriftirnar eru birtar nákvæmlega eins og þær voru keyrðar fyrir þáttinn og `R/run_episode.R` keyrir þær án
þess að breyta þeim:

- Sumar forskriftir hlaða pakkanum `metill`, hjálparpakka sem er ekki á CRAN. Keyrsluforritið hleður
  `R/metill_shim.R` í stað `metill` (sama útlit og sama talnasnið), svo ekki þarf að setja `metill` upp.
- Merki Gímaldisins er ekki í þessari geymslu og myndirnar eru teiknaðar án þess.
- Þáttur sem var keyrður sem sérstakt R-verkefni (`--project` í README-skrá hans) er keyrður í vinnuafriti,
  `out/<slug>/`. Þannig haldast birtu myndirnar í `episodes/<slug>/figures/` óbreyttar og nýju myndirnar lenda í
  `out/<slug>/`.

Forskriftir sem sækja gögn beint nota gögn dagsins í dag, sem geta verið önnur en þau sem notuð voru í þættinum.
Í README-skrá hvers þáttar kemur fram hvaða gögn voru vistuð og hvað hefur breyst síðan. Þegar hægt er að skera
töflu Hagstofunnar nákvæmlega niður í það sem þátturinn hafði aðgang að er hún birt sem
`episodes/<slug>/data/reconstructed/<TABLE>.csv` og þess getið að hún hafi verið gerð eftir að þátturinn fór í
loftið. Keyrsluforritið les hana í stað töflunnar á vefnum (eyddu skránni til að keyra á töflu dagsins). Myndirnar nota
leturgerðirnar sem README-skrá þáttarins nefnir, séu þær uppsettar.

## Leyfi

- **Kóði**: MIT-leyfi (`LICENSE`). Það má nota kóðann, breyta honum og dreifa honum, líka í söluskyni, ef
  höfundarréttar- og leyfisyfirlýsingin fylgir með. Kóðinn er látinn í té án nokkurrar ábyrgðar. Sjá
  [opensource.org/license/mit](https://opensource.org/license/mit).
- **Texti og myndir okkar**: Creative Commons Attribution 4.0 International, CC BY 4.0 (`LICENSE-content`). Það má
  afrita efnið, dreifa því og aðlaga það í hvaða tilgangi sem er, líka í söluskyni, ef höfundar er getið
  („Sirkabát (gimaldid.is)“ með tengli á þessa geymslu), vísað í leyfið og tekið fram ef efninu var breytt. Samantekt á íslensku:
  [creativecommons.org/licenses/by/4.0/deed.is](https://creativecommons.org/licenses/by/4.0/deed.is). Ekki er til
  opinber íslensk þýðing á lagatexta leyfisins, svo enski textinn gildir.
- **Gögn**: samkvæmt leyfisskilmálum hvers gagnaveitanda (`DATA-LICENSES.md`). Hagstofa Íslands birtir efni sitt undir CC BY 4.0.

Leyfistextarnir sjálfir, `LICENSE` og `LICENSE-content`, eru á ensku því þeir eru hinir opinberu lagatextar.
