#' Fetch a Hagstofa Íslands PX-Web table as a tibble
#'
#' Wraps the PX-Web JSON API. For one-off queries during episode prep.
#' The episodes mostly use the {hagstofa} package
#' (https://github.com/bgautijonsson/hagstofa), which does the same with lazy filtering.
#'
#' @param table_path Path under the API root, e.g.
#'   "Samfelag/vinnumarkadur/vinnumarkadsrannsokn/VIN01000.px"
#' @param query Named list of variable filters; see PX-Web docs.
#'   Pass an empty list() to retrieve all values.
#' @param lang "en" or "is".
#' @return A tibble.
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

  # Category values must follow json-stat2's own `index` order, not the order the
  # `label` object happens to deserialise in.
  levels_of <- function(d) {
    cd  <- dims[[d]]$category
    idx <- cd$index
    codes <- if (is.null(idx)) names(cd$label)
             else if (is.list(idx)) names(idx)[order(unlist(idx))]
             else unlist(idx)
    if (is.null(cd$label)) codes else unname(unlist(cd$label)[codes])
  }

  # json-stat2 stores `value` row-major: the LAST dimension varies fastest.
  # expand.grid() varies the FIRST fastest, so build it reversed and put the
  # columns back. Getting this wrong silently attaches every number to the wrong
  # label whenever two or more dimensions have more than one level.
  grid <- expand.grid(rev(lapply(ids, levels_of)), stringsAsFactors = FALSE)
  grid <- grid[, rev(seq_along(ids)), drop = FALSE]
  names(grid) <- ids

  # json-stat2 `value` may be dense (array), null-padded, or sparse (an object
  # keyed by 0-based linear index). unlist() silently drops nulls and misaligns,
  # so reconstruct a full-length vector explicitly.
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
