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
# Shared edge-case data fixtures and helpers.
# ES: Datos compartidos para casos límite y funciones auxiliares.
#
# The analysis is exercised on input built here: a clean questionnaire with
# three scales on a 1-5 format (the positive control), item names with
# special characters, an item declared in two scales, and a negatively worded
# item outside every scale. Each later phase adds the pathological data of
# its block (missing codes, duplicates, careless patterns, misfit).
#
# ES: El análisis se prueba con datos construidos aquí: un cuestionario
# limpio con tres escalas en formato 1-5 (el control positivo), nombres de
# ítems con caracteres especiales, un ítem declarado en dos escalas y un
# ítem negativo fuera de toda escala. Cada fase posterior agrega los datos
# patológicos de su bloque.
# -----------------------------------------------------------------------------

# Graded responses on 1..5 for `scales` scales of `items` items each; the
# last item of every scale is negatively worded (scored in reverse).
# ES: Respuestas graduadas en 1..5 para `scales` escalas de `items` ítems
# cada una; el último ítem de cada escala está redactado en negativo.
edgeQuestionnaire <- function(n = 200, scales = 3, items = 6, seed = 20261213) {
    withr::local_seed(seed)
    out <- list()
    for (s in seq_len(scales)) {
        theta <- stats::rnorm(n)
        for (j in seq_len(items)) {
            loc <- seq(-1, 1, length.out = items)[j]
            steps <- loc + c(-1.5, -0.5, 0.5, 1.5)
            score <- 1 + rowSums(sapply(steps, function(b) stats::runif(n) < stats::plogis(1.7 * (theta - b))))
            if (j == items)
                score <- 6 - score
            out[[paste0("s", s, "_i", j)]] <- score
        }
    }
    as.data.frame(out)
}

# The `scales` option for edgeQuestionnaire().
# ES: La opción `scales` para edgeQuestionnaire().
edgeScales <- function(data, scales = 3, items = 6) {
    lapply(seq_len(scales), function(s)
        list(label = paste("Dimension", s), min = 1, max = 5,
             vars = names(data)[(s - 1) * items + seq_len(items)]))
}

edgeNegItems <- function(scales = 3, items = 6) paste0("s", seq_len(scales), "_i", items)

# Run an analysis the way jamovi does (init, then run).
# ES: Ejecutar un análisis como lo hace jamovi (init y luego run).
runAnalysis <- function(name, data, ...) {
    cls <- get(paste0(name, "Class"), envir = asNamespace("DataQualityLab"))
    opts <- get(paste0(name, "Options"), envir = asNamespace("DataQualityLab"))
    analysis <- cls$new(options = opts$new(...), data = data)
    analysis$init()
    analysis$run()
    analysis
}

# The text of an Html result (empty when unfilled).
# ES: El texto de un resultado Html (vacío si no se llenó).
htmlText <- function(item) {
    content <- item$content
    if (is.null(content)) "" else paste(content, collapse = " ")
}
