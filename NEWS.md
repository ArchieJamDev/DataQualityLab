# DataQualityLab 0.1.0 (development, DOI pending until the first release)

First steps of the module. Nothing is released yet; the analysis itself is
built in the order listed in DEVELOPER_GUIDE.md §18, one pull request per
step.

## Changes visible to users

* Report polish after Archie's test with real data (2026-12-14): the
  warnings appear once, at the top, and no longer again inside the key
  findings; the introduction is a single sentence; an empty dimension is
  ignored without a warning; out-of-range scores are reported by dimension
  with the values found and the range observed, so a range set too narrow
  (1-5 for a 1-7 format) is easy to spot; the Flag column uses short words
  (range, rare, floor, ceiling, constant, empty) explained in the footnote;
  the applied interpretation says what the integrity findings mean instead of
  repeating them; and the reproducibility record no longer repeats the
  heading of the R code.
* Interface fit: the name of a dimension no longer runs under its remove
  button, the boxes of the attention checks and of the own range keep a
  small fixed width so nothing is cut at the right edge, and the longest
  option labels are shorter (Archie's test, 2026-12-14).
* The valid score range is set once in Data (1-5 by default) and applies to
  every dimension; a dimension with another response format writes its own
  range under its name (for example 1-8 or 0 to 10), so its valid answers
  are not counted as out of range (Archie, 2026-12-14). A range that cannot
  be read, or whose minimum is not below its maximum, is rejected with a
  message.
* Integrity block (phase 2), computed on the raw answers of every declared
  item. *Integrity by item*: missing answers (empty cells, missing-value
  codes, out-of-range scores and text), out-of-range, non-integer and
  missing-code counts, SD, modal category, rare categories (unused ones
  included) and floor and ceiling percentages (Terwee et al., 2007), with a
  flag column. *Missing items per respondent*: four bands around the
  threshold (20 % by default), with the flagged rows in a footnote.
  *Duplicated IDs and identical rows*: repeated respondent IDs and groups of
  rows with the same answer to every item. *Items without variability*:
  shown only when one exists. The summary adds the overall % of missing
  answers; the key findings, the applied interpretation, "About your
  choices" and the reproducibility code cover the block. Items stored as
  factors are read through their labels; an item that holds only text is
  rejected with a message (Category A), and scattered text cells are counted
  as missing with a warning.
* New analysis *DataQuality Lab › Screening › Data Quality Screening*
  (`dqscreen`), installable as a .jmo. This first step lays out the whole
  interface of version 1: dimensions (subscales) declared as named groups of
  items (a unidimensional instrument declares just one), negatively worded
  items (as in MokkenLab, the items listed are reversed; with none listed,
  every item is treated as positively worded), respondent ID, attention
  checks with their correct answers (a list that starts with one empty row,
  as jmv's CFA starts with one factor), completion time, the common score
  range, the codes for missing values, and the boxes Report Content, Data,
  Integrity, Response Quality, Person Fit (off by default, because its
  simulated cut-offs are the slow part), Decision, Plots and Plot Settings.
  For now the analysis checks the declaration of dimensions (an item in two
  dimensions, a reversed item outside every dimension, a dimension whose score range is empty
  and unreadable codes are rejected with a message that says how to fix
  them), warns about dimensions too short for even-odd consistency or person
  fit, and shows the analysis summary, the choices explained, the key
  findings and the reproducibility record. The tables of the screening
  blocks stay hidden until their phase is built.
* The report opens with one line under the title (what the analysis does,
  that atypical does not mean invalid, and that no case is deleted). The
  fixed teaching text (what each block does, how to read each table,
  assumptions, options and thresholds) lives in jamovi's help panel
  (`jamovi/docs/dqscreen.md`, jamovi 29) and in `docs/ayuda/` in Spanish and
  English; the report keeps only the text that depends on the data, as
  jamovi `Text` results. The option "How to read each table" is gone.
* The .jmo now carries the ribbon icon and the help documents: jmvtools does
  not copy `jamovi/icons/` or `jamovi/docs/`, so `build-jmo.yml` adds them.
  `minApp` is 28.14.0 (Text results need jamovi 28.11 or later).
* Spanish translation of the interface and of the report text written so
  far, following jamovi's language.
* Logo (magnifying glass) in light and dark versions,
  and the ribbon icon of the *DataQuality Lab* menu in
  `jamovi/icons/dataqualitylab.svg`, in the visual system of the Lab suite.

## Internal changes

* Skeleton of the module, prepared with the jamovi compiler: DESCRIPTION
  (Imports: jmvcore, R6, rlang, careless, mirt, ggplot2; Suggests:
  testthat, withr). PerFit is not a dependency: jmvtools bundles every
  non-jamovi package of DESCRIPTION into the .jmo, so the validation against
  PerFit (phase 4) will install it only in CI, `jamovi/0000.yaml`, `dqscreen.a/u/r.yaml`, the
  generated `R/dqscreen.h.R` and `R/00jmv.R`, `jamovi/00refs.yaml` with
  every source of the specification, and the i18n catalog
  (`jamovi/i18n/catalog.pot`, `es.po`, `inst/i18n/es.json`).
* `R/integrity-helpers.R`: `.dq_integrity()` and its formatters, pure
  functions without jmvcore, with tests on pathological inputs
  (`tests/testthat/test-integrity-helpers.R`).
* `R/shared-helpers.R` with the `.dq_` plumbing ported from MokkenLab 1.0.5
  (translation, markdown for Text results, rows, capture, cache, plot settings, reproducibility
  record), `R/texts.R` and `R/scale-helpers.R` (declaration of scales and
  codes, without jmvcore).
* Continuous integration: `jamovi-check.yml` (jmvtools::check() and the
  edge-case test suite) and `build-jmo.yml` (the .jmo for Windows, by hand
  from the Actions tab), with `.github/scripts/run-tests.R`; first tests of
  the scale helpers and smoke tests of the analysis.
* Governance documents adopted from MokkenLab 1.0.5, keeping every rule that
  came out of jamovi's official review of AssumptionsLab:
  ARCHITECTURE.md, DEVELOPER_GUIDE.md, CODE_STYLE.md and CONTRIBUTING.md.
  The domain sections (ARCHITECTURE.md §6, 10, 11, 14 and 16;
  DEVELOPER_GUIDE.md §8, 10, 17 and 18) are rewritten for data-quality
  screening from the version 1 technical specification. Helper prefix:
  `.dq_`.
* README brought in line with the module as built: "dimensions" instead of
  "scales", the fixed text in jamovi's help panel, the development .jmo
  (jamovi 28.14 or later, icon and help documents included) and the status
  of each phase.
* README, CITATION.cff, .zenodo.json, inst/CITATION and docs/Bibliography.md
  (APA 7th edition list of every source cited by the specification).
