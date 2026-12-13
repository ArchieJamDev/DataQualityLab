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
# Shared, purely structural helpers used across the module.
# ES: Helpers compartidos y puramente estructurales, usados en todo el módulo.
#
# Same contract as the shared-helpers.R of DataQualityLab, EGAnetLab and
# AssumptionsLab: this file holds only plumbing (translation, HTML assembly,
# row adding, number cleaning, palette lookup, error capture, caching and the
# reproducibility record). Narrative and interpretation text lives in
# texts.R; statistical computations live in the *-helpers.R file of each
# block, without jmvcore, so they can be tested with testthat and reused in
# the emitted R code. Every helper uses the `.dq_` prefix (DataQualityLab)
# so that this module can be loaded next to DataQualityLab (`.dq_`), EGAnetLab
# (`.el_`) and AssumptionsLab (`.al_`) in the same R session without name
# clashes. Most helpers are ported unchanged from DataQualityLab 1.0.5.
#
# ES: Mismo contrato que el shared-helpers.R de DataQualityLab, EGAnetLab y
# AssumptionsLab: este archivo contiene solo plomería (traducción, ensamblado
# HTML, filas, limpieza de números, paletas, captura de errores, caché y
# registro de reproducibilidad). El texto narrativo e interpretativo vive en
# texts.R; los cálculos estadísticos viven en el archivo *-helpers.R de cada
# bloque, sin jmvcore, para probarlos con testthat y reutilizarlos en el
# código R emitido. Cada helper usa el prefijo `.dq_` (DataQualityLab) para
# que este módulo pueda cargarse junto a DataQualityLab (`.dq_`), EGAnetLab
# (`.el_`) y AssumptionsLab (`.al_`) en la misma sesión de R sin choques de
# nombres. La mayoría de los helpers se toman sin cambios de DataQualityLab 1.0.5.
# -----------------------------------------------------------------------------

# -----------------------------------------------------------------------------
# .dq_lang()
#
# Input: options - self$options of the running analysis.
# Output: an environment with `tr`, the translator of this run (jamovi's
#   Options$translate(), which uses the language jamovi sends with every
#   run), and `texts`, the translated text table (texts.R), built on first
#   use.
#
# Report strings are English text inside jamovi's `.()` so the jamovi compiler
# extracts them into jamovi/i18n/es.po. Inside analysis methods and helpers
# `.` is bound to `lang$tr` (`. <- lang$tr`), because a helper has no `self`
# for jmvcore's own `.()` to find. A new `lang` is made at every run, so
# nothing is cached across runs: jmvcore itself creates a fresh translator
# for each analysis instance, so a language change in jamovi reaches the
# next run (jmvcore 2.7.38, Options$translate()).
#
# ES: Los textos del informe son texto en inglés dentro de `.()` para que
# el compilador de jamovi los extraiga a jamovi/i18n/es.po. En los métodos y
# helpers `.` se enlaza a `lang$tr`, porque un helper no tiene `self` para
# que lo encuentre el `.()` de jmvcore. Se crea un `lang` nuevo en cada
# ejecución, así que nada queda guardado entre ejecuciones: jmvcore crea un
# traductor nuevo por cada instancia del análisis, así que un cambio de
# idioma en jamovi llega a la siguiente ejecución.
# -----------------------------------------------------------------------------
.dq_lang <- function(options) {
    lang <- new.env(parent = emptyenv())
    lang$tr <- function(text) {
        if (is.null(text) || length(text) != 1 || is.na(text) || !nzchar(text))
            return(text)
        tryCatch(options$translate(text), error = function(e) text)
    }
    lang$texts <- NULL
    lang
}

# -----------------------------------------------------------------------------
# .dq_html_escape() / .dq_html_block() / .dq_html_list()
#
# HTML assembly for every `Html` result. Identical in behavior to the
# .el_html_* family of EGAnetLab (justified paragraphs, 7.25in maximum width,
# real <ul>/<ol> lists instead of hyphen-prefixed prose). Text that goes into
# a native Table cell is never escaped: Table cells are plain text.
#
# ES: Ensamblado HTML para cada resultado `Html`. Mismo comportamiento que la
# familia .el_html_* de EGAnetLab (párrafos justificados, ancho máximo de
# 7.25in, listas <ul>/<ol> reales). El texto que va a una celda de una Table
# nativa nunca se escapa: las celdas de Table son texto plano.
# -----------------------------------------------------------------------------
.dq_html_escape <- function(x) {
    x <- as.character(x)
    x <- gsub("&", "&amp;", x, fixed = TRUE)
    x <- gsub("<", "&lt;", x, fixed = TRUE)
    x <- gsub(">", "&gt;", x, fixed = TRUE)
    x <- gsub("\"", "&quot;", x, fixed = TRUE)
    x
}

.dq_html_block <- function(title = NULL, text, paragraphs = TRUE, escape = TRUE, raw = FALSE) {

    if (isTRUE(raw)) {
        body <- paste(text, collapse = "\n")
    } else {
        parts <- .dq_clean_text(text)

        if (length(parts) == 0)
            return("")

        p_style <- "margin: 0.15em 0 0.65em 0; line-height: 1.40;"
        maybe_escape <- if (isTRUE(escape)) .dq_html_escape else identity

        if (isTRUE(paragraphs)) {
            body <- paste0("<p style=\"", p_style, "\">", maybe_escape(parts), "</p>", collapse = "\n")
        } else {
            body <- paste0("<p style=\"", p_style, "\">", maybe_escape(paste(parts, collapse = " ")), "</p>")
        }
    }

    if (!nzchar(body))
        return("")

    h_style <- "margin: 0.55em 0 0.50em 0; line-height: 1.25;"
    div_style <- "max-width: 7.25in; width: 100%; box-sizing: border-box; text-align: justify;"

    if (!is.null(title) && nzchar(title))
        body <- paste0("<h3 style=\"", h_style, "\">", .dq_html_escape(title), "</h3>\n", body)

    paste0("<div style=\"", div_style, "\">\n", body, "\n</div>")
}

.dq_html_list <- function(items, ordered = FALSE, escape = TRUE) {
    parts <- .dq_clean_text(items)

    if (length(parts) == 0)
        return("")

    maybe_escape <- if (isTRUE(escape)) .dq_html_escape else identity
    tag <- if (isTRUE(ordered)) "ol" else "ul"
    li_style <- "margin: 0 0 0.30em 0; line-height: 1.40; text-align: justify;"
    list_style <- "margin: 0.15em 0 0.65em 0; padding-left: 1.35em;"

    items_html <- paste0("<li style=\"", li_style, "\">", maybe_escape(parts), "</li>", collapse = "\n")

    paste0("<", tag, " style=\"", list_style, "\">\n", items_html, "\n</", tag, ">")
}

# -----------------------------------------------------------------------------
# .dq_section()
#
# Input: title - section heading; paragraphs - plain text paragraphs;
#   bullets - optional plain text list items appended after the paragraphs.
# Output: one Html block with the heading inside it. jamovi does not print
#   the title of an Html result, so every section heading goes inside the
#   block (the same convention as EGAnetLab's status blocks).
# ES: Salida: un bloque Html con el encabezado dentro. jamovi no muestra el
#   título de un resultado Html, así que cada encabezado de sección va dentro
#   del bloque (la misma convención que los bloques de estado de EGAnetLab).
# -----------------------------------------------------------------------------
.dq_section <- function(title, paragraphs = character(0), bullets = character(0)) {
    p_style <- "margin: 0.15em 0 0.65em 0; line-height: 1.40;"
    parts <- .dq_clean_text(paragraphs)
    html <- if (length(parts) > 0)
        paste0("<p style=\"", p_style, "\">", .dq_html_escape(parts), "</p>", collapse = "\n") else ""
    if (length(.dq_clean_text(bullets)) > 0)
        html <- paste0(html, "\n", .dq_html_list(bullets))
    .dq_html_block(title, html, raw = TRUE)
}

# -----------------------------------------------------------------------------
# .dq_add_row() / .dq_clean_num() / .dq_fmt_num()
#
# Row adding and number cleaning. .dq_clean_num() turns NULL, NA, NaN and Inf
# into NA_real_, so that a Category B failure (a statistic that came back
# non-finite without an error) is never displayed as a real number.
#
# ES: Agregar filas y limpiar números. .dq_clean_num() convierte NULL, NA,
# NaN e Inf en NA_real_, para que un fallo de Categoría B (un estadístico que
# volvió no finito sin lanzar error) nunca se muestre como número real.
# -----------------------------------------------------------------------------
.dq_add_row <- function(table, key, values) {
    # Rows already laid out (by `rows: (vars)` in the .r.yaml or in .init())
    # are filled in place; any other row is added.
    # ES: Las filas ya dispuestas (por `rows: (vars)` en el .r.yaml o en
    # .init()) se llenan en su lugar; cualquier otra fila se agrega.
    if (any(vapply(table$rowKeys, identical, logical(1), key)))
        table$setRow(rowKey = key, values = values)
    else
        table$addRow(rowKey = key, values = values)
}

.dq_has_column <- function(table, name) {
    name %in% vapply(table$columns, function(column) column$name, character(1))
}

.dq_clean_num <- function(x) {
    if (length(x) == 0)
        return(NA_real_)

    x <- suppressWarnings(as.numeric(x[1]))

    if (is.na(x) || is.nan(x) || is.infinite(x))
        return(NA_real_)

    x
}

.dq_fmt_num <- function(x, digits = 3, missing = "") {
    x <- .dq_clean_num(x)
    if (is.na(x))
        return(missing)
    formatC(x, format = "f", digits = digits)
}

# -----------------------------------------------------------------------------
# .dq_global_palette()
#
# Input: options - self$options; n - number of colors.
# Output: n fill colors from the palette the user chose in jamovi's settings
#   (jamovi audit, 2026-11-05: the module no longer has a palette of its own,
#   so its plots never disagree with the rest of the document).
# ES: Salida: n colores de relleno de la paleta que el usuario eligió en los
#   ajustes de jamovi (auditoría de jamovi, 2026-11-05: el módulo ya no tiene
#   paleta propia, así que sus gráficos nunca discrepan del resto del
#   documento).
# -----------------------------------------------------------------------------
.dq_global_palette <- function(options, n) {
    pal <- tryCatch(options$palette, error = function(e) NULL)
    if (is.null(pal) || !nzchar(pal))
        pal <- "jmv"
    tryCatch(jmvcore::colorPalette(n, pal, "fill"), error = function(e) grDevices::hcl.colors(n))
}

# -----------------------------------------------------------------------------
# .dq_plot_colors()
#
# Input: theme - the theme list jamovi passes to every render function.
# Output: list(line =, fill =, alert =) for single-series plots, derived from
#   jamovi's own theme (theme$color / theme$fill).
# ES: Salida: list(line =, fill =, alert =) para gráficos de una sola serie,
#   derivada del propio tema de jamovi.
# -----------------------------------------------------------------------------
.dq_plot_colors <- function(theme) {
    base <- if (!is.null(theme$color) && length(theme$color) >= 1) theme$color[1] else "#333333"
    accent <- if (!is.null(theme$fill) && length(theme$fill) >= 2) theme$fill[2] else "#6B9DE8"
    list(line = base, fill = accent, alert = "#C0392B")
}

# -----------------------------------------------------------------------------
# .dq_is_restart()
#
# Input: e - a condition. Output: TRUE for the error private$.checkpoint()
#   raises when jamovi restarts the analysis (its $code is "restart"). Every
#   error handler on the path to .run() re-throws it.
# ES: Salida: TRUE para el error que lanza private$.checkpoint() cuando
#   jamovi reinicia el análisis. Todo manejador de errores en el camino a
#   .run() lo vuelve a lanzar.
# -----------------------------------------------------------------------------
.dq_is_restart <- function(e) identical(e$code, "restart")

# -----------------------------------------------------------------------------
# .dq_capture()
#
# Input: expr - an expression (usually a careless or mirt call).
# Output: list(value =, error =, warnings =). `value` is NULL on error;
#   `warnings` keeps every warning message so the report can surface it
#   instead of suppressing it (CODE_STYLE §21). Console output is captured
#   and discarded: several careless and mirt functions print progress or results as a side
#   effect, which would otherwise end up in jamovi's log.
# ES: Salida: list(value =, error =, warnings =). `value` es NULL si hubo
#   error; `warnings` conserva cada advertencia para que el informe la
#   muestre (CODE_STYLE §21). La salida de consola se captura y se descarta:
#   varias funciones de careless y mirt imprimen progreso o resultados como efecto
#   secundario, que de otro modo terminaría en el registro de jamovi.
# -----------------------------------------------------------------------------
.dq_capture <- function(expr) {
    warnings <- character(0)
    value <- NULL
    utils::capture.output(
        value <- withCallingHandlers(
            tryCatch(expr, error = function(e) {
                # jamovi's restart signal must reach .run(), never be cached.
                # ES: la señal de reinicio de jamovi debe llegar a .run(), nunca
                # guardarse en la caché.
                if (.dq_is_restart(e))
                    stop(e)
                structure(list(message = conditionMessage(e)), class = "dq_error")
            }),
            warning = function(w) {
                warnings <<- c(warnings, trimws(gsub("[[:space:]]+", " ", conditionMessage(w))))
                invokeRestart("muffleWarning")
            }
        )
    )

    if (inherits(value, "dq_error"))
        return(list(value = NULL, error = trimws(gsub("[[:space:]]+", " ", value$message)),
                    warnings = unique(warnings)))

    list(value = value, error = NULL, warnings = unique(warnings))
}

# -----------------------------------------------------------------------------
# .dq_key_summary()
#
# Input: lang; key - list with character vectors findings, uncertain and
#   warnings, each a one-sentence line that names its section.
# Output: the HTML of the key findings summary shown at the top of the
#   report. Empty lists say so, so the reader knows they were checked.
# ES: Salida: el HTML del resumen de hallazgos que se muestra al inicio del
#   informe. Las listas vacías lo dicen, para que el lector sepa que se
#   revisaron.
# -----------------------------------------------------------------------------
.dq_key_summary <- function(lang, key) {
    txt <- function(k) .dq_text(lang, "key", k)
    p_style <- "margin: 0.15em 0 0.65em 0; line-height: 1.40;"
    h_style <- "margin: 0.65em 0 0.20em 0; font-weight: bold;"
    section <- function(heading, lines, empty) {
        lines <- unique(lines)
        body <- if (length(lines) > 0) .dq_html_list(lines)
                else paste0("<p style=\"", p_style, "\">", .dq_html_escape(empty), "</p>")
        paste0("<p style=\"", h_style, "\">", .dq_html_escape(heading), "</p>\n", body)
    }
    parts <- c(
        paste0("<p style=\"", p_style, "\">", .dq_html_escape(txt("intro")), "</p>"),
        section(txt("h_findings"), key$findings, txt("none_findings")),
        section(txt("h_uncertain"), key$uncertain, txt("none_uncertain")),
        section(txt("h_warnings"), key$warnings, txt("none_warnings")))
    .dq_html_block(txt("title"), parts, raw = TRUE)
}

# -----------------------------------------------------------------------------
# .dq_choices_guide()
#
# Input: lang; paragraphs - list of c(heading, body) pairs, one per decision
#   currently selected.
# Output: the HTML of the "About your choices" block: an introduction, then
#   one paragraph per decision headed "Decision: selected value."
# ES: Salida: el HTML del bloque "Acerca de sus elecciones": una
#   introducción y un párrafo por decisión, con el encabezado "Decisión:
#   valor seleccionado."
# -----------------------------------------------------------------------------
.dq_choices_guide <- function(lang, paragraphs) {
    p_style <- "margin: 0.15em 0 0.65em 0; line-height: 1.40;"
    parts <- paste0("<p style=\"", p_style, "\">",
                    .dq_html_escape(.dq_text(lang, "choices", "intro")), "</p>")
    for (p in paragraphs)
        parts <- c(parts, paste0(
            "<p style=\"", p_style, "\"><strong>", .dq_html_escape(p[1]), "</strong> ",
            .dq_html_escape(p[2]), "</p>"))
    .dq_html_block(.dq_text(lang, "choices", "title"), parts, raw = TRUE)
}

# -----------------------------------------------------------------------------
# .dq_guide_block() / .dq_interpretation()
#
# Input: lang; key - a section of texts.R "guide" (and "guide_titles");
#   parts - interpretation paragraphs.
# Output: the HTML of a teaching block or of the applied interpretation, with
#   its heading inside the block: jamovi does not print the title of an Html
#   result, and without a heading the reader cannot tell a guide from a
#   result (seen in the first exported report, 2026-11-04).
# ES: Salida: el HTML de un bloque didáctico o de la interpretación
#   aplicada, con su encabezado dentro del bloque: jamovi no muestra el
#   título de un resultado Html, y sin encabezado el lector no distingue una
#   guía de un resultado (visto en el primer informe exportado, 2026-11-04).
# -----------------------------------------------------------------------------
.dq_guide_block <- function(lang, key) {
    .dq_html_block(.dq_text(lang, "guide_titles", key), .dq_html_list(.dq_text(lang, "guide", key)), raw = TRUE)
}

.dq_interpretation <- function(lang, parts) {
    .dq_html_block(.dq_text(lang, "common", "interp_title"), parts)
}

# -----------------------------------------------------------------------------
# .dq_plot_style() / .dq_plot_theme() / .dq_set_size()
#
# The shared plot settings of DataQualityLab (Plot settings box): point
# size, line width, panels per row, legend position, x-axis label angle,
# value labels and image size. Every render function reads them through these helpers so all plots respond to the same controls
# in the same way. .dq_plot_theme() is added after jamovi's ggtheme: it only
# adjusts the legend and the x-axis labels, never replaces the theme.
#
# ES: Los ajustes de gráficos comunes de DataQualityLab (caja Ajustes de
# gráficos): tamaño de punto, grosor de línea, paneles por fila, posición de
# la leyenda, ángulo de las etiquetas del eje X, etiquetas de valor y tamaño
# de la imagen. Cada función de render los
# lee con estos helpers para que todos los gráficos respondan igual a los
# mismos controles. .dq_plot_theme() se agrega después del ggtheme de jamovi:
# solo ajusta la leyenda y las etiquetas del eje X, nunca reemplaza el tema.
# -----------------------------------------------------------------------------
.dq_plot_style <- function(options, n_panels = 1) {
    ncol <- as.integer(options$plotNcol)
    if (is.null(options$plotNcol) || is.na(ncol) || ncol <= 0)
        ncol <- min(3L, max(1L, as.integer(n_panels)))
    list(point = if (is.null(options$plotPointSize)) 2 else as.numeric(options$plotPointSize),
         line = if (is.null(options$plotLineWidth)) 0.8 else as.numeric(options$plotLineWidth),
         ncol = ncol,
         labels = isTRUE(options$plotValueLabels))
}

.dq_plot_theme <- function(options) {
    angle <- switch(if (is.null(options$plotAxisAngle)) "a45" else options$plotAxisAngle,
                    a0 = 0, a45 = 45, a90 = 90, 45)
    legend <- if (is.null(options$plotLegend)) "bottom" else options$plotLegend
    ggplot2::theme(
        legend.position = legend,
        axis.text.x = ggplot2::element_text(angle = angle, hjust = if (angle == 0) 0.5 else 1,
                                            vjust = if (angle == 90) 0.5 else 1))
}

# -----------------------------------------------------------------------------
# .dq_failed_sections()
#
# Input: results - the analysis' results group; lang.
# Output: the titles of the visible tables that contain a "Not computable"
#   cell. Every analysis adds them to the key findings, so a section that
#   could not be computed is never hidden behind a reassuring "No warnings"
#   (independent audit, 2026-11-04). Scanning the finished tables catches
#   every Category B failure, including ones added in the future.
# ES: Salida: los títulos de las tablas visibles que contienen una celda "No
#   computable". Cada análisis los agrega a los hallazgos clave, para que una
#   sección que no pudo calcularse nunca quede oculta tras un "No hay
#   advertencias" tranquilizador (auditoría independiente, 2026-11-04).
# -----------------------------------------------------------------------------
.dq_failed_sections <- function(results, lang) {
    marker <- .dq_text(lang, "common", "not_computable")
    out <- character(0)
    for (name in results$itemNames) {
        item <- tryCatch(results$get(name), error = function(e) NULL)
        if (is.null(item) || !inherits(item, "Table"))
            next
        visible <- tryCatch(isTRUE(item$visible), error = function(e) FALSE)
        if (!visible)
            next
        df <- tryCatch(item$asDF, error = function(e) NULL)
        if (is.null(df) || nrow(df) == 0)
            next
        if (any(vapply(df, function(col) any(as.character(col) %in% marker), logical(1))))
            out <- c(out, item$title)
    }
    unique(out)
}

# -----------------------------------------------------------------------------
# .dq_cached_capture()
#
# Input: store - the analysis' hidden cacheStore result; label - the
#   computation's function name; args - its arguments as a list; fun - the function;
#   key_extra - anything else the result depends on (a seed set outside);
#   extract - function(value) returning only the pieces the tables and plots
#   read (numbers, small matrices, a summary), never the raw fitted object.
# Output: the .dq_capture() result of fun(args), with `value` replaced by
#   extract(value), computed once per distinct (label, args, key_extra) and
#   reused afterwards.
#
# jamovi re-runs .run() on every option change, including cosmetic ones (plot
# size, guides). Without a cache every computation was repeated then
# (independent audit, 2026-11-04). The key hashes the data and every
# argument, so a cached result is never reused for other data or other
# statistical options. The store is a results element's state, so it is
# saved in the .omv file: only the extracted pieces go into it, as the jamovi
# tutorial on state recommends (jamovi audit, 2026-11-05), entries are sized
# with serialize(), not object.size(), and the store is capped at a few
# entries and 2 MB.
#
# ES: jamovi vuelve a ejecutar .run() con cada cambio de opción, también los
# cosméticos. Sin caché, cada cálculo se repetía (auditoría
# independiente, 2026-11-04). La clave resume los datos y cada argumento, así
# que un resultado guardado nunca se reutiliza para otros datos u otras
# opciones estadísticas. El almacén es el estado de un elemento de
# resultados y se guarda en el archivo .omv: solo entran las piezas
# extraídas, como recomienda el tutorial de jamovi sobre el estado
# (auditoría de jamovi, 2026-11-05), las entradas se miden con serialize(),
# no con object.size(), y el almacén tiene un tope de pocas entradas y 2 MB.
# -----------------------------------------------------------------------------
.dq_cached_capture <- function(store, label, args, fun, key_extra = NULL, extract = NULL,
                               max_entries = 8, max_bytes = 2 * 1024^2) {
    key <- tryCatch(rlang::hash(.dq_hashable(list(label, args, key_extra))), error = function(e) NULL)
    state <- tryCatch(store$state, error = function(e) NULL)
    if (!is.null(key) && is.list(state) && !is.null(state[[key]]))
        return(state[[key]])
    result <- .dq_capture(do.call(fun, args))
    if (!is.null(extract) && !is.null(result$value)) {
        piece <- .dq_capture(extract(result$value))
        result$value <- piece$value
        if (is.null(piece$value))
            result$error <- piece$error
    }
    if (!is.null(key)) {
        if (!is.list(state))
            state <- list()
        state[[key]] <- result
        if (length(state) > max_entries)
            state <- state[seq.int(length(state) - max_entries + 1, length(state))]
        # The oldest entries go first; the newest is kept only if it fits.
        # ES: Se descartan primero las entradas más antiguas; la más reciente
        # se conserva solo si cabe.
        bytes <- function(x) length(serialize(x, NULL))
        while (length(state) > 0 && bytes(state) > max_bytes)
            state <- state[-1]
        tryCatch(store$setState(state), error = function(e) NULL)
    }
    result
}

# -----------------------------------------------------------------------------
# .dq_insert_notices()
#
# Input: results - the analysis' results group; options - self$options;
#   messages - the (already translated) package warnings of this run.
# Output: one jmvcore Notice of type WARNING per message, at the top of the
#   results, where jamovi shows warnings in every analysis (jamovi audit,
#   2026-11-05: Notices follow the results theme and carry a severity).
# ES: Salida: un Notice de jmvcore de tipo WARNING por mensaje, arriba de
#   los resultados, donde jamovi muestra las advertencias en todos los
#   análisis (auditoría de jamovi, 2026-11-05).
# -----------------------------------------------------------------------------
.dq_insert_notices <- function(results, options, messages) {
    messages <- .dq_clean_text(messages)
    for (k in rev(seq_along(messages)))
        results$insert(1, jmvcore::Notice$new(options, name = paste0(".dqNote", k),
                                              type = jmvcore::NoticeType$WARNING, content = messages[k]))
    invisible(NULL)
}

# -----------------------------------------------------------------------------
# .dq_hashable()
#
# Input: x - any R value (the arguments of a package call).
# Output: the same content with every string turned into raw bytes, ready for
#   rlang::hash().
#
# serialize(), and so rlang::hash(), writes the attributes of each string's
# shared internal cell (CHARSXP). In MokkenLab, the first call to mokken's
# compiled code leaves an attribute on the shared cells of the item names, so the same X
# hashed to another key after any mokken call, and coefZ() was recomputed
# after a cosmetic change. Raw bytes carry only the characters.
#
# ES: serialize(), y por tanto rlang::hash(), escribe los atributos de la
# celda interna compartida de cada cadena (CHARSXP). La primera llamada al
# código compilado de mokken (en MokkenLab) deja un atributo en las celdas
# compartidas de
# los nombres de los ítems, así que la misma X daba otra clave tras
# cualquier llamada a mokken, y coefZ() se recalculaba tras un cambio
# cosmético. Los bytes crudos solo llevan los caracteres.
# -----------------------------------------------------------------------------
.dq_hashable <- function(x) {
    text <- function(v) list(charToRaw(enc2utf8(paste(ifelse(is.na(v), "\002NA", v), collapse = "\001"))), length(v))
    if (is.null(x) || is.function(x) || is.environment(x))
        return(NULL)
    attrs <- attributes(x)
    core <- if (is.character(x)) text(as.vector(x))
            else if (is.list(x)) lapply(unname(as.list(x)), .dq_hashable)
            else { attributes(x) <- NULL; x }
    if (!is.null(attrs))
        attrs <- list(text(names(attrs)), lapply(unname(attrs), .dq_hashable))
    list(typeof(x), core, attrs)
}

# -----------------------------------------------------------------------------
# .dq_keep()
#
# Input: x - a package result (a list); fields - the names to keep.
# Output: a plain list with only those fields (absent ones are left out), the
#   usual `extract` for .dq_cached_capture().
# ES: Salida: una lista simple con solo esos campos, el `extract` habitual de
#   .dq_cached_capture().
# -----------------------------------------------------------------------------
.dq_keep <- function(fields) {
    function(x) {
        out <- lapply(fields, function(f) x[[f]])
        names(out) <- fields
        out[!vapply(out, is.null, logical(1))]
    }
}

# -----------------------------------------------------------------------------
# .dq_r_call()
#
# Input: fun - function name; args - named list of argument values (NULL
#   values are dropped); first - code of the first, unnamed argument.
# Output: one line of R code, "fun(first, name = value, ...)", with every
#   value written by deparse() exactly as the analysis passed it to the package.
# ES: Salida: una línea de código R con cada valor escrito por deparse()
#   exactamente como el análisis se lo pasó al paquete.
# -----------------------------------------------------------------------------
.dq_r_call <- function(fun, first, args = list()) {
    args <- args[!vapply(args, is.null, logical(1))]
    parts <- vapply(names(args), function(n) {
        v <- args[[n]]
        code <- if (is.character(v) && length(v) == 1 && startsWith(v, "@")) substring(v, 2)
                else paste(deparse(v, width.cutoff = 500L), collapse = "")
        paste0(n, " = ", code)
    }, character(1))
    paste0(fun, "(", paste(c(first, parts), collapse = ", "), ")")
}

.dq_set_size <- function(image, options, auto_width, auto_height) {
    width <- as.integer(options$plotWidth)
    height <- as.integer(options$plotHeight)
    if (is.null(options$plotWidth) || is.na(width) || width <= 0) width <- auto_width
    if (is.null(options$plotHeight) || is.na(height) || height <= 0) height <- auto_height
    image$setSize(width, height)
}

# -----------------------------------------------------------------------------
# .dq_r_vector() / .dq_repro_block()
#
# The reproducibility record shown at the end of the analysis: software
# versions, date, seeds, and the equivalent R code with the exact calls, so a
# result can be reproduced outside jamovi and a student can see what the
# menu does (ARCHITECTURE.md §16).
#
# ES: El registro de reproducibilidad al final del análisis: versiones,
# fecha, semillas y el código R equivalente con las llamadas exactas, para
# reproducir un resultado fuera de jamovi y para que un estudiante vea qué
# hace el menú.
# -----------------------------------------------------------------------------
.dq_r_vector <- function(x) {
    paste0("c(", paste(encodeString(as.character(x), quote = "\""), collapse = ", "), ")")
}

.dq_repro_block <- function(lang, code, seeds = character(0)) {
    . <- tr <- lang$tr
    version <- function(pkg) tryCatch(as.character(utils::packageVersion(pkg)), error = function(e) "?")
    p_style <- "margin: 0.15em 0 0.65em 0; line-height: 1.40;"
    info <- c(sprintf(.("DataQualityLab %s, careless %s, mirt %s, %s; run on %s."),
                      version("DataQualityLab"), version("careless"), version("mirt"),
                      R.version.string, format(Sys.Date())),
              seeds,
              .("Equivalent R code (the same calls this analysis made, with its current options):"))
    # The code goes to a native Preformatted element, which follows the
    # results theme and copies as plain text (jamovi audit, 2026-11-05).
    # ES: El código va a un elemento Preformatted nativo, que sigue el tema
    # de los resultados y se copia como texto plano.
    list(html = .dq_html_block(.("Reproducibility"),
                               paste0("<p style=\"", p_style, "\">", .dq_html_escape(info), "</p>"), raw = TRUE),
         code = paste(code, collapse = "\n"))
}
