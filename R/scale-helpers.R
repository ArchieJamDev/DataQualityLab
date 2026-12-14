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
# Declaration of scales and data codes.
# ES: Declaración de escalas y códigos de datos.
#
# Pure functions, without jmvcore, that read the user's declaration of scales,
# negatively worded items, score range and missing-value codes, and check it
# before any index is computed (Category A conditions of DEVELOPER_GUIDE.md
# §8). They are tested directly with testthat and reused in the emitted R
# code.
#
# ES: Funciones puras, sin jmvcore, que leen la declaración del usuario de
# escalas, ítems redactados en negativo, rango de puntajes y códigos de
# perdidos, y la comprueban antes de calcular cualquier índice (condiciones
# de Categoría A). Se prueban directamente con testthat y se reutilizan en
# el código R emitido.
# -----------------------------------------------------------------------------

# -----------------------------------------------------------------------------
# .dq_scale_spec()
#
# Input: scales - the `scales` option (a list of list(label =, range =,
#   vars =)); lo, hi - the general valid score range (Data);
#   neg - the negatively worded items.
# Output: list(labels =, items =, ranges =, own =, bad_range =,
#   bad_range_text =, item_min =,
#   item_max =, all =, empty =, repeated =, neg =, neg_outside =). `ranges`
#   holds the valid score range of each dimension (`min`, `max`): its own
#   range when it writes one (listed in `own`), else the general range `lo`
#   to `hi` of Data. `bad_range` holds the dimensions whose minimum is not
#   below their maximum and `bad_range_text` those whose own range cannot be
#   read (both Category A), and `item_min`/`item_max` the range of every
#   item, taken from its dimension. `items` is a named list of item vectors, one per scale
#   that has at least one item; scales without items are listed in `empty`
#   and left out; blank labels become "Dimension k". `repeated` holds items
#   declared in more than one scale, and `neg_outside` negatively worded
#   items that belong to no scale: both are Category A errors, because every
#   index is computed within one construct.
# ES: Salida: list(labels =, items =, all =, empty =, repeated =, neg =,
#   neg_outside =). `items` es una lista con nombre de vectores de ítems, una
#   por escala con al menos un ítem; las escalas vacías se listan en `empty`
#   y se omiten; las etiquetas en blanco pasan a "Dimension k". `repeated`
#   contiene los ítems declarados en más de una escala y `neg_outside` los
#   ítems negativos que no pertenecen a ninguna escala: ambos son errores de
#   Categoría A, porque cada índice se calcula dentro de un constructo.
# -----------------------------------------------------------------------------
.dq_scale_spec <- function(scales, neg = character(0), lo = 1, hi = 5) {
    labels <- character(0)
    items <- list()
    empty <- character(0)
    ranges <- list()
    own <- character(0)
    bad_text <- character(0)
    for (k in seq_along(scales)) {
        label <- scales[[k]]$label
        if (is.null(label) || length(label) != 1 || is.na(label) || !nzchar(trimws(label)))
            label <- paste("Dimension", k)
        label <- trimws(label)
        vars <- unlist(scales[[k]]$vars)
        if (length(vars) == 0) {
            empty <- c(empty, label)
            next
        }
        # Two scales with the same label stay distinguishable.
        # ES: Dos escalas con la misma etiqueta siguen distinguiéndose.
        if (label %in% labels)
            label <- paste0(label, " (", k, ")")
        labels <- c(labels, label)
        items[[label]] <- as.character(vars)
        # An own range only when the dimension writes one; otherwise the
        # general range of Data applies.
        # ES: Rango propio solo si la dimensión lo escribe; si no, aplica el
        # rango general de Datos.
        parsed <- .dq_parse_range(scales[[k]]$range)
        if (is.null(parsed)) {
            ranges[[label]] <- c(min = lo, max = hi)
        } else if (any(is.na(parsed))) {
            bad_text <- c(bad_text, paste0(label, " ('", trimws(paste(unlist(scales[[k]]$range), collapse = "")), "')"))
            ranges[[label]] <- c(min = lo, max = hi)
        } else {
            ranges[[label]] <- c(min = parsed[1], max = parsed[2])
            own <- c(own, label)
        }
    }
    all <- unlist(items, use.names = FALSE)
    neg <- as.character(unlist(neg))
    bad_range <- labels[vapply(ranges, function(r) !(r[["min"]] < r[["max"]]), logical(1))]
    # Lowest and highest valid score of every item, from its dimension.
    # ES: Puntaje válido mínimo y máximo de cada ítem, según su dimensión.
    item_min <- unlist(lapply(labels, function(l) stats::setNames(rep(ranges[[l]][["min"]], length(items[[l]])), items[[l]])))
    item_max <- unlist(lapply(labels, function(l) stats::setNames(rep(ranges[[l]][["max"]], length(items[[l]])), items[[l]])))
    list(labels = labels,
         items = items,
         ranges = ranges,
         own = own,
         bad_range = bad_range,
         bad_range_text = bad_text,
         item_min = if (is.null(item_min)) numeric(0) else item_min[!duplicated(names(item_min))],
         item_max = if (is.null(item_max)) numeric(0) else item_max[!duplicated(names(item_max))],
         all = unique(all),
         empty = empty,
         repeated = unique(all[duplicated(all)]),
         neg = intersect(neg, all),
         neg_outside = setdiff(neg, all))
}

# -----------------------------------------------------------------------------
# .dq_parse_codes()
#
# Input: text - the `missCodes` option, numbers separated by commas,
#   semicolons or spaces.
# Output: list(ok =, codes =, bad =): the numeric codes, and the pieces that
#   are not numbers (a Category A error, so a typo never silently leaves a
#   code out of the count).
# ES: Salida: list(ok =, codes =, bad =): los códigos numéricos y los
#   fragmentos que no son números (error de Categoría A, para que una errata
#   nunca deje un código fuera del conteo sin avisar).
# -----------------------------------------------------------------------------
.dq_parse_codes <- function(text) {
    if (is.null(text) || length(text) == 0 || is.na(text))
        text <- ""
    pieces <- trimws(unlist(strsplit(as.character(text), "[,; ]+")))
    pieces <- pieces[nzchar(pieces)]
    values <- suppressWarnings(as.numeric(pieces))
    list(ok = !anyNA(values), codes = unique(values[!is.na(values)]), bad = pieces[is.na(values)])
}

# -----------------------------------------------------------------------------
# .dq_short_scales()
#
# Input: spec - the result of .dq_scale_spec().
# Output: list(even_odd =, person_fit =, too_few_scales =): the scales left
#   out of even-odd consistency (fewer than 4 items) and of person fit (fewer
#   than 6), and whether fewer than 3 scales were declared, in which case
#   even-odd consistency is not computed because the correlation between
#   halves needs at least 3 pairs of scores per person (ARCHITECTURE.md §16).
#   These are Category B warnings, never errors.
# ES: Salida: las escalas que quedan fuera de par-impar (menos de 4 ítems) y
#   del ajuste persona (menos de 6), y si se declararon menos de 3 escalas,
#   en cuyo caso par-impar no se calcula porque la correlación entre mitades
#   necesita al menos 3 pares de puntuaciones por persona. Son avisos de
#   Categoría B, nunca errores.
# -----------------------------------------------------------------------------
.dq_short_scales <- function(spec) {
    n <- vapply(spec$items, length, integer(1))
    list(even_odd = names(n)[n < 4],
         person_fit = names(n)[n < 6],
         too_few_scales = length(n) < 3)
}

# -----------------------------------------------------------------------------
# .dq_parse_range()
#
# Input: text - the own range of a dimension: two whole numbers such as
#   "1-8", "1 - 8", "0 to 10", "-3, 3" or "1 a 7".
# Output: NULL when empty (the general range applies), c(min, max) when
#   readable, c(NA, NA) when not (a Category A error).
# ES: Rango propio de una dimensión, dos enteros como "1-8" o "0 a 10".
#   Devuelve NULL si está vacío (aplica el rango general), c(min, max) si se
#   puede leer y c(NA, NA) si no.
# -----------------------------------------------------------------------------
.dq_parse_range <- function(text) {
    text <- trimws(paste(unlist(text), collapse = " "))
    if (length(text) == 0 || is.na(text) || !nzchar(text))
        return(NULL)
    m <- regmatches(text, regexec(
        "^(-?[0-9]+)\\s*(?:-|\u2013|to|a|,|;|\\s)\\s*(-?[0-9]+)$", text, perl = TRUE))[[1]]
    if (length(m) != 3)
        return(c(NA_real_, NA_real_))
    as.numeric(m[2:3])
}
