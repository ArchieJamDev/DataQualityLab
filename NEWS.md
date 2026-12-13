# DataQualityLab 0.1.0 (development, DOI pending until the first release)

First steps of the module. Nothing is released yet; the analysis itself is
built in the order listed in DEVELOPER_GUIDE.md §18, one pull request per
step.

## Changes visible to users

* Logo (magnifying glass) in light and dark versions,
  and the ribbon icon of the *DataQuality Lab* menu in
  `jamovi/icons/dataqualitylab.svg`, in the visual system of the Lab suite.

## Internal changes

* Governance documents adopted from MokkenLab 1.0.5, keeping every rule that
  came out of jamovi's official review of AssumptionsLab:
  ARCHITECTURE.md, DEVELOPER_GUIDE.md, CODE_STYLE.md and CONTRIBUTING.md.
  The domain sections (ARCHITECTURE.md §6, 10, 11, 14 and 16;
  DEVELOPER_GUIDE.md §8, 10, 17 and 18) are rewritten for data-quality
  screening from the version 1 technical specification. Helper prefix:
  `.dq_`.
* README, CITATION.cff, .zenodo.json, inst/CITATION and docs/Bibliography.md
  (APA 7th edition list of every source cited by the specification).
