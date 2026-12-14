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
# Integrity of the data file (R/integrity-helpers.R), on pathological inputs.
# ES: Integridad del archivo de datos, con entradas patológicas.
# -----------------------------------------------------------------------------

pathological <- function() data.frame(
    a = c(1, 2, 3, -99, 7, 2.5),
    b = factor(c("1", "2", "x", "4", "5", "5")),
    c = c(3, 3, 3, 3, 3, NA),
    check.names = FALSE)

test_that(".dq_integrity separates codes, out-of-range, non-integer and text", {
    r <- DataQualityLab:::.dq_integrity(pathological(), 1, 5, codes = c(-99, -9),
                       scale_of = c(a = "D1", b = "D1", c = "D1"))
    it <- r$items
    expect_identical(it$suspicious, c(1L, 0L, 0L))
    expect_identical(it$outRange, c(1L, 0L, 0L))
    expect_identical(it$nonInt, c(1L, 0L, 0L))
    expect_identical(it$text, c(0L, 1L, 0L))
    # Missing = every answer that cannot be used.
    # ES: Perdido = toda respuesta no utilizable.
    expect_equal(it$missPct, 100 * c(2, 1, 1) / 6)
    expect_true(all(c("out_range", "non_int") %in% it$flags[[1]]))
    expect_true("text" %in% it$flags[[2]])
    expect_identical(it$flags[[3]], "zero_var")
    expect_identical(r$zero_var$item, "c")
    expect_equal(r$zero_var$value, 3)
    expect_identical(r$text_cells, 1L)
    expect_equal(r$overall_missing_pct, 100 * 4 / 18)
    expect_true(all(is.na(r$usable[c(4, 5), "a"])))
})

test_that(".dq_integrity computes floor, ceiling and rare categories over usable answers", {
    x <- data.frame(i1 = c(rep(1, 4), 2, 3, 4, 5, 5, 5), i2 = c(1:5, 1:5))
    r <- DataQualityLab:::.dq_integrity(x, 1, 5, rare_pct = 15, fc_pct = 15)
    expect_equal(r$items$floorPct, c(40, 20))
    expect_equal(r$items$ceilPct, c(30, 20))
    expect_equal(r$items$modalPct, c(40, 20))
    expect_identical(names(r$items$rare[[1]]), c("2", "3", "4"))
    expect_true(all(c("floor", "ceiling", "rare") %in% r$items$flags[[1]]))
    # i2 is uniform: 20% at each end is above 15%, and no category is rare.
    # ES: i2 es uniforme: 20 % en cada extremo supera 15 %, sin categorías escasas.
    expect_length(r$items$rare[[2]], 0)
})

test_that(".dq_integrity counts missing items per respondent and bands them", {
    x <- data.frame(a = c(1, NA, NA, 1, 2), b = c(1, 2, NA, 2, 3), c = c(1, 2, 3, 3, 4),
                    d = c(1, 2, 3, 4, 5), e = c(1, 2, 3, 4, 5))
    r <- DataQualityLab:::.dq_integrity(x, 1, 5, person_pct = 20)
    expect_identical(r$person$missing, c(0L, 1L, 2L, 0L, 0L))
    expect_identical(r$person$flagged, c(FALSE, FALSE, TRUE, FALSE, FALSE))
    # 1 of 5 items is 20%: not above 20%, so in the middle band.
    # ES: 1 de 5 ítems es 20 %: no supera 20 %, queda en la franja media.
    expect_identical(r$bands$n, c(3L, 0L, 1L, 1L))
})

test_that(".dq_integrity finds repeated IDs and identical rows, skipping empty rows", {
    x <- data.frame(a = c(1, 1, 2, NA, NA, 3), b = c(2, 2, 3, NA, NA, 3))
    r <- DataQualityLab:::.dq_integrity(x, 1, 5, id = c("p1", "p2", "p1", "", NA, "p3"),
                       row_names = c("10", "11", "12", "13", "14", "15"))
    expect_identical(r$dup_id, list(c("10", "12")))
    expect_identical(r$dup_rows, list(c("10", "11")))
})

test_that(".dq_integrity copes with a single row, a single item and no usable answer", {
    r <- DataQualityLab:::.dq_integrity(data.frame(a = 3), 1, 5)
    expect_identical(r$items$flags[[1]], "zero_var")
    expect_length(r$dup_rows, 0)
    r <- DataQualityLab:::.dq_integrity(data.frame(a = c(-99, -99), b = c(1, 2)), 1, 5, codes = -99)
    expect_identical(r$items$flags[[1]], "no_usable")
    expect_identical(nrow(r$zero_var), 0L)
    expect_true(is.na(r$items$sd[1]))
})

test_that(".dq_integrity leaves rare categories out for wide ranges", {
    r <- DataQualityLab:::.dq_integrity(data.frame(a = c(0, 50, 100, 100)), 0, 100)
    expect_length(r$items$rare[[1]], 0)
})

test_that(".dq_rows_label and .dq_pct_label format compactly", {
    expect_identical(DataQualityLab:::.dq_rows_label(as.character(1:3)), "1, 2, 3")
    expect_identical(DataQualityLab:::.dq_rows_label(as.character(1:20), max = 2), "1, 2 ... (+18)")
    expect_identical(DataQualityLab:::.dq_pct_label(20), "20")
    expect_identical(DataQualityLab:::.dq_pct_label(7.25), "7.2")
    expect_identical(DataQualityLab:::.dq_pct_label(NA), "")
})

test_that(".dq_integrity uses the range of each item's dimension", {
    x <- data.frame(a = c(1, 5, 8), b = c(1, 5, 8))
    r <- DataQualityLab:::.dq_integrity(x, lo = c(1, 1), hi = c(5, 8))
    expect_identical(r$items$outRange, c(1L, 0L))
    expect_equal(r$items$ceilPct, c(50, 100 / 3))
    expect_identical(names(r$items$rare[[2]]), as.character(c(2:4, 6:7)))
})
