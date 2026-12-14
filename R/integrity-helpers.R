# -----------------------------------------------------------------------------
# DataQualityLab
# A jamovi module for questionnaire data-quality screening and evidence-based
# methodological decision support on careless responding and person fit.
#
# Copyright (C) 2026 Arquímedes De León Chacón Chacón
#
# This file is part of DataQualityLab.
#
# DataQualityLab is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License,
# or (at your option) any later version.
#
# DataQualityLab is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
# See the GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with DataQualityLab.
# If not, see https://www.gnu.org/licenses/.
# -----------------------------------------------------------------------------

# -----------------------------------------------------------------------------
# Integrity of the data file (block 1): pure functions, without jmvcore, so
# that they can be tested on their own and reproduced in plain R.
#
# Definitions used everywhere in the module:
#   * a missing-value code is a value listed in Codes for missing values;
#   * an out-of-range score is any other number outside the valid range;
#   * an answer is usable when it is a number, not a code and within range;
#   * missing (%) counts every answer that is not usable: empty cells,
#     missing-value codes, out-of-range scores and text that is not a number.
# Non-integer scores within range are usable but counted, because a Likert
# item should only hold whole numbers.
#
# ES: Integridad del archivo de datos (bloque 1): funciones puras, sin
# jmvcore, para poder probarlas por separado y reproducirlas en R.
# Definiciones usadas en todo el módulo:
#   * un código de perdido es un valor listado en Códigos de valores perdidos;
#   * una puntuación fuera de rango es cualquier otro número fuera del rango
#     válido;
#   * una respuesta es utilizable si es un número, no es código y está en
#     rango;
#   * perdidos (%) cuenta toda respuesta no utilizable: celdas vacías, códigos
#     de perdido, puntuaciones fuera de rango y texto que no es un número.
# Las puntuaciones no enteras dentro del rango son utilizables pero se
# cuentan, porque un ítem Likert solo debería tener números enteros.
# -----------------------------------------------------------------------------

# -----------------------------------------------------------------------------
# .dq_as_number()
#
# Input: x - a column as jamovi delivers it (numeric, integer or factor).
# Output: the numbers it holds; a factor is read through its labels, so that
#   a nominal column coded 1-5 keeps its values. Text that is not a number
#   becomes NA and is counted in attribute "text".
# ES: Los números de una columna; un factor se lee por sus etiquetas. El texto
#   que no es número pasa a NA y se cuenta en el atributo "text".
# -----------------------------------------------------------------------------
.dq_as_number <- function(x) {
    if (is.factor(x) || is.character(x)) {
        chr <- trimws(as.character(x))
        out <- suppressWarnings(as.numeric(chr))
        text <- sum(!is.na(chr) & nzchar(chr) & is.na(out))
    } else {
        out <- as.numeric(x)
        text <- 0L
    }
    attr(out, "text") <- as.integer(text)
    out
}

# -----------------------------------------------------------------------------
# .dq_integrity()
#
# Input:
#   raw        - data frame of the declared items (columns as jamovi gives
#                them), rows in the order of the data set.
#   lo, hi     - valid score range: one value for every item, or one per
#                item (the range of its dimension).
#   codes      - numeric vector of missing-value codes.
#   scale_of   - named character vector: item -> dimension label.
#   rare_pct   - a category is rare below this % of usable answers.
#   fc_pct     - floor or ceiling above this % of usable answers.
#   person_pct - a respondent is flagged above this % of missing items.
#   id         - optional vector of respondent IDs (NULL when none).
#   row_names  - row numbers to report (jamovi's, 1-based).
# Output: list with
#   items      - data frame, one row per item (see .r.yaml intItems), plus
#                `flags` (list of flag codes per item), `rare` (list of
#                rare categories with their %), `oor` (the out-of-range
#                values found) and `observed` (lowest and highest number
#                found, codes left out).
#   usable     - numeric matrix of usable answers (NA otherwise), for the
#                later blocks.
#   person     - data frame: row, missing (n), missing_pct, flagged.
#   bands      - data frame: band code, n, pct.
#   dup_id     - list of groups (character vectors of row numbers) sharing an ID.
#   dup_rows   - list of groups of rows with identical answers to every item.
#   zero_var   - data frame: item, value (the only usable value, NA if none).
#   overall_missing_pct - % of item answers that are not usable.
#   text_cells - number of cells with text that is not a number.
# ES: Devuelve la tabla por ítem, la matriz de respuestas utilizables, los
#   perdidos por persona y sus franjas, los grupos de ID y filas duplicadas,
#   los ítems sin variabilidad y el % global de perdidos.
# -----------------------------------------------------------------------------
.dq_integrity <- function(raw, lo, hi, codes = numeric(0), scale_of = NULL,
                          rare_pct = 5, fc_pct = 15, person_pct = 20,
                          id = NULL, row_names = NULL) {
    raw <- as.data.frame(raw, check.names = FALSE, stringsAsFactors = FALSE)
    items <- names(raw)
    n <- nrow(raw)
    if (is.null(row_names))
        row_names <- as.character(seq_len(n))
    row_names <- as.character(row_names)

    cols <- lapply(raw, .dq_as_number)
    text <- vapply(cols, function(x) attr(x, "text"), integer(1))
    num <- matrix(unlist(lapply(cols, as.vector), use.names = FALSE), nrow = n,
                  dimnames = list(NULL, items))

    present <- !is.na(num)
    is_code <- present & (num %in% codes)
    dim(is_code) <- dim(num)
    lo <- rep_len(as.numeric(lo), length(items))
    hi <- rep_len(as.numeric(hi), length(items))
    below <- sweep(num, 2, lo, `<`)
    above <- sweep(num, 2, hi, `>`)
    out_range <- present & !is_code & (below | above)
    out_range[is.na(out_range)] <- FALSE
    usable <- num
    usable[is_code | out_range] <- NA
    non_int <- !is.na(usable) & abs(usable - round(usable)) > 1e-8

    item_rows <- lapply(seq_along(items), function(j) {
        lo <- lo[j]
        hi <- hi[j]
        categories <- if (hi - lo <= 10 && lo == round(lo) && hi == round(hi)) seq(lo, hi) else NULL
        x <- usable[, j]
        x <- x[!is.na(x)]
        nv <- length(x)
        pct <- function(k) if (nv == 0) NA_real_ else 100 * k / nv
        tab <- table(x)
        modal <- if (nv == 0) NA_real_ else pct(max(tab))
        rare <- numeric(0)
        if (!is.null(categories) && nv > 0) {
            share <- vapply(categories, function(k) pct(sum(abs(x - k) < 1e-8)), numeric(1))
            names(share) <- categories
            rare <- share[share < rare_pct]
        }
        floor_pct <- pct(sum(abs(x - lo) < 1e-8))
        ceil_pct <- pct(sum(abs(x - hi) < 1e-8))
        distinct <- length(unique(x))
        flags <- character(0)
        if (nv == 0) flags <- c(flags, "no_usable")
        else if (distinct <= 1) flags <- c(flags, "zero_var")
        if (sum(out_range[, j]) > 0) flags <- c(flags, "out_range")
        if (sum(non_int[, j]) > 0) flags <- c(flags, "non_int")
        if (text[j] > 0) flags <- c(flags, "text")
        if (nv > 0 && distinct > 1) {
            if (floor_pct > fc_pct) flags <- c(flags, "floor")
            if (ceil_pct > fc_pct) flags <- c(flags, "ceiling")
            if (length(rare) > 0) flags <- c(flags, "rare")
        }
        list(item = items[j],
             scale = if (is.null(scale_of)) "" else unname(scale_of[items[j]]),
             missPct = 100 * sum(is.na(usable[, j])) / max(n, 1),
             outRange = sum(out_range[, j]),
             nonInt = sum(non_int[, j]),
             suspicious = sum(is_code[, j]),
             text = text[[j]],
             sd = if (nv > 1) stats::sd(x) else NA_real_,
             modalPct = modal,
             floorPct = floor_pct,
             ceilPct = ceil_pct,
             valid = nv,
             only = if (nv > 0 && distinct == 1) x[1] else NA_real_,
             oor = num[out_range[, j], j],
             observed = {
                 v <- num[present[, j] & !is_code[, j], j]
                 if (length(v) == 0) c(NA_real_, NA_real_) else range(v)
             },
             flags = flags,
             rare = rare)
    })

    item_df <- data.frame(
        item = vapply(item_rows, `[[`, "", "item"),
        scale = vapply(item_rows, function(r) as.character(r$scale), ""),
        missPct = vapply(item_rows, `[[`, 0, "missPct"),
        outRange = vapply(item_rows, function(r) as.integer(r$outRange), 0L),
        nonInt = vapply(item_rows, function(r) as.integer(r$nonInt), 0L),
        suspicious = vapply(item_rows, function(r) as.integer(r$suspicious), 0L),
        text = vapply(item_rows, function(r) as.integer(r$text), 0L),
        sd = vapply(item_rows, `[[`, 0, "sd"),
        modalPct = vapply(item_rows, `[[`, 0, "modalPct"),
        floorPct = vapply(item_rows, `[[`, 0, "floorPct"),
        ceilPct = vapply(item_rows, `[[`, 0, "ceilPct"),
        valid = vapply(item_rows, function(r) as.integer(r$valid), 0L),
        stringsAsFactors = FALSE)
    item_df$flags <- lapply(item_rows, `[[`, "flags")
    item_df$rare <- lapply(item_rows, `[[`, "rare")
    item_df$oor <- lapply(item_rows, `[[`, "oor")
    item_df$observed <- lapply(item_rows, `[[`, "observed")

    # Respondents: missing items over every declared item.
    # ES: Personas: ítems perdidos sobre todos los ítems declarados.
    miss_n <- rowSums(is.na(usable))
    miss_pct <- if (length(items) > 0) 100 * miss_n / length(items) else rep(0, n)
    person <- data.frame(row = row_names, missing = as.integer(miss_n), missing_pct = miss_pct,
                         flagged = miss_pct > person_pct, stringsAsFactors = FALSE)
    half <- person_pct / 2
    band <- ifelse(miss_pct == 0, "none",
            ifelse(miss_pct <= half, "low",
            ifelse(miss_pct <= person_pct, "mid", "high")))
    bands <- data.frame(band = c("none", "low", "mid", "high"), stringsAsFactors = FALSE)
    bands$n <- vapply(bands$band, function(b) sum(band == b), integer(1))
    bands$pct <- if (n > 0) 100 * bands$n / n else rep(NA_real_, 4)

    # Duplicates: repeated IDs (non-missing) and rows with identical answers
    # to every item (rows with no answer at all are left out: they are
    # already counted as missing).
    # ES: Duplicados: ID repetidos (no perdidos) y filas con respuestas
    # idénticas en todos los ítems (se excluyen las filas sin ninguna
    # respuesta: ya cuentan como perdidas).
    groups_of <- function(key, keep) {
        key <- key[keep]
        rows <- row_names[keep]
        dup <- key %in% key[duplicated(key)]
        if (!any(dup))
            return(list())
        split_rows <- split(rows[dup], factor(key[dup], levels = unique(key[dup])))
        unname(split_rows)
    }
    dup_id <- list()
    if (!is.null(id)) {
        idc <- trimws(as.character(id))
        dup_id <- groups_of(idc, !is.na(idc) & nzchar(idc))
    }
    answered <- rowSums(present) > 0
    row_key <- apply(num, 1, function(r) paste(ifelse(is.na(r), "NA", format(r, digits = 15)), collapse = "\r"))
    dup_rows <- if (n > 1 && length(items) > 1) groups_of(row_key, answered) else list()

    zero <- item_df$valid > 0 & vapply(item_df$flags, function(f) "zero_var" %in% f, logical(1))
    zero_var <- data.frame(item = item_df$item[zero], scale = item_df$scale[zero],
                           value = vapply(item_rows[zero], `[[`, 0, "only"), stringsAsFactors = FALSE)

    list(items = item_df, usable = usable, person = person, bands = bands,
         dup_id = dup_id, dup_rows = dup_rows, zero_var = zero_var,
         overall_missing_pct = if (length(usable) > 0) 100 * mean(is.na(usable)) else NA_real_,
         text_cells = sum(text))
}

# -----------------------------------------------------------------------------
# .dq_rows_label()
#
# Input: rows - character vector of row numbers; max - how many to show.
# Output: "3, 17, 25" or "3, 17, 25 ... (+12)".
# ES: Lista de filas, recortada con el número de filas no mostradas.
# -----------------------------------------------------------------------------
.dq_rows_label <- function(rows, max = 15) {
    if (length(rows) <= max)
        return(paste(rows, collapse = ", "))
    paste0(paste(rows[seq_len(max)], collapse = ", "), " ... (+", length(rows) - max, ")")
}

# -----------------------------------------------------------------------------
# .dq_pct_label()
#
# Input: x - a percentage. Output: "20", "7.5" or "33.3" (one decimal at most).
# ES: Un porcentaje con un decimal como máximo, sin ceros sobrantes.
# -----------------------------------------------------------------------------
.dq_pct_label <- function(x) {
    x <- suppressWarnings(as.numeric(x))
    if (length(x) == 0 || is.na(x))
        return("")
    out <- formatC(round(x, 1), format = "f", digits = 1)
    sub("\\.0$", "", out)
}
