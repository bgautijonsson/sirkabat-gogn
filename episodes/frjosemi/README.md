# Frjósemi

Þáttur 1 af Sirkabáti, birtur 11. nóvember 2025.

Í 1. þætti var heildarfrjósemi á Íslandi ár hvert (TFR) borin saman við fullnaðarfrjósemi árganga (CFR), þar sem
hver árgangur er færður 30 ár fram í tímann, að fyrirmynd svipaðrar myndar frá Our World in Data. Einnig var
frjósemi innflytjendakvenna borin saman við frjósemi annarra kvenna. `R/tfr_cohort.R` teiknar `figures/cfr_tfr.png`
úr töflum Hagstofunnar MAN05202 og MAN05301 (tölur MAN05301 fyrir árgangana 1976–1990 eru spá Hagstofunnar sjálfrar
út frá eldri árgöngum). `R/mynd_124_vs_rest.R` teiknar `figures/frjosemi.png` úr `data/frjosemi_124.csv`, töflu
sem Hagstofan vann að beiðni fyrir þáttinn, og MAN05202; forskriftin teiknar líka tvær myndir sem eru ekki birtar hér.
Heimild: Hagstofa Íslands.

## Eins og þátturinn fór í loftið

Allt hér er greiningin eins og hún var í þættinum: kóðinn, gögnin og myndirnar eru teknar úr vinnugeymslu hlaðvarpsins eins og hún var í færslu (commit) `e046ff6` og gögnin eru eins og þau stóðu 11. nóvember 2025. Síðari útgáfur greiningarinnar, ef einhverjar verða, eru birtar sérstaklega og koma aldrei í stað þessarar möppu.

Báðar forskriftirnar sækja töflur Hagstofunnar beint úr PX-Web-viðmótinu og útdrættirnir sem þær voru keyrðar á
(11. nóvember 2025) voru ekki vistaðir, því viðmótið afhendir aðeins nýjustu útgáfu hverrar töflu. Séu þær keyrðar
í dag teiknar hvorug forskriftin nákvæmlega sömu mynd og í þættinum:

- `figures/frjosemi.png`: línurnar fyrir innflytjendakonur og aðrar konur koma úr `data/frjosemi_124.csv`, sem
  var vistuð eins og hún var notuð í þættinum. Línan fyrir allar konur kemur úr töflu Hagstofunnar MAN05202, sem
  nær nú líka yfir árið 2025. `data/reconstructed/MAN05202.csv` er MAN05202 endurgerð 10. desember 2026 með því að
  takmarka hana við árin til og með 2024, þau gögn sem lágu fyrir þegar þátturinn fór í loftið 11. nóvember 2025.
  Hún er ekki skrá sem var vistuð við útsendingu. `R/run_episode.R` les hana í stað töflunnar á vefnum og
  forskriftin teiknar þá sömu mynd og í þættinum, bæti fyrir bæti, þegar merki Gímaldisins er til staðar (athugað
  10. desember 2026; án merkisins er myndin eins að öðru leyti). Eyddu skránni til að keyra á töflu dagsins.
- `figures/cfr_tfr.png`: Hagstofan hefur síðan endurskoðað MAN05301 (uppfærð 5. maí 2026). Hún bætti við
  árganginum 1991 og endurskoðaði spá sína fyrir árgangana 1976–1990 (af myndinni í þættinum má lesa um 2,40 fyrir
  árganginn 1990; taflan gefur nú 2,48). MAN05202 kemur úr endurgerðinni hér að ofan en MAN05301 er sótt beint, svo
  keyrsla í dag teiknar spá dagsins í dag.

Forskriftirnar eru nákvæmlega eins og þær voru keyrðar þá, úr verkefnismöppu þáttarins, með R-pakkanum `metill`
og merki Gímaldisins. `R/run_episode.R` keyrir þær óbreyttar án hvors tveggja (sjá Keyrsla). Með gögnum dagsins
og sama merki (teiknuðu með pakkanum `svgparser`, github.com/coolbutuseless/svgparser) gefur keyrsluforritið
nákvæmlega sömu skrár, bæti fyrir bæti, og þegar forskriftirnar eru keyrðar með `metill` (athugað 10. desember 2026). Myndirnar nota
leturgerðirnar IBM Plex Serif, Roboto og Lato séu þær uppsettar (allar ókeypis, frá Google Fonts); annars notar R
sjálfgefið letur sitt.

## Keyrsla

R-pakkarnir sem forskriftirnar hlaða:

```r
install.packages(c("here", "tidyverse", "patchwork", "ggtext", "geomtextpath", "gt", "gtExtras", "glue", "janitor", "ragg", "remotes"))
remotes::install_github("bgautijonsson/hagstofa")
```

Úr rót geymslunnar, í þessari röð (`R/run_episode.R` keyrir hverja forskrift óbreytta; sjá README-skrá geymslunnar. Nýju myndirnar lenda í `out/frjosemi/`):

```bash
Rscript R/run_episode.R --project episodes/frjosemi/R/tfr_cohort.R
Rscript R/run_episode.R --project episodes/frjosemi/R/mynd_124_vs_rest.R
```

## Gögn

| Gagnasafn | Veitandi | Töflur | Leyfi | Skrár |
|---|---|---|---|---|
| Frjósemi eftir bakgrunni móður, 1998–2024 | Hagstofa Íslands |  | Birt með samþykki Hagstofu Íslands; ekki meðal birtra taflna hennar | `data/frjosemi_124.csv` |
| Frjósemi og fólksfjölgunarhlutfall, 1853–2024 (endurgerð) | Hagstofa Íslands | MAN05202 | CC BY 4.0 | `data/reconstructed/MAN05202.csv` |

- **Frjósemi eftir bakgrunni móður, 1998–2024**: Heimild: Hagstofa Íslands (unnið að beiðni Sirkabáts). Grundvöllur birtingar: Hagstofan samþykkti birtinguna (að sögn Brynjólfs, 10. desember 2026). Tafla sem Hagstofan vann að beiðni fyrir þáttinn: heildarfrjósemi innflytjendakvenna og allra annarra kvenna ár hvert
- **Frjósemi og fólksfjölgunarhlutfall, 1853–2024 (endurgerð)**: Heimild: Hagstofa Íslands (MAN05202, takmörkuð við árin til og með 2024). Grundvöllur birtingar: Hagstofa Íslands birtir efni sitt undir CC BY 4.0-leyfi, sem krefst þess að Hagstofu Íslands sé getið sem heimildar (statice.is/publications/open-data-access). Endurgerð: 10. desember 2026, með því að takmarka MAN05202 við árin til og með 2024, þau gögn sem lágu fyrir þegar þátturinn fór í loftið 11. nóvember 2025. Ekki skrá sem var vistuð við útsendingu. Dálkaheitin eru heiti töflunnar eins og hún er í dag

Kóði: MIT-leyfi (`LICENSE`). Texti og myndir: CC BY 4.0 (`LICENSE-content`). Gögn: samkvæmt leyfisskilmálum hvers gagnaveitanda (`DATA-LICENSES.md`).
