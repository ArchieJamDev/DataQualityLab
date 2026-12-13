# DataQualityLab 0.1.0 (development, DOI pending until the first release)

First steps of the module. Nothing is released yet; the analysis itself is
built in the order listed in DEVELOPER_GUIDE.md §18, one pull request per
step.

## Changes visible to users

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
  dimensions, a reversed item outside every dimension, an empty score range
  and unreadable codes are rejected with a message that says how to fix
  them), warns about dimensions too short for even-odd consistency or person
  fit, and shows the analysis summary, the choices explained, the key
  findings and the reproducibility record. The tables of the screening
  blocks stay hidden until their phase is built.
* Without dimensions declared, the analysis opens with *What DataQualityLab
  does*: the four blocks, the review priority, and how to begin.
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
* `R/shared-helpers.R` with the `.dq_` plumbing ported from MokkenLab 1.0.5
  (translation, HTML, rows, capture, cache, plot settings, reproducibility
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
* README, CITATION.cff, .zenodo.json, inst/CITATION and docs/Bibliography.md
  (APA 7th edition list of every source cited by the specification).
