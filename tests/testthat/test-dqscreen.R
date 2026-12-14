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
    for (name in c("intItems", "cqDescr", "pfDescr", "cases", "plotSignalsImg"))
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
