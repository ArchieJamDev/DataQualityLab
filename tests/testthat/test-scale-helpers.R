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
# Declaration of scales and data codes (R/scale-helpers.R).
# ES: Declaración de escalas y códigos de datos.
# -----------------------------------------------------------------------------

test_that(".dq_scale_spec reads scales, drops empty ones and names blank labels", {
    spec <- DataQualityLab:::.dq_scale_spec(list(
        list(label = "Anxiety", vars = c("a1", "a2")),
        list(label = "", vars = c("b1")),
        list(label = "Empty", vars = list())), neg = "a2")
    expect_identical(spec$labels, c("Anxiety", "Dimension 2"))
    expect_identical(spec$all, c("a1", "a2", "b1"))
    expect_identical(spec$empty, "Empty")
    expect_identical(spec$neg, "a2")
    expect_length(spec$repeated, 0)
    expect_length(spec$neg_outside, 0)
})

test_that(".dq_scale_spec finds repeated items and reversed items outside every scale", {
    spec <- DataQualityLab:::.dq_scale_spec(list(
        list(label = "A", vars = c("x1", "x2")),
        list(label = "A", vars = c("x2", "x3"))), neg = c("x3", "z9"))
    expect_identical(spec$repeated, "x2")
    expect_identical(spec$neg_outside, "z9")
    expect_identical(spec$labels, c("A", "A (2)"))
})

test_that(".dq_parse_codes reads numbers and reports what it cannot read", {
    codes <- DataQualityLab:::.dq_parse_codes("-99, -9; 99 999")
    expect_true(codes$ok)
    expect_identical(codes$codes, c(-99, -9, 99, 999))
    expect_true(DataQualityLab:::.dq_parse_codes("")$ok)
    expect_length(DataQualityLab:::.dq_parse_codes("")$codes, 0)
    bad <- DataQualityLab:::.dq_parse_codes("-99, NS/NC")
    expect_false(bad$ok)
    expect_identical(bad$bad, "NS/NC")
})

test_that(".dq_short_scales applies the 4-item, 6-item and 3-scale rules", {
    spec <- DataQualityLab:::.dq_scale_spec(list(
        list(label = "A", vars = paste0("a", 1:3)),
        list(label = "B", vars = paste0("b", 1:5))))
    short <- DataQualityLab:::.dq_short_scales(spec)
    expect_identical(short$even_odd, "A")
    expect_identical(short$person_fit, c("A", "B"))
    expect_true(short$too_few_scales)
})

test_that(".dq_scale_spec keeps one valid range per dimension", {
    spec <- DataQualityLab:::.dq_scale_spec(list(
        list(label = "A", min = 1, max = 5, vars = c("a1", "a2")),
        list(label = "B", min = 0, max = 8, vars = c("b1")),
        list(label = "C", vars = c("c1")),
        list(label = "D", min = 4, max = 4, vars = c("d1"))))
    expect_equal(spec$ranges$B, c(min = 0, max = 8))
    # A range left empty takes the interface defaults.
    # ES: Un rango vacío toma los valores por defecto de la interfaz.
    expect_equal(spec$ranges$C, c(min = 1, max = 5))
    expect_identical(spec$bad_range, "D")
    expect_equal(unname(spec$item_min[c("a1", "b1", "c1")]), c(1, 0, 1))
    expect_equal(unname(spec$item_max[c("a2", "b1")]), c(5, 8))
})
