#' Sækir PX-Web-töflu Hagstofu Íslands sem tibble
#'
#' Hjúpur um JSON-viðmót PX-Web. Fyrir stakar fyrirspurnir við undirbúning þátta.
#' Þættirnir nota yfirleitt pakkann {hagstofa}
#' (https://github.com/bgautijonsson/hagstofa), sem gerir það sama með frestaðri síun (lazy filtering).
#'
#' @param table_path Slóð undir rót viðmótsins, t.d.
#'   "Samfelag/vinnumarkadur/vinnumarkadsrannsokn/VIN01000.px"
#' @param query Nefndur listi af síum á breytur; sjá leiðbeiningar PX-Web.
#'   Tómur list() sækir öll gildi.
#' @param lang "en" eða "is".
#' @return Tibble.
#'
#' @examples
#' fetch_px(
#'   "Samfelag/vinnumarkadur/skradatvinnuleysi/VIN02101.px",
#'   query = list(`Mánuður` = "2026M03"),
#'   lang  = "is"
#' )
fetch_px <- function(table_path, query = list(), lang = c("is", "en")) {
  lang <- match.arg(lang)
  base <- sprintf("https://px.hagstofa.is/px%s/api/v1/%s/", lang, lang)
  url <- paste0(base, table_path)

  body <- list(
    query = lapply(names(query), function(k) {
      list(
        code = k,
        selection = list(filter = "item", values = as.list(query[[k]]))
      )
    }),
    response = list(format = "json-stat2")
  )

  resp <- httr2::request(url) |>
    httr2::req_body_json(body) |>
    httr2::req_perform()

  parsed <- httr2::resp_body_json(resp)
  px_to_tibble(parsed)
}

px_to_tibble <- function(jsonstat2) {
  dims <- jsonstat2$dimension
  ids <- jsonstat2$id

  # Gildi flokka verða að fylgja `index`-röð json-stat2 sjálfs, ekki röðinni sem
  # `label`-hluturinn lendir í þegar hann er lesinn.
  levels_of <- function(d) {
    cd  <- dims[[d]]$category
    idx <- cd$index
    codes <- if (is.null(idx)) names(cd$label)
             else if (is.list(idx)) names(idx)[order(unlist(idx))]
             else unlist(idx)
    if (is.null(cd$label)) codes else unname(unlist(cd$label)[codes])
  }

  # json-stat2 geymir `value` í línuröð: SÍÐASTA víddin breytist hraðast.
  # expand.grid() breytir FYRSTU víddinni hraðast, svo hún er byggð í öfugri röð og
  # dálkunum snúið aftur. Ef þetta fer úrskeiðis lendir hver tala án viðvörunar á
  # röngu merki þegar tvær eða fleiri víddir hafa fleiri en eitt gildi.
  grid <- expand.grid(rev(lapply(ids, levels_of)), stringsAsFactors = FALSE)
  grid <- grid[, rev(seq_along(ids)), drop = FALSE]
  names(grid) <- ids

  # `value` í json-stat2 getur verið þéttur vigur (array), fylltur með null eða
  # gisinn (hlutur með 0-byggðum línulegum vísum). unlist() sleppir null án viðvörunar
  # og hliðrar gildunum, svo vigur í fullri lengd er byggður sérstaklega.
  n <- nrow(grid)
  raw <- jsonstat2$value
  out <- rep(NA_real_, n)
  if (!is.null(names(raw)) && length(names(raw))) {
    idx <- as.integer(names(raw)) + 1L
    out[idx] <- as.numeric(unlist(raw))
  } else {
    v <- vapply(raw, function(z) if (is.null(z)) NA_real_ else as.numeric(z), numeric(1))
    out[seq_along(v)] <- v
  }

  tibble::as_tibble(grid) |>
    dplyr::mutate(value = out)
}
