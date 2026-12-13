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
# Text repository.
# ES: Repositorio de textos.
#
# Every user-facing report string that is assembled at runtime lives here,
# keyed by (section, key), written in English inside jamovi's `.()` so the
# jamovi compiler extracts it into the same catalog as the interface text
# (jamovi/i18n/es.po; `jmvtools::i18nUpdate("es")` adds new strings). Report
# text follows jamovi's own language, like every other analysis (jamovi
# audit, 2026-11-05). Adding a language needs only one more .po file.
#
# .dq_text_table() takes the translator of the current run (`.`, see
# .dq_lang() in shared-helpers.R) and returns the translated table; it is
# built once per run and kept in `lang`.
#
# ES: Todo texto del informe que se arma en tiempo de ejecución vive aquí,
# indexado por (sección, clave), escrito en inglés dentro de `.()` de jamovi
# para que el compilador de jamovi lo extraiga al mismo catálogo que el
# texto de la interfaz (jamovi/i18n/es.po; `jmvtools::i18nUpdate("es")`
# agrega los textos nuevos). El texto del informe sigue el idioma de jamovi,
# como en cualquier otro análisis (auditoría de jamovi, 2026-11-05). Agregar
# un idioma solo requiere otro archivo .po.
#
# .dq_text_table() recibe el traductor de la ejecución actual (`.`, ver
# .dq_lang() en shared-helpers.R) y devuelve la tabla traducida; se arma una
# vez por ejecución y se guarda en `lang`.
#
# Writing rule: every interpretation answers four questions (what happened,
# why, what it means, what the researcher should do now). Never write a
# bracketed reference number; append "see references" after an author-year
# mention (CODE_STYLE.md §21).
#
# ES: Regla de redacción: cada interpretación responde cuatro preguntas (qué
# ocurrió, por qué, qué significa, qué debe hacer ahora el investigador).
# Nunca escribir un número de referencia entre corchetes; agregar "see
# references" después de una mención autor-año (CODE_STYLE.md §21).
# -----------------------------------------------------------------------------


.dq_text_table <- function(.) list(

    common = list(
        no_data = .("No data are available."),
        not_computable = .("Not computable"),
        repeated_items = .("The following items are declared in more than one dimension: %s. Every index is computed within one construct, so each item must belong to exactly one dimension. Remove the repeated items from all but one dimension."),
        neg_outside = .("The following negatively worded items do not belong to any declared dimension: %s. Reversal only makes sense within a dimension. Add them to their dimension, or remove them from Negatively worded items."),
        bad_range = .("The lowest valid score (%s) must be below the highest valid score (%s). Correct the score range in Data."),
        bad_codes = .("The codes for missing values could not be read: %s. Write numbers separated by commas, for example -99, -9, 99."),
        bad_attention = .("The correct answer of the attention check %s could not be read: '%s'. Write one or more numbers separated by commas, for example 5 or 4, 5."),
        interp_title = .("Applied interpretation"),
        warnings_title = .("Methodological warnings"),
        none = .("none")
    ),

    key = list(
        title = .("Key findings"),
        intro = .("A one-line summary of the results below, each line naming the section it comes from. Read the sections for the details and the reasons."),
        h_findings = .("Findings"),
        h_uncertain = .("Points of uncertainty"),
        h_warnings = .("Warnings"),
        none_findings = .("No findings to report."),
        none_uncertain = .("No points of uncertainty were detected."),
        none_warnings = .("No warnings.")
    ),

    # Explanation of every decision currently selected. Headings are whole
    # sentences with the value as a placeholder, so a translation can adapt
    # the colon and the full stop (jamovi audit, 2026-11-13).
    # ES: Explicación de cada decisión seleccionada. Los encabezados son
    # frases completas con el valor como marcador, para que una traducción
    # pueda adaptar los dos puntos y el punto final.
    choices = list(
        title = .("About your choices"),
        intro = .("Each decision below is explained for the option currently selected, with guidance on when an alternative would fit your data better."),
        h_range = .("Valid score range: %s to %s."),
        range_body = .("Every item is checked against this range: a score outside it is counted as out of range, and the reversal of negatively worded items uses it (lowest + highest - score). In version 1 every item shares one range; if your dimensions use different response formats, screen them in separate runs."),
        h_neg = .("Negatively worded items: %s."),
        neg_raw = .("These items are reversed before computing consistency and person-fit indices, so that a high score means the same thing on every item of the dimension. Longstring uses the raw responses, as the respondent saw them, because a run of identical answers is a property of the answer sheet, not of the construct."),
        neg_none = .("No item is declared as negatively worded, so every item is treated as positively worded (a higher score means more of the construct). If any dimension has negatively worded items, list them: otherwise consistency, synonym, antonym and person-fit indices treat attentive respondents as inconsistent."),
        h_codes = .("Codes for missing values: %s."),
        codes_body = .("These codes are counted as suspicious and treated as missing in every index. They are never changed in your data. Leave the field empty if your data use only empty cells for missing values.")
    ),

    # Methodological warnings shown above every result. The central one is
    # always shown once scales are declared.
    # ES: Avisos metodológicos mostrados sobre todos los resultados. El
    # central se muestra siempre que haya escalas declaradas.
    warnings = list(
        central = .("Atypical does not mean invalid. DataQualityLab flags respondents for review; no single rule justifies excluding a case, and no case is ever deleted, imputed or recoded in your data."),
        eo_short = .("Dimensions with fewer than 4 items are left out of even-odd consistency: %s."),
        eo_few_scales = .("Fewer than 3 dimensions are declared, so even-odd consistency is not computed: the correlation between the even and odd halves needs at least 3 pairs of dimension scores per person."),
        pf_short = .("Dimensions with fewer than 6 items are left out of person fit, because its statistics are unstable with so few items: %s."),
        empty_scales = .("These dimensions have no items and are ignored: %s."),
        in_development = .("This is a development version of DataQualityLab: the integrity, response-quality, person-fit and convergence blocks are added one at a time, so only the declaration of dimensions is checked for now.")
    ),

    dqscreen = list(
        intro_title = .("What DataQualityLab does"),
        intro = c(
            .("Data Quality Screening checks questionnaire data before you analyze them. Within each declared dimension it reviews four blocks: the integrity of the data file (missing values, out-of-range scores, suspicious codes, duplicates, items without variance), careless responding (longstring, response variability, even-odd consistency, psychometric synonyms and antonyms, Mahalanobis distance, attention checks), person fit (response patterns that do not fit how the rest of the sample answered) and the convergence of these signals."),
            .("No single index proves that a respondent answered carelessly. The analysis counts how many families of signals agree for each respondent and proposes a review priority: none, low, medium or high. Nothing is ever deleted from your data: the analysis flags, explains and, if you ask for it, saves columns you can use as a filter."),
            .("To begin, declare at least one dimension with its items, in questionnaire order; if the instrument measures a single dimension, declare only that one. Then list the negatively worded items, if any, and check the valid score range in Data.")
        ),
        sum_cases = .("Respondents (rows)"),
        sum_scales = .("Dimensions"),
        sum_items = .("Items"),
        sum_scale_items = .("Items in %s"),
        sum_range = .("Valid score range"),
        sum_neg = .("Negatively worded items (reversed)"),
        sum_codes = .("Codes for missing values"),
        sum_id = .("Respondent ID"),
        sum_attention = .("Attention checks"),
        sum_time = .("Completion time"),
        key_declared = .("Analysis summary: %d respondent(s), %d dimension(s) and %d item(s) declared."),
        interp_declared = .("The dimensions were declared correctly: every item belongs to exactly one dimension, and every negatively worded item belongs to a dimension. The screening blocks will be computed within each of these dimensions.")
    )
)

# -----------------------------------------------------------------------------
# Lookup helpers.
# ES: Funciones de búsqueda.
#
# .dq_text() resolves (section, key) in the table of the current run, built
# on first use, and shows a visible "[missing text: ...]" marker for an
# unknown key, so a missing string is caught in review instead of rendering
# as an empty paragraph.
#
# ES: .dq_text() resuelve (sección, clave) en la tabla de la ejecución
# actual, armada en el primer uso, y muestra una marca visible
# "[missing text: ...]" para una clave desconocida, para que un texto
# faltante se detecte en revisión en lugar de mostrarse vacío.
# -----------------------------------------------------------------------------
.dq_text <- function(lang, section, key) {
    if (is.null(lang$texts))
        lang$texts <- .dq_text_table(lang$tr)
    value <- lang$texts[[section]][[key]]
    if (is.null(value))
        value <- paste0("[missing text: ", section, ".", key, "]")
    value
}

.dq_clean_text <- function(x) {
    x <- unlist(x, recursive = TRUE, use.names = FALSE)
    x <- as.character(x)
    x <- gsub("[\t\r\n]+", " ", x)
    x <- gsub(" +", " ", x)
    x <- trimws(x)
    x[nzchar(x)]
}
