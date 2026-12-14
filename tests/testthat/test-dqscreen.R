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
# Data Quality Screening: smoke tests of the skeleton (phase 1). Each later
# phase adds the tests of its block.
# ES: Cribado de calidad de datos: pruebas de humo del esqueleto (fase 1).
# Cada fase posterior agrega las pruebas de su bloque.
# -----------------------------------------------------------------------------

test_that("dqscreen shows the one-line introduction and nothing else until a dimension has items", {
    data <- edgeQuestionnaire()
    data$id <- seq_len(nrow(data))
    # A respondent ID keeps one column in the data jamovi sends.
    # ES: Un ID de persona mantiene una columna en los datos que envía jamovi.
    a <- runAnalysis("dqscreen", data, idVar = "id")
    expect_match(htmlText(a$results$intro), "help panel")
    expect_false(a$results$warnings$visible)
    expect_length(a$results$summary$rowKeys, 0)
})

test_that("dqscreen fills the summary, warnings and record for a clean questionnaire", {
    data <- edgeQuestionnaire()
    a <- runAnalysis("dqscreen", data, scales = edgeScales(data), negItems = edgeNegItems())
    df <- a$results$summary$asDF
    expect_identical(df$value[df$element == "Respondents (rows)"], "200")
    expect_identical(df$value[df$element == "Dimensions"], "3")
    expect_identical(df$value[df$element == "Items"], "18")
    expect_match(htmlText(a$results$intro), "atypical does not mean invalid")
    # No warning applies to three dimensions of six items.
    # ES: Ningún aviso aplica a tres dimensiones de seis ítems.
    expect_false(a$results$warnings$visible)
    expect_match(htmlText(a$results$keySummary), "3 dimension")
    expect_match(a$results$reproducibilityCode$content, "scales <- list(", fixed = TRUE)
    # The code of the record parses.
    # ES: El código del registro se puede analizar.
    expect_silent(parse(text = a$results$reproducibilityCode$content))
})

test_that("dqscreen keeps the tables of later phases hidden", {
    data <- edgeQuestionnaire()
    a <- runAnalysis("dqscreen", data, scales = edgeScales(data))
    for (name in c("cqDescr", "pfDescr", "cases", "plotSignalsImg"))
        expect_false(a$results$get(name)$visible)
})

test_that("dqscreen warns about short scales and too few scales", {
    data <- edgeQuestionnaire(scales = 2, items = 3)
    a <- runAnalysis("dqscreen", data, scales = edgeScales(data, scales = 2, items = 3),
                     doPersonFit = TRUE)
    warn <- htmlText(a$results$warnings)
    expect_match(warn, "Fewer than 3 dimensions")
    expect_match(warn, "fewer than 6 items")
})

test_that("dqscreen rejects an item declared in two scales (Category A)", {
    data <- edgeQuestionnaire()
    scales <- edgeScales(data)
    scales[[2]]$vars <- c(scales[[2]]$vars, scales[[1]]$vars[1])
    expect_error(runAnalysis("dqscreen", data, scales = scales), "more than one dimension")
})

test_that("dqscreen rejects a reversed item outside every scale (Category A)", {
    data <- edgeQuestionnaire()
    scales <- edgeScales(data)[1:2]
    expect_error(runAnalysis("dqscreen", data, scales = scales, negItems = "s3_i6"),
                 "do not belong to any declared dimension")
})

test_that("dqscreen rejects an empty score range and unreadable codes (Category A)", {
    data <- edgeQuestionnaire()
    scales <- edgeScales(data)
    scales[[2]]$range <- "5-5"
    expect_error(runAnalysis("dqscreen", data, scales = scales),
                 "Dimension 2 \\(5-5\\)")
    expect_error(runAnalysis("dqscreen", data, scales = edgeScales(data), scoreMin = 5, scoreMax = 5),
                 "Dimension 1 \\(5-5\\)")
    scales[[2]]$range <- "1 hasta 8"
    expect_error(runAnalysis("dqscreen", data, scales = scales), "could not be read")
    expect_error(runAnalysis("dqscreen", data, scales = edgeScales(data), missCodes = "-99, NA?"),
                 "could not be read")
    data$attn <- 5
    expect_error(runAnalysis("dqscreen", data, scales = edgeScales(data),
                             attnItems = list(list(vars = "attn", correct = "five"))),
                 "attention check")
})

test_that("dqscreen accepts item names with special characters", {
    data <- edgeQuestionnaire()
    names(data)[1:3] <- c("niño_años", "café ± más", "ítem 3 (inv.)")
    a <- runAnalysis("dqscreen", data, scales = edgeScales(data), negItems = "ítem 3 (inv.)")
    expect_true(a$results$summary$isFilled())
    expect_silent(parse(text = a$results$reproducibilityCode$content))
})

test_that("dqscreen treats every item as positively worded when none is listed", {
    data <- edgeQuestionnaire()
    a <- runAnalysis("dqscreen", data, scales = edgeScales(data))
    df <- a$results$summary$asDF
    expect_identical(df$value[df$element == "Negatively worded items (reversed)"], "none")
    expect_match(htmlText(a$results$choicesGuide), "treated as positively worded")
})

# -----------------------------------------------------------------------------
# Block 1. Integrity (phase 2).
# ES: Bloque 1. Integridad (fase 2).
# -----------------------------------------------------------------------------

test_that("dqscreen fills the integrity tables for a clean questionnaire", {
    data <- edgeQuestionnaire()
    data$id <- seq_len(nrow(data))
    a <- runAnalysis("dqscreen", data, scales = edgeScales(data), negItems = edgeNegItems(), idVar = "id")
    items <- a$results$intItems$asDF
    expect_identical(nrow(items), 18L)
    expect_true(all(items$missPct == 0))
    persons <- a$results$intPersons$asDF
    expect_identical(persons$n[1], 200L)
    expect_true(a$results$intDuplicates$visible)
    expect_identical(a$results$intDuplicates$asDF$type, "None found")
    expect_false(a$results$intZeroVar$visible)
    expect_match(htmlText(a$results$keySummary), "No respondent is above 20% of missing items")
    expect_silent(parse(text = a$results$reproducibilityCode$content))
})

test_that("dqscreen reports missing codes, out-of-range scores, duplicates and zero variance", {
    data <- edgeQuestionnaire()
    data$id <- seq_len(nrow(data))
    data$id[2] <- 1
    data[5, 1:6] <- data[4, 1:6]
    data[5, 7:18] <- data[4, 7:18]
    data$s1_i1[10] <- -99
    data$s1_i2[11] <- 8
    data[12, 1:6] <- NA
    data$s2_i1 <- 3
    a <- runAnalysis("dqscreen", data, scales = edgeScales(data), idVar = "id")
    items <- a$results$intItems$asDF
    expect_identical(items$suspicious[items$item == "s1_i1"], 1L)
    expect_identical(items$outRange[items$item == "s1_i2"], 1L)
    expect_match(items$flag[items$item == "s2_i1"], "constant")
    dup <- a$results$intDuplicates$asDF
    expect_true(all(c("Repeated ID", "Identical answers") %in% dup$type))
    expect_identical(dup$rows[dup$type == "Repeated ID"], "1, 2")
    expect_identical(dup$rows[dup$type == "Identical answers"], "4, 5")
    expect_true(a$results$intZeroVar$visible)
    # Row 12 misses 6 of 18 items (33%): above 20%.
    # ES: La fila 12 pierde 6 de 18 ítems (33 %): supera el 20 %.
    expect_match(a$results$intPersons$notes$rows$note, "12")
    key <- htmlText(a$results$keySummary)
    expect_match(key, "out-of-range")
    expect_match(key, "Items without variability: s2\\_i1", fixed = TRUE)
})

test_that("dqscreen reads items stored as factors and rejects text-only items", {
    data <- edgeQuestionnaire(scales = 1)
    data$s1_i1 <- factor(data$s1_i1)
    a <- runAnalysis("dqscreen", data, scales = edgeScales(data, scales = 1))
    expect_identical(a$results$intItems$asDF$missPct[1], 0)
    data$s1_i2 <- factor(rep(c("low", "high"), length.out = nrow(data)))
    expect_error(runAnalysis("dqscreen", data, scales = edgeScales(data, scales = 1)), "s1_i2")
})
test_that("dqscreen uses the general range and the own range of a dimension", {
    data <- edgeQuestionnaire()
    scales <- edgeScales(data)
    a <- runAnalysis("dqscreen", data, scales = scales)
    df <- a$results$summary$asDF
    expect_identical(df$value[df$element == "Valid score range (all dimensions)"], "1-5")
    expect_false(any(grepl("Own valid range", df$element)))
    expect_match(htmlText(a$results$choicesGuide), "1 to 5, in every dimension", fixed = TRUE)
    scales[[3]]$range <- "1-8"
    a <- runAnalysis("dqscreen", data, scales = scales)
    df <- a$results$summary$asDF
    expect_identical(df$value[df$element == "Own valid range of Dimension 3"], "1-8")
    expect_match(htmlText(a$results$choicesGuide), "Dimension 3 1-8", fixed = TRUE)
    expect_match(a$results$reproducibilityCode$content, "`Dimension 3` = c(1, 8)", fixed = TRUE)
    expect_silent(parse(text = a$results$reproducibilityCode$content))
})

test_that("dqscreen counts out-of-range scores with the range of each dimension", {
    data <- edgeQuestionnaire()
    data$s3_i1[1:3] <- c(6, 7, 8)
    scales <- edgeScales(data)
    a <- runAnalysis("dqscreen", data, scales = scales)
    items <- a$results$intItems$asDF
    expect_identical(items$outRange[items$item == "s3_i1"], 3L)
    scales[[3]]$range <- "1-8"
    a <- runAnalysis("dqscreen", data, scales = scales)
    items <- a$results$intItems$asDF
    expect_identical(items$outRange[items$item == "s3_i1"], 0L)
    expect_silent(parse(text = a$results$reproducibilityCode$content))
})

test_that("dqscreen shows the out-of-range values found and does not repeat warnings", {
    data <- edgeQuestionnaire()
    data$s2_i1[1:4] <- c(6, 7, 7, 6)
    a <- runAnalysis("dqscreen", data, scales = c(edgeScales(data), list(list(label = "Empty", range = "", vars = list()))))
    warn <- htmlText(a$results$warnings)
    expect_match(warn, "Dimension 2: 4 score(s) outside the valid range 1-5 (values found: 6 (2), 7 (2))", fixed = TRUE)
    expect_match(warn, "go from 1 to 7", fixed = TRUE)
    # Empty dimensions are ignored without a warning.
    # ES: Las dimensiones vacías se ignoran sin aviso.
    expect_false(grepl("Empty", warn))
    key <- htmlText(a$results$keySummary)
    expect_false(grepl("Warnings", key))
    expect_match(htmlText(a$results$interpretation), "fall outside the valid range")
    expect_false(grepl("Equivalent R code", htmlText(a$results$reproducibility)))
})
