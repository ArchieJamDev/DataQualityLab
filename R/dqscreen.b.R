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
# Data Quality Screening.
# ES: Cribado de calidad de datos.
#
# This file implements the single analysis of DataQualityLab version 1:
# integrity of the data file, careless-responding indices, polytomous person
# fit and the convergence of these signals into a review priority per
# respondent, all within each declared scale. No step deletes, imputes or
# recodes a case in the user's data (ARCHITECTURE.md §16).
#
# ES: Este archivo implementa el único análisis de la versión 1 de
# DataQualityLab: integridad del archivo de datos, índices de respuesta
# descuidada, ajuste persona politómico y la convergencia de estas señales en
# una prioridad de revisión por persona, todo dentro de cada escala
# declarada. Ningún paso borra, imputa ni recodifica un caso en los datos del
# usuario.
#
# Workflow (DEVELOPER_GUIDE.md §8)
#   1. Validate the declaration of scales (Category A)
#   2. Integrity on the raw data
#   3. Careless indices within each scale              [phase 3]
#   4. Person fit within each scale                    [phase 4]
#   5. Convergence and saved columns                   [phase 5]
#   6. Plots (state only)                              [phase 6]
#   7. Interpretation, key findings, method paragraph, reproducibility
#
# ES: Flujo
#   1. Validar la declaración de escalas (Categoría A)
#   2. Integridad sobre los datos en bruto
#   3. Índices de descuido dentro de cada escala       [fase 3]
#   4. Ajuste persona dentro de cada escala            [fase 4]
#   5. Convergencia y columnas guardadas               [fase 5]
#   6. Gráficos (solo estado)                          [fase 6]
#   7. Interpretación, hallazgos clave, párrafo de método, reproducibilidad
#
# Error policy (CODE_STYLE.md §19.1):
#   Category A - an item declared in two scales, a negatively worded item
#     outside every scale, a dimension whose valid range has its minimum
#     not below its maximum, unreadable missing-value codes or attention answers ->
#     jmvcore::reject().
#   Category B - short scales and too few scales -> methodological warning;
#     any block that fails -> its table still renders, with a "Not
#     computable" row and a footnote naming the reason.
#
# ES: Política de errores (CODE_STYLE.md §19.1):
#   Categoría A - un ítem declarado en dos escalas, un ítem negativo fuera de
#     toda escala, un rango cuyo mínimo no es menor que su máximo, códigos de
#     perdidos o respuestas de atención ilegibles -> jmvcore::reject().
#   Categoría B - escalas cortas y pocas escalas -> aviso metodológico;
#     cualquier bloque que falle -> su tabla se muestra igual, con una fila
#     "No computable" y una nota al pie con la razón.
# -----------------------------------------------------------------------------

dqscreenClass <- if (requireNamespace("jmvcore", quietly = TRUE)) R6::R6Class(
    "dqscreenClass",
    inherit = dqscreenBase,
    private = list(

        # Results of the blocks that later phases of the build fill (DEVELOPER_
        # GUIDE.md §18). They stay hidden until their block is implemented;
        # each phase removes its names from this list.
        # ES: Resultados de los bloques que llenan las fases siguientes de la
        # construcción. Quedan ocultos hasta que su bloque se implementa; cada
        # fase quita sus nombres de esta lista.
        .pending = c("cqDescr", "cqSynPairs", "pfDescr",
                     "cases", "ruleRates", "overlap", "combos",
                     "plotIndexes", "plotSignalsImg", "plotMahalQQImg", "plotOverlapImg",
                     "methodText"),

        # Lines of the key findings summary of this run.
        # ES: Líneas del resumen de hallazgos de esta ejecución.
        .key = NULL,

        # Integrity results of this run, kept for the later blocks (usable
        # answers, respondents above the missing threshold, duplicates).
        # ES: Resultados de integridad de esta ejecución, guardados para los
        # bloques siguientes.
        .integrity = NULL,
        .addKey = function(type, text) {
            if (!is.null(private$.key) && length(text) > 0)
                private$.key[[type]] <- c(private$.key[[type]], text)
        },

        .init = function() {
            for (name in private$.pending)
                self$results$get(name)$setVisible(FALSE)
        },

        .run = function() {

            # -----------------------------------------------------------------
            # Initial setup.
            # ES: Configuración inicial.
            # -----------------------------------------------------------------
            lang <- .dq_lang(self$options)
            . <- tr <- lang$tr
            txt <- function(section, key) .dq_text(lang, section, key)

            spec <- .dq_scale_spec(self$options$scales, self$options$negItems,
                                   lo = self$options$scoreMin, hi = self$options$scoreMax)

            # One line under the title, always: what the analysis does and
            # where to read more. The full introduction is in the help panel
            # (jamovi/docs/dqscreen.md).
            # ES: Una línea bajo el título, siempre: qué hace el análisis y
            # dónde leer más. La introducción completa está en el panel de
            # ayuda (jamovi/docs/dqscreen.md).
            self$results$intro$setContent(.dq_md_paragraphs(txt("dqscreen", "intro_line")))
            if (length(spec$all) == 0) {
                self$results$warnings$setVisible(FALSE)
                return()
            }
            private$.key <- list(findings = character(0), uncertain = character(0), warnings = character(0))

            # -----------------------------------------------------------------
            # Validation of the declaration (Category A).
            # ES: Validación de la declaración (Categoría A).
            # -----------------------------------------------------------------
            if (length(spec$repeated) > 0)
                jmvcore::reject(sprintf(txt("common", "repeated_items"), paste(spec$repeated, collapse = ", ")))
            if (length(spec$neg_outside) > 0)
                jmvcore::reject(sprintf(txt("common", "neg_outside"), paste(spec$neg_outside, collapse = ", ")))
            if (length(spec$bad_range_text) > 0)
                jmvcore::reject(sprintf(txt("common", "bad_range_text"), paste(spec$bad_range_text, collapse = ", ")))
            if (length(spec$bad_range) > 0)
                jmvcore::reject(sprintf(txt("common", "bad_range"), paste(vapply(spec$bad_range, function(l)
                    paste0(l, " (", private$.rangeLabel(spec, l), ")"), character(1)), collapse = ", ")))
            codes <- .dq_parse_codes(self$options$missCodes)
            if (!codes$ok)
                jmvcore::reject(sprintf(txt("common", "bad_codes"), paste(codes$bad, collapse = ", ")))
            attention <- private$.attention(lang)
            if (nrow(self$data) == 0)
                jmvcore::reject(txt("common", "no_data"))

            # -----------------------------------------------------------------
            # Block 1. Integrity of the data file, on the raw answers.
            # ES: Bloque 1. Integridad del archivo de datos, sobre las
            # respuestas en bruto.
            # -----------------------------------------------------------------
            integrity <- private$.computeIntegrity(lang, spec, codes)

            # -----------------------------------------------------------------
            # Methodological warnings (Category B) and summary.
            # ES: Avisos metodológicos (Categoría B) y resumen.
            # -----------------------------------------------------------------
            private$.fillWarnings(lang, spec, integrity)
            private$.fillSummary(lang, spec, codes, attention, integrity)
            private$.addKey("findings", sprintf(txt("dqscreen", "key_declared"),
                                                nrow(self$data), length(spec$labels), length(spec$all)))
            private$.fillIntegrity(lang, integrity)

            # -----------------------------------------------------------------
            # Teaching blocks, interpretation, key findings and record.
            # ES: Bloques didácticos, interpretación, hallazgos clave y
            # registro.
            # -----------------------------------------------------------------
            if (isTRUE(self$options$showChoicesGuide))
                self$results$choicesGuide$setContent(private$.choices(lang, spec, codes))
            interp <- c(txt("dqscreen", "interp_declared"), private$.integrityInterp(lang, integrity))
            self$results$interpretation$setContent(.dq_md_paragraphs(interp))
            if (isTRUE(self$options$showKeySummary))
                self$results$keySummary$setContent(.dq_key_summary(lang, private$.key))
            if (isTRUE(self$options$showRepro))
                private$.fillRepro(lang, spec, codes)
        },

        # ---------------------------------------------------------------------
        # Attention checks: each item with its correct answer(s).
        # ES: Ítems de atención: cada ítem con su(s) respuesta(s) correcta(s).
        # ---------------------------------------------------------------------
        .attention = function(lang) {
            out <- list()
            for (entry in self$options$attnItems) {
                var <- unlist(entry$vars)
                if (length(var) == 0)
                    next
                parsed <- .dq_parse_codes(entry$correct)
                if (!parsed$ok || length(parsed$codes) == 0)
                    jmvcore::reject(sprintf(.dq_text(lang, "common", "bad_attention"),
                                            var[1], if (is.null(entry$correct)) "" else entry$correct))
                out[[var[1]]] <- parsed$codes
            }
            out
        },

        .rangeLabel = function(spec, label) {
            r <- spec$ranges[[label]]
            paste0(r[["min"]], "-", r[["max"]])
        },

        .fillWarnings = function(lang, spec, integrity) {
            txt <- function(key) .dq_text(lang, "warnings", key)
            short <- .dq_short_scales(spec)
            items <- character(0)
            # Dimensions left without items are ignored silently: they do not
            # change any result (Archie's test, 2026-12-14).
            # ES: Las dimensiones sin ítems se ignoran sin aviso: no cambian
            # ningún resultado.
            items <- c(items, private$.outOfRangeWarnings(lang, spec, integrity))
            no_usable <- integrity$items$item[integrity$items$valid == 0]
            if (length(no_usable) > 0)
                items <- c(items, sprintf(txt("no_usable"), paste(no_usable, collapse = ", ")))
            if (integrity$text_cells > 0)
                items <- c(items, sprintf(txt("text_cells"), integrity$text_cells,
                                          paste(integrity$items$item[integrity$items$text > 0], collapse = ", ")))
            if (isTRUE(self$options$doEvenOdd)) {
                if (short$too_few_scales)
                    items <- c(items, txt("eo_few_scales"))
                else if (length(short$even_odd) > 0)
                    items <- c(items, sprintf(txt("eo_short"), paste(short$even_odd, collapse = ", ")))
            }
            if (isTRUE(self$options$doPersonFit) && length(short$person_fit) > 0)
                items <- c(items, sprintf(txt("pf_short"), paste(short$person_fit, collapse = ", ")))
            # Only warnings that apply to these data and options; the
            # general caveats are in the help panel.
            # ES: Solo los avisos que aplican a estos datos y opciones; las
            # advertencias generales están en el panel de ayuda.
            self$results$warnings$setVisible(length(items) > 0)
            if (length(items) > 0)
                self$results$warnings$setContent(.dq_md_list(items))
        },

        .fillSummary = function(lang, spec, codes, attention, integrity) {
            txt <- function(key) .dq_text(lang, "dqscreen", key)
            none <- .dq_text(lang, "common", "none")
            listed <- function(x) if (length(x) == 0) none else paste(x, collapse = ", ")
            table <- self$results$summary
            row <- function(key, element, value)
                .dq_add_row(table, key, list(element = element, value = as.character(value)))
            row("cases", txt("sum_cases"), nrow(self$data))
            row("scales", txt("sum_scales"), length(spec$labels))
            row("items", txt("sum_items"), length(spec$all))
            for (k in seq_along(spec$labels))
                row(paste0("scale", k), sprintf(txt("sum_scale_items"), spec$labels[k]),
                    paste0(length(spec$items[[k]]), " (", paste(spec$items[[k]], collapse = ", "), ")"))
            # The general range, then only the dimensions with their own.
            # ES: El rango general y luego solo las dimensiones con uno propio.
            row("range", txt("sum_range"), paste0(self$options$scoreMin, "-", self$options$scoreMax))
            for (k in seq_along(spec$own))
                row(paste0("range", k), sprintf(txt("sum_range_own"), spec$own[k]),
                    private$.rangeLabel(spec, spec$own[k]))
            row("neg", txt("sum_neg"), listed(spec$neg))
            row("codes", txt("sum_codes"), listed(codes$codes))
            row("id", txt("sum_id"), listed(self$options$idVar))
            row("attention", txt("sum_attention"), listed(names(attention)))
            row("time", txt("sum_time"), listed(self$options$timeVar))
            row("missing", txt("sum_missing"), .dq_fmt_num(integrity$overall_missing_pct, 1))
        },

        .choices = function(lang, spec, codes) {
            txt <- function(key) .dq_text(lang, "choices", key)
            none <- .dq_text(lang, "common", "none")
            neg_body <- if (length(spec$neg) == 0) txt("neg_none") else txt("neg_raw")
            .dq_choices_guide(lang, list(
                c(if (length(spec$own) == 0)
                      sprintf(txt("h_range"), self$options$scoreMin, self$options$scoreMax)
                  else sprintf(txt("h_range_own"), self$options$scoreMin, self$options$scoreMax,
                               paste(vapply(spec$own, function(l)
                                   paste0(l, " ", private$.rangeLabel(spec, l)), character(1)), collapse = "; ")),
                  txt("range_body")),
                c(sprintf(txt("h_neg"), if (length(spec$neg) == 0) none else paste(spec$neg, collapse = ", ")), neg_body),
                c(sprintf(txt("h_codes"), if (length(codes$codes) == 0) none else paste(codes$codes, collapse = ", ")),
                  txt("codes_body")),
                c(sprintf(txt("h_person_miss"), .dq_pct_label(self$options$personMissPct)), txt("person_miss_body")),
                c(sprintf(txt("h_floor_ceiling"), .dq_pct_label(self$options$floorCeilPct)), txt("floor_ceiling_body")),
                c(sprintf(txt("h_rare"), .dq_pct_label(self$options$rareCatPct)), txt("rare_body"))))
        },

        # ---------------------------------------------------------------------
        # Block 1. Integrity of the data file.
        # ES: Bloque 1. Integridad del archivo de datos.
        # ---------------------------------------------------------------------
        .computeIntegrity = function(lang, spec, codes) {
            data <- self$data
            scale_of <- unlist(lapply(seq_along(spec$labels), function(k)
                stats::setNames(rep(spec$labels[k], length(spec$items[[k]])), spec$items[[k]])))
            id <- if (length(self$options$idVar) > 0) data[[self$options$idVar]] else NULL
            rows <- rownames(data)
            if (is.null(rows) || any(is.na(suppressWarnings(as.integer(rows)))))
                rows <- as.character(seq_len(nrow(data)))
            result <- .dq_integrity(data[spec$all], lo = spec$item_min[spec$all], hi = spec$item_max[spec$all],
                                    codes = codes$codes, scale_of = scale_of,
                                    rare_pct = self$options$rareCatPct, fc_pct = self$options$floorCeilPct,
                                    person_pct = self$options$personMissPct, id = id, row_names = rows)
            # Category A: an item whose cells are all text cannot be scored.
            # ES: Categoría A: un ítem cuyas celdas son todas texto no se
            # puede puntuar.
            text_only <- result$items$item[result$items$valid == 0 & result$items$text > 0 &
                                           result$items$outRange == 0 & result$items$suspicious == 0]
            if (length(text_only) > 0)
                jmvcore::reject(sprintf(.dq_text(lang, "common", "text_items"), paste(text_only, collapse = ", ")))
            private$.integrity <- result
            result
        },

        .fillIntegrity = function(lang, integrity) {
            txt <- function(key) .dq_text(lang, "integrity", key)
            pct <- function(x) .dq_pct_label(x)
            flag_label <- function(flags) {
                if (length(flags) == 0)
                    return("")
                paste(vapply(flags, function(f) txt(paste0("flag_", f)), character(1)), collapse = ", ")
            }

            table <- self$results$intItems
            items <- integrity$items
            for (j in seq_len(nrow(items))) {
                rare <- items$rare[[j]]
                rare_txt <- if (length(rare) == 0) "" else
                    paste0(names(rare), " (", formatC(rare, format = "f", digits = 1), "%)", collapse = ", ")
                .dq_add_row(table, items$item[j], list(
                    item = items$item[j], scale = items$scale[j],
                    missPct = items$missPct[j], outRange = items$outRange[j], nonInt = items$nonInt[j],
                    suspicious = items$suspicious[j], sd = items$sd[j], modalPct = items$modalPct[j],
                    rareCats = rare_txt, floorPct = items$floorPct[j], ceilPct = items$ceilPct[j],
                    flag = flag_label(items$flags[[j]])))
            }
            table$setNote("def", sprintf(txt("note_items"), pct(self$options$floorCeilPct),
                                         pct(self$options$rareCatPct)))

            table <- self$results$intPersons
            half <- self$options$personMissPct / 2
            labels <- c(none = txt("band_none"),
                        low = sprintf(txt("band_low"), pct(half)),
                        mid = sprintf(txt("band_mid"), pct(half), pct(self$options$personMissPct)),
                        high = sprintf(txt("band_high"), pct(self$options$personMissPct)))
            for (k in seq_len(nrow(integrity$bands))) {
                b <- integrity$bands$band[k]
                .dq_add_row(table, b, list(band = labels[[b]], n = integrity$bands$n[k],
                                           pct = integrity$bands$pct[k]))
            }
            flagged <- integrity$person$row[integrity$person$flagged]
            table$setNote("rows", if (length(flagged) == 0)
                sprintf(txt("note_persons_none"), pct(self$options$personMissPct))
                else sprintf(txt("note_persons"), pct(self$options$personMissPct), .dq_rows_label(flagged)))

            table <- self$results$intDuplicates
            id_values <- if (length(self$options$idVar) > 0)
                as.character(self$data[[self$options$idVar]]) else character(0)
            rows <- integrity$person$row
            for (g in seq_along(integrity$dup_id)) {
                group <- integrity$dup_id[[g]]
                .dq_add_row(table, paste0("id", g), list(type = txt("dup_id"),
                    group = trimws(id_values[match(group[1], rows)]), rows = .dq_rows_label(group)))
            }
            for (g in seq_along(integrity$dup_rows))
                .dq_add_row(table, paste0("row", g), list(type = txt("dup_rows"),
                    group = sprintf(txt("dup_group"), g), rows = .dq_rows_label(integrity$dup_rows[[g]])))
            if (length(integrity$dup_id) + length(integrity$dup_rows) == 0)
                .dq_add_row(table, "none", list(type = txt("dup_none"), group = "", rows = ""))
            table$setNote("def", if (length(self$options$idVar) > 0) txt("note_dup") else txt("note_dup_noid"))

            table <- self$results$intZeroVar
            zero <- integrity$zero_var
            table$setVisible(nrow(zero) > 0)
            for (j in seq_len(nrow(zero)))
                .dq_add_row(table, zero$item[j], list(item = zero$item[j], scale = zero$scale[j],
                                                       value = zero$value[j]))

            private$.integrityKey(lang, integrity, add = TRUE)
        },

        # Out-of-range scores by dimension, with the values found and the
        # range observed, so that a range set too narrow is easy to spot.
        # ES: Puntajes fuera de rango por dimensión, con los valores hallados
        # y el rango observado, para detectar un rango demasiado estrecho.
        .outOfRangeWarnings = function(lang, spec, integrity) {
            items <- integrity$items
            out <- character(0)
            for (label in spec$labels) {
                rows <- items$item %in% spec$items[[label]]
                values <- unlist(items$oor[rows])
                if (length(values) == 0)
                    next
                counts <- table(values)
                found <- paste0(names(counts), " (", as.integer(counts), ")", collapse = ", ")
                observed <- unlist(items$observed[rows])
                out <- c(out, sprintf(.dq_text(lang, "warnings", "out_of_range"), label, length(values),
                                      private$.rangeLabel(spec, label), found,
                                      format(min(observed, na.rm = TRUE)), format(max(observed, na.rm = TRUE))))
            }
            out
        },

        # Applied interpretation of the integrity block: what the findings
        # mean and what to do next, without repeating the key findings.
        # ES: Interpretación aplicada del bloque de integridad: qué significan
        # los hallazgos y qué hacer, sin repetir los hallazgos clave.
        .integrityInterp = function(lang, integrity) {
            txt <- function(key) .dq_text(lang, "integrity", key)
            items <- integrity$items
            has <- function(flag) any(vapply(items$flags, function(f) flag %in% f, logical(1)))
            out <- character(0)
            n_oor <- sum(items$outRange)
            n_unusable <- sum(is.na(integrity$usable))
            # Many out-of-range scores (5% of all answers or more) point to a
            # range that does not match the response format; a few, to typing
            # errors.
            # ES: Muchos puntajes fuera de rango (5 % o más de las respuestas)
            # apuntan a un rango que no coincide con el formato; pocos, a
            # errores de digitación.
            if (n_oor >= 0.05 * length(integrity$usable))
                out <- c(out, sprintf(txt("interp_out_range"), n_unusable, n_oor))
            else if (n_oor > 0)
                out <- c(out, sprintf(txt("interp_out_range_few"), n_oor))
            if (any(integrity$person$flagged))
                out <- c(out, txt("interp_persons"))
            if (length(integrity$dup_id) + length(integrity$dup_rows) > 0)
                out <- c(out, txt("interp_duplicates"))
            if (has("floor") || has("ceiling"))
                out <- c(out, txt("interp_floor_ceiling"))
            if (has("zero_var") || has("no_usable"))
                out <- c(out, txt("interp_zero_var"))
            if (length(out) == 0)
                out <- txt("interp_clean")
            out
        },

        # Dynamic sentences on integrity: they feed the key findings and the
        # interpretation, so both say the same thing.
        # ES: Frases dinámicas sobre integridad: alimentan los hallazgos clave
        # y la interpretación, para que ambos digan lo mismo.
        .integrityKey = function(lang, integrity, add = FALSE) {
            txt <- function(key) .dq_text(lang, "integrity", key)
            pct <- function(x) .dq_pct_label(x)
            items <- integrity$items
            has <- function(flag) items$item[vapply(items$flags, function(f) flag %in% f, logical(1))]
            findings <- sprintf(txt("key_missing"), pct(integrity$overall_missing_pct))
            n_flag <- sum(integrity$person$flagged)
            findings <- c(findings, if (n_flag == 0)
                sprintf(txt("key_persons_none"), pct(self$options$personMissPct))
                else sprintf(txt("key_persons"), n_flag, pct(100 * n_flag / max(nrow(integrity$person), 1)),
                             pct(self$options$personMissPct)))
            if (length(integrity$dup_id) > 0)
                findings <- c(findings, sprintf(txt("key_dup_id"), length(integrity$dup_id)))
            if (length(integrity$dup_rows) > 0)
                findings <- c(findings, sprintf(txt("key_dup_rows"), length(integrity$dup_rows)))
            fc <- items$item[items$item %in% c(has("floor"), has("ceiling"))]
            if (length(fc) > 0)
                findings <- c(findings, sprintf(txt("key_floor_ceiling"), pct(self$options$floorCeilPct),
                                                paste(fc, collapse = ", ")))
            if (length(has("zero_var")) > 0)
                findings <- c(findings, sprintf(txt("key_zero_var"), paste(has("zero_var"), collapse = ", ")))
            uncertain <- character(0)
            if (sum(items$outRange) > 0)
                uncertain <- c(uncertain, sprintf(txt("key_out_range"), sum(items$outRange),
                                                  paste(has("out_range"), collapse = ", ")))
            if (sum(items$nonInt) > 0)
                uncertain <- c(uncertain, sprintf(txt("key_non_int"), sum(items$nonInt),
                                                  paste(has("non_int"), collapse = ", ")))
            if (add) {
                private$.addKey("findings", findings)
                private$.addKey("uncertain", uncertain)
            }
            c(findings, uncertain)
        },

        # ---------------------------------------------------------------------
        # Reproducibility record: the declaration of scales as R code. The
        # calls of each block are added by its phase.
        # ES: Registro de reproducibilidad: la declaración de escalas como
        # código R. Las llamadas de cada bloque las agrega su fase.
        # ---------------------------------------------------------------------
        .fillRepro = function(lang, spec, codes) {
            scales <- vapply(seq_along(spec$labels), function(k)
                paste0("    ", encodeString(spec$labels[k], quote = "`"), " = ", .dq_r_vector(spec$items[[k]])),
                character(1))
            code <- c("# data: the dataset, with the columns used by this analysis",
                      "scales <- list(", paste(scales, collapse = ",\n"), ")",
                      paste0("negItems <- ", .dq_r_vector(spec$neg)),
                      "scoreRange <- list(",
                      paste(vapply(seq_along(spec$labels), function(k)
                          paste0("    ", encodeString(spec$labels[k], quote = "`"), " = c(",
                                 spec$ranges[[k]][["min"]], ", ", spec$ranges[[k]][["max"]], ")"), character(1)),
                            collapse = ",\n"), ")",
                      paste0("missCodes <- c(", paste(codes$codes, collapse = ", "), ")"),
                      "",
                      "# Block 1. Integrity: usable answers (numbers, not codes, within the range",
                      "# of their dimension)",
                      "usable <- do.call(cbind, lapply(names(scales), function(s) {",
                      "    as.data.frame(lapply(data[scales[[s]]], function(v) {",
                      "        v <- suppressWarnings(as.numeric(as.character(v)))",
                      "        v[v %in% missCodes | v < scoreRange[[s]][1] | v > scoreRange[[s]][2]] <- NA",
                      "        v",
                      "    }), check.names = FALSE)",
                      "}))",
                      "round(100 * colMeans(is.na(usable)), 1)  # missing (%) by item",
                      "personMissing <- 100 * rowMeans(is.na(usable))",
                      paste0("which(personMissing > ", self$options$personMissPct, ")  # respondents flagged"),
                      "sapply(names(scales), function(s) sapply(usable[scales[[s]]], function(v)",
                      "    round(100 * c(floor = mean(v == scoreRange[[s]][1], na.rm = TRUE),",
                      "                  ceiling = mean(v == scoreRange[[s]][2], na.rm = TRUE)), 1)), simplify = FALSE)",
                      if (length(self$options$idVar) > 0)
                          paste0("which(duplicated(data[[", encodeString(self$options$idVar, quote = "\""),
                                 "]], incomparables = NA) | duplicated(data[[", encodeString(self$options$idVar, quote = "\""),
                                 "]], fromLast = TRUE, incomparables = NA))  # repeated IDs"))
            block <- .dq_repro_block(lang, code)
            self$results$reproducibility$setContent(block$text)
            self$results$reproducibilityCode$setContent(block$code)
        },

        # ---------------------------------------------------------------------
        # Render functions. The plots arrive in phase 6; until then they draw
        # nothing (their images are hidden in .init()).
        # ES: Funciones de render. Los gráficos llegan en la fase 6; hasta
        # entonces no dibujan nada (sus imágenes se ocultan en .init()).
        # ---------------------------------------------------------------------
        .plotIndex = function(image, ggtheme, theme, ...) FALSE,
        .plotSignals = function(image, ggtheme, theme, ...) FALSE,
        .plotMahalQQ = function(image, ggtheme, theme, ...) FALSE,
        .plotOverlap = function(image, ggtheme, theme, ...) FALSE
    )
)
