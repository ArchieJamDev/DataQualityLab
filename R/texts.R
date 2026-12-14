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
        bad_range = .("In these dimensions the lowest valid score is not below the highest: %s. Correct the general range in Data, or the own range written under the name of the dimension."),
        bad_range_text = .("The own valid range of these dimensions could not be read: %s. Write two whole numbers, such as 1-8 or 0 to 10, or leave the box empty to use the general range of Data."),
        bad_codes = .("The codes for missing values could not be read: %s. Write numbers separated by commas, for example -99, -9, 99."),
        bad_attention = .("The correct answer of the attention check %s could not be read: '%s'. Write one or more numbers separated by commas, for example 5 or 4, 5."),
        text_items = .("These items hold text instead of numbers, so they cannot be scored: %s. Set them as numeric variables in jamovi's data view, or recode the labels into numbers."),
        none = .("none")
    ),

    key = list(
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
        h_range = .("Valid score range: %s to %s, in every dimension."),
        h_range_own = .("Valid score range: %s to %s, except in the dimensions with their own range (%s)."),
        range_body = .("Every item is checked against the range of its dimension: a score outside it is counted as out of range and treated as missing, and the reversal of negatively worded items uses it (lowest + highest - score). Set in Data the range of the response format the respondents saw; when a dimension uses another format, for example 1 to 8, write it under the name of that dimension, so that no valid answer is counted as out of range."),
        h_neg = .("Negatively worded items: %s."),
        neg_raw = .("These items are reversed before computing consistency and person-fit indices, so that a high score means the same thing on every item of the dimension. Longstring uses the raw responses, as the respondent saw them, because a run of identical answers is a property of the answer sheet, not of the construct."),
        neg_none = .("No item is declared as negatively worded, so every item is treated as positively worded (a higher score means more of the construct). If any dimension has negatively worded items, list them: otherwise consistency, synonym, antonym and person-fit indices treat attentive respondents as inconsistent."),
        h_codes = .("Codes for missing values: %s."),
        codes_body = .("These codes are counted as suspicious and treated as missing in every index. They are never changed in your data. Leave the field empty if your data use only empty cells for missing values."),
        h_person_miss = .("Respondents are flagged above %s%% of missing items."),
        person_miss_body = .("A missing item is any answer that cannot be used: an empty cell, a missing-value code, an out-of-range score or text. Above this share, the indices of a respondent rest on too few answers. This is an operational criterion of the suite, not a published cut-off: lower it for short instruments, raise it when skipping items was allowed."),
        h_floor_ceiling = .("Floor and ceiling effects are flagged above %s%% of usable answers."),
        floor_ceiling_body = .("The criterion of Terwee et al. (2007). An item with many answers at the lowest or highest score separates respondents poorly at that end; it is a property of the item, not of the respondents, and it does not count as a signal against anyone."),
        h_rare = .("A category is rare below %s%% of usable answers."),
        rare_body = .("Unused categories count as rare. Rare categories make polytomous person-fit models and category-based indices unstable; consider whether adjacent categories should be merged in later analyses. This is an operational criterion.")
    ),

    # Methodological warnings shown above every result, only when they apply
    # to these data and options. General caveats are in the help panel.
    # ES: Avisos metodológicos mostrados sobre todos los resultados, solo
    # cuando aplican a estos datos y opciones. Las advertencias generales
    # están en el panel de ayuda.
    warnings = list(
        eo_short = .("Dimensions with fewer than 4 items are left out of even-odd consistency: %s."),
        eo_few_scales = .("Fewer than 3 dimensions are declared, so even-odd consistency is not computed: the correlation between the even and odd halves needs at least 3 pairs of dimension scores per person."),
        pf_short = .("Dimensions with fewer than 6 items are left out of person fit, because its statistics are unstable with so few items: %s."),
        out_of_range = .("%s: %d score(s) outside the valid range %s (values found: %s); the scores observed go from %s to %s. If that is the response format, change the general range in Data or write it as the own range of the dimension; otherwise check the data entry."),
        no_usable = .("These items have no usable answer, so every index leaves them out: %s."),
        text_cells = .("%d cell(s) hold text that is not a number and are treated as missing, in: %s.")
    ),

    integrity = list(
        flag_no_usable = .("empty"),
        flag_zero_var = .("constant"),
        flag_out_range = .("range"),
        flag_non_int = .("non-integer"),
        flag_text = .("text"),
        flag_floor = .("floor"),
        flag_ceiling = .("ceiling"),
        flag_rare = .("rare"),
        note_items = .("Missing: answers that cannot be used (empty cells, missing-value codes, out-of-range scores and text). Percentages of SD, modal category, floor and ceiling are over usable answers. Floor or ceiling flagged above %s%%; rare categories below %s%%, unused ones included. Flag: range = out-of-range scores; rare = rare categories; constant = no variability; empty = no usable answer."),
        band_none = .("None"),
        band_low = .("Up to %s%%"),
        band_mid = .("More than %s%%, up to %s%%"),
        band_high = .("More than %s%% (flagged)"),
        note_persons = .("Rows above %s%% of missing items: %s."),
        note_persons_none = .("No respondent is above %s%% of missing items."),
        dup_id = .("Repeated ID"),
        dup_rows = .("Identical answers"),
        dup_group = .("Group %d"),
        dup_none = .("None found"),
        note_dup = .("Repeated ID: rows that share a respondent ID. Identical answers: rows with the same answer to every declared item (rows with no answer at all are left out). A duplicate may be a double submission or a data-entry error; check the rows before deciding."),
        note_dup_noid = .("Identical answers: rows with the same answer to every declared item (rows with no answer at all are left out). Declare a respondent ID to check repeated IDs as well."),
        key_missing = .("Missing answers: %s%% of all item answers cannot be used."),
        key_persons = .("%d respondent(s) (%s%%) are above %s%% of missing items."),
        key_persons_none = .("No respondent is above %s%% of missing items."),
        key_dup_id = .("%d respondent ID(s) appear in more than one row."),
        key_dup_rows = .("%d group(s) of rows have identical answers to every item."),
        key_floor_ceiling = .("Floor or ceiling effect (above %s%% at one end): %s."),
        key_zero_var = .("Items without variability: %s. They add nothing to any index of their dimension."),
        key_out_range = .("%d out-of-range score(s), treated as missing, in: %s (details in the warnings above)."),
        interp_out_range = .("Of the %d answers that cannot be used, %d are scores outside the valid range. That many usually means the range does not match the response format rather than errors in the data: check the range before reading the other blocks, because these answers are treated as missing in every index."),
        interp_out_range_few = .("%d score(s) fall outside the valid range and are treated as missing in every index; check the data entry of those cells."),
        interp_persons = .("The respondents above the missing threshold rest on few usable answers, so their indices in the next blocks are less reliable. Missing answers alone do not show careless responding; read them together with the other signals."),
        interp_duplicates = .("Look at the duplicated rows before deciding: a repeated row is usually a double submission or a test entry, and keeping both copies gives that person double weight."),
        interp_floor_ceiling = .("Floor and ceiling effects describe the items, not the respondents: they never count as a signal against anyone, but they lower the precision of the indices at that end of the scale."),
        interp_zero_var = .("Items without variability add nothing to the indices of their dimension; check whether they were coded or exported correctly."),
        interp_clean = .("The data file shows no integrity problem that needs attention before screening the respondents."),
        key_non_int = .("%d non-integer score(s) in: %s. Likert items should hold whole numbers; check the data entry.")
    ),

    dqscreen = list(
        intro_line = .("Flags answers that deserve a second look, within each dimension: atypical does not mean invalid, and no case is ever deleted (how to read each table: jamovi's help panel)."),
        sum_cases = .("Respondents (rows)"),
        sum_scales = .("Dimensions"),
        sum_items = .("Items"),
        sum_scale_items = .("Items in %s"),
        sum_range = .("Valid score range (all dimensions)"),
        sum_range_own = .("Own valid range of %s"),
        sum_neg = .("Negatively worded items (reversed)"),
        sum_codes = .("Codes for missing values"),
        sum_id = .("Respondent ID"),
        sum_attention = .("Attention checks"),
        sum_time = .("Completion time"),
        sum_missing = .("Missing answers (%)"),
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
