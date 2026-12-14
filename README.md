<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/logo/dataqualitylab-logo-dark.svg">
    <img src="docs/logo/dataqualitylab-logo.svg" alt="DataQualityLab" width="560">
  </picture>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-GPLv3-blue.svg" alt="License: GPL v3"></a>
  <img src="https://img.shields.io/badge/status-in%20development-E6AC40" alt="Status: in development">
  <img src="https://img.shields.io/badge/careless-%E2%89%A5%201.2.2-E6AC40" alt="careless ≥ 1.2.2">
  <img src="https://img.shields.io/badge/mirt-CRAN-E6AC40" alt="mirt">
  <img src="https://img.shields.io/badge/jamovi-module-4A86E0" alt="jamovi module">
  <img src="https://komarev.com/ghpvc/?username=ArchieJamDev-DataQualityLab&label=views&color=lightgrey&style=flat" alt="Views">
</p>

> **A jamovi module for screening questionnaire data before analysis: is the
> data file sound, who answered without reading, whose answers do not fit their
> dimension, and which cases deserve a second look?**

DataQualityLab brings data-quality screening of questionnaire data, built on
the [careless](https://CRAN.R-project.org/package=careless) and
[mirt](https://CRAN.R-project.org/package=mirt) R packages, to
[jamovi](https://www.jamovi.org/), without writing a line of R. Like its
sibling modules [AssumptionsLab](https://github.com/ArchieJamDev/AssumptionsLab),
[FiabilityLab](https://github.com/ArchieJamDev/FiabilityLab),
[EGAnetLab](https://github.com/ArchieJamDev/EGAnetLab),
[MokkenLab](https://github.com/ArchieJamDev/MokkenLab),
[PLSsemLab](https://github.com/ArchieJamDev/PLSsemLab) and
[ItemSemanticLab](https://github.com/ArchieJamDev/ItemSemanticLab), it does
not stop at the numbers: jamovi's help panel explains every option and how
to read every table, and every result comes with a plain-language
interpretation of these data, the evidence behind it and the next step to
take.

**DataQualityLab flags cases; it never deletes, imputes or recodes them.**

> **Status:** in development. This README describes version 1 as specified;
> the [roadmap](#roadmap) shows what is already built.

---

## Contents

- [Why DataQualityLab?](#why-dataqualitylab)
- [Screenshots](#screenshots)
- [Analyses](#analyses)
- [Indices and Sources](#indices-and-sources)
- [Graphics](#graphics)
- [Supported Data](#supported-data)
- [Methodological Philosophy](#methodological-philosophy)
- [Installation](#installation)
- [Example Datasets](#example-datasets)
- [Validation and Testing](#validation-and-testing)
- [For Developers](#for-developers)
- [Roadmap](#roadmap)
- [Citation](#citation)
- [License & Author](#license--author)
- [Resumen en español](#resumen-en-español)

---

## Why DataQualityLab?

Every questionnaire study contains some respondents who answered without
reading the items, some rows that were entered twice and some codes that
mean "missing" but look like scores. Left in the data, they bias means,
weaken correlations and can create or hide factors (Meade & Craig, 2012;
Curran, 2016). Removing them is just as risky when the rule is arbitrary:
an unusual but honest respondent is not a careless one.

The R ecosystem has the tools (careless for careless-responding indices,
mirt and PerFit for person fit), but each index has its own assumptions,
thresholds and pitfalls, and no single index is trustworthy on its own.
DataQualityLab puts them together in jamovi's point-and-click interface:

- **Convergence, not a single rule.** Indices are grouped into families
  (integrity, invariance, inconsistency, atypicality, person fit, attention,
  time). A respondent's review priority depends on how many families flag
  them: none, low, medium or high. One rule alone never yields high priority.
- **Within the construct.** Consistency, person fit and Mahalanobis distance
  are computed within each dimension (subscale) you declare, never on the
  whole mixed questionnaire, with reversed items recoded first.
- **Flag, explain, save.** Each index, its flag, the number of signals and
  the priority are saved as new columns, including a ready-to-use
  *Proposed filter*. You decide whether to apply it, and the guide shows how
  to compare results with and without it.
- **Guidance where it belongs.** The report keeps only what depends on your
  data: a one-line introduction, the key findings, the thresholds you chose
  and why, the warnings that apply, an interpretation and a method paragraph
  ready to adapt, in English or Spanish, following jamovi's own language
  setting. How to read each table, the assumptions and every option are in
  jamovi's help panel (jamovi 29), with a Spanish version in
  [docs/ayuda](docs/ayuda/ayuda-es.md).
- **Native citations and reproducible R code.** Every method-backed table
  cites its source in jamovi's numbered reference format, and the analysis
  ends with the equivalent R code.

---

## Screenshots

Screenshots will be added in `docs/screenshots/` with the first release.

---

## Analyses

Version 1 is a single analysis, **Data Quality Screening**, in the
**DataQuality Lab** menu, because convergence needs every index computed on
the same declaration of dimensions. It is organised in five blocks.

### 1. Integrity

| Block | Question it answers | Status |
|---|---|---|
| **Missing data** | How many values are missing per item and per respondent? | 🚧 Phase 2 ([PR 6](https://github.com/ArchieJamDev/DataQualityLab/pull/6)) |
| **Range and codes** | Are there out-of-range or non-integer scores, or suspicious codes (-99, 999…) that mean missing? | 🚧 Phase 2 ([PR 6](https://github.com/ArchieJamDev/DataQualityLab/pull/6)) |
| **Duplicates** | Are there duplicate IDs or identical rows? | 🚧 Phase 2 ([PR 6](https://github.com/ArchieJamDev/DataQualityLab/pull/6)) |
| **Item distributions** | Which items have no variance, rare categories, or floor and ceiling effects? | 🚧 Phase 2 ([PR 6](https://github.com/ArchieJamDev/DataQualityLab/pull/6)) |

### 2. Response quality (careless responding)

| Block | Question it answers | Status |
|---|---|---|
| **Invariance** | Who gave the same answer over long runs (longstring) or barely varied (IRV)? | 🔜 v1 |
| **Inconsistency** | Whose answers disagree between halves of the same dimension (even-odd), or between items that should agree (psychometric synonyms and antonyms)? | 🔜 v1 |
| **Atypicality** | Whose response pattern lies far from the rest (Mahalanobis D²)? | 🔜 v1 |
| **Attention and time** | Who failed an attention item, or answered faster than reading allows? | 🔜 v1 |

### 3. Person fit

| Block | Question it answers | Status |
|---|---|---|
| **Polytomous person fit** | Whose pattern of item scores is improbable given how the rest of the sample answered the dimension (Gp normalized, U3p, lzp), with cut-offs simulated from fitting patterns? | 🔜 v1 |

### 4. Convergence

| Block | Question it answers | Status |
|---|---|---|
| **Review priority** | How many families flag each respondent, and what review priority follows? | 🔜 v1 |
| **Overlap between rules** | Which rules flag the same people, and which combinations are most frequent? | 🔜 v1 |

### 5. Outputs

| Block | Question it answers | Status |
|---|---|---|
| **Saved columns** | Priority, number of signals, proposed filter, rules triggered and every index, ready to use as jamovi columns and filters | 🔜 v1 |
| **R code, guides and method paragraph** | How do I reproduce, understand and report the screening? | 🔜 v1 |

---

## Indices and Sources

| Family | Index | Default flag | Computed with | Source |
|---|---|---|---|---|
| Integrity | Missing values per person | > 20 % | Module code | Operational criterion |
| Integrity | Duplicate ID or row | Any duplicate | Module code | Logical criterion |
| Integrity (item) | Floor or ceiling | > 15 % at the extreme | Module code | Terwee et al. (2007) |
| Integrity (item) | Rare category | < 5 % of responses | Module code | Operational criterion |
| Invariance | Longstring | ≥ half the items of the dimension | `careless::longstring` | Curran (2016) |
| Invariance | Low IRV | IRV = 0 in a dimension of ≥ 6 items | `careless::irv` | Dunn et al. (2018) |
| Inconsistency | Even-odd consistency | < 0.30 | `careless::evenodd` | Johnson (2005); Curran (2016) |
| Inconsistency | Psychometric synonyms | < 0 (pairs with r ≥ 0.60) | `careless::psychsyn` | Meade & Craig (2012) |
| Inconsistency | Psychometric antonyms | > 0 (pairs with r ≤ −0.60) | `careless::psychant` | Meade & Craig (2012) |
| Atypicality | Mahalanobis D² | p < .001 against χ² | `careless::mahad` | Tabachnick & Fidell (2019) |
| Atypicality | High IRV (optional, off) | z > 2.5 | `careless::irv` | Marjanovic et al. (2015) |
| Person fit | Gp normalized, U3p | Upper tail, simulated cut-off, α = .05 | Module code, validated against PerFit | Emons (2008); Tendeiro et al. (2016) |
| Person fit | lzp | Lower tail, simulated cut-off, α = .05 (fixed alternative < −1.645) | `mirt::personfit` | Drasgow et al. (1985) |
| Attention | Attention items | ≥ 1 failure | Module code | Meade & Craig (2012) |
| Time | Total time | < 2 s per item | Module code | Huang et al. (2012) |

Every threshold can be changed, and every threshold applied is printed in the
table footnote and in the method paragraph. Gp normalized and U3p are
computed with the module's own code rather than PerFit, to avoid shipping
PerFit's dependencies; the tests compare them with PerFit
([ARCHITECTURE.md §16](ARCHITECTURE.md)).

---

## Graphics

Four kinds of plot, all in ggplot so they follow jamovi's theme and survive
export: a histogram for each index with the threshold line and the flagged
zone shaded, a Q-Q plot of Mahalanobis D² against χ² with flagged cases
marked, the number of respondents by number of signal families coloured by
review priority, and a heat map of the overlap between rules.

Every plot responds to one shared **Plot settings** box: width and height (or
automatic), point size, line width, legend position, x-axis label angle and
value labels. Colours follow the theme and palette chosen in jamovi's own
settings, so every module's plots match.

---

## Supported Data

DataQualityLab screens **questionnaire items answered by the same
respondents**, grouped into one or more named dimensions (subscales; a
unidimensional instrument declares just one):

| Item type | Examples |
|---|---|
| **Polytomous ordinal** | Likert items, rating scales; one valid score range for every dimension, and an own range only for a dimension that uses another format (1-8, 0-10...) |
| **Optional extras** | A respondent ID, attention-check items with their correct answer, total response time in seconds |

Negatively worded items are declared once and recoded inside the analysis
for the consistency and fit indices (with none declared, every item is
treated as positively worded); longstring reads the raw responses, as
the respondent saw them. Missing values are counted and reported, never
imputed. Short dimensions are handled explicitly: fewer than 4 items leave a
dimension out of even-odd consistency and fewer than 6 out of person fit, with a
warning.

---

## Methodological Philosophy

1. **Flag, don't exclude.** The module marks, explains and saves; the
   decision to keep or exclude a case is always the researcher's.
2. **Convergence over a single index.** Atypical does not mean invalid. A
   case earns high priority only when three or more independent families of
   evidence agree.
3. **Within the construct.** Indices are computed within each declared
   dimension, with reversed items recoded first.
4. **Explain, then report.** Fixed explanations in jamovi's help panel,
   interpretations of your data in the report, in the language jamovi is
   set to, and a method paragraph that leaves the
   final decision blank on purpose.
5. **Transparent failure.** When something cannot be computed, the output
   says what and why, instead of silently dropping it.

---

## Installation

DataQualityLab is in development and not yet in the jamovi Library. Once
released, it will be installed from jamovi's **Modules** (the **+** at the
right of the Analyses ribbon) › **jamovi library**.

### From source (any system)

To build the development version yourself:

```r
install.packages("jmvtools", repos = c("https://repo.jamovi.org", "https://cran.r-project.org"))
jmvtools::install()   # from the repository root, with jamovi installed
```

The **DataQuality Lab** menu then appears in jamovi's Analyses ribbon.

### Development build (Windows)

Every pull request that touches `build-jmo.yml`, and any run started by hand
from the **Actions** tab (*Build the jamovi module (.jmo)* › *Run workflow*),
attaches `DataQualityLab_<version>.jmo` to the run (built with jamovi 28.19
and R 4.6). Install it in jamovi 28.14 or later from **⋮** › **Modules** ›
**Install from file**. The workflow adds the ribbon icon and the help
documents to the .jmo, because jmvtools does not copy `jamovi/icons/` or
`jamovi/docs/`; the help panel itself appears from jamovi 29.

---

## Example Datasets

Example datasets will ship in `data/` and appear in jamovi under **⋮** →
**Open** → **Data Library** → **DataQuality Lab**, rebuilt reproducibly by
`data-raw/prepare_dataset.R`. Their sources will be listed in
`data/README.md`.

---

## Validation and Testing

Planned for version 1, following the rest of the suite:

- `validation/` will check that every index equals the one returned by
  direct calls to careless and mirt for the same data, and that Gp
  normalized, U3p and their cut-offs agree with PerFit (tolerance 1e-8 for
  the statistics, ±5 % for the stochastic cut-offs). It will run in CI on
  every push.
- `tests/testthat/` exercises the analysis on pathological input
  (constant, empty and non-integer items, short dimensions, accented names,
  missing values, tiny samples) and runs in CI on every pull request; each
  phase adds the tests of its block, and the plot settings arrive with
  phase 6.
- The analysis ends with a **reproducibility record**: software versions,
  seeds and the equivalent R code, checked to reproduce the results in a
  clean R session.
- The simulated person-fit cut-offs are **cached** per data, dimension and seed,
  so cosmetic changes (plot size, labels, report text) do not recompute them.

---

## For Developers

```r
jmvtools::prepare()   # regenerate .h.R files from the YAML
jmvtools::install()   # build and install into jamovi
```

Read [ARCHITECTURE.md](ARCHITECTURE.md),
[DEVELOPER_GUIDE.md](DEVELOPER_GUIDE.md), [CODE_STYLE.md](CODE_STYLE.md) and
[CONTRIBUTING.md](CONTRIBUTING.md) before contributing. The complete
reference list is in [docs/Bibliography.md](docs/Bibliography.md).

---

## Roadmap

The phases follow the [development plan](https://claude.ai/artifact/8Kt5FgbgBPEK7fV6Q8rb4S),
one pull request per phase.

| Phase | Content | Status |
|---|---|---|
| — | Technical specification, logo, ribbon icon and governance documents adopted from MokkenLab | ✅ Done |
| 0 | Open decisions of the specification (general score range with an own range per dimension when it differs, since 2026-12-14, own Gp and U3p with mirt for lzp, person fit off by default, convergence by family, `keepOV` contract, one analysis) | ✅ Decided |
| 1 | Skeleton: installable module with the whole interface, Category A checks of the declaration of dimensions, one-line introduction with the fixed text in the help panel, Spanish catalog, CI | 🚧 In review ([PR 5](https://github.com/ArchieJamDev/DataQualityLab/pull/5)) |
| 2 | Integrity block: missing answers by item and respondent, out-of-range, non-integer and code values, duplicates, zero variance, rare categories, floor and ceiling, with tests | 🚧 In review ([PR 6](https://github.com/ArchieJamDev/DataQualityLab/pull/6), stacked on PR 5) |
| 3 | Response-quality block (careless wrappers) | 🔜 Planned |
| 4 | Person fit: Gp normalized, U3p, lzp and simulated cut-offs, validated against PerFit | 🔜 Planned |
| 5 | Convergence and saved columns | 🔜 Planned |
| 6 | Plots | 🔜 Planned |
| 7 | Teaching and reproducibility: help-panel documents in English and Spanish, method paragraph, R code, `validation/` | 🔜 Planned |
| 8 | Release 1.0.0: example data, screenshots, .jmo for three systems, Zenodo, jamovi Library | 🔜 Planned |

Later versions: missing-data mechanisms, response time as a full family,
dichotomous person fit (lz, lz*, Ht, U3, ZU3, G normalized), full
combination profiles and report export.

---

## Citation

If you use DataQualityLab in your research, please cite the module and the
packages it relies on. The Zenodo DOI is pending: it will be assigned with
the first release, and every release after it will be archived in Zenodo.

> Chacón Chacón, A. D. L. (2026). *DataQualityLab: A jamovi module for
> screening questionnaire data quality* [Computer software].
> https://github.com/ArchieJamDev/DataQualityLab

> Yentes, R. D., & Wilhelm, F. (2023). *careless: Procedures for computing
> indices of careless responding* (Version 1.2.2) [R package].
> https://CRAN.R-project.org/package=careless

> Chalmers, R. P. (2012). mirt: A multidimensional item response theory
> package for the R environment. *Journal of Statistical Software, 48*(6),
> 1–29. https://doi.org/10.18637/jss.v048.i06

---

## License & Author

DataQualityLab is released under the [GNU General Public License v3.0](LICENSE).

**Arquímedes De León Chacón Chacón**: Psychologist · Data Scientist ·
Research Methodologist. Project Founder and Lead Developer.
Universidad Católica Andrés Bello (UCAB), Caracas, Venezuela.
[ORCID](https://orcid.org/0000-0002-7014-7513)

Copyright © 2026 Arquímedes De León Chacón Chacón

---

## Resumen en español

**DataQualityLab** es un módulo de jamovi, parte de la suite Lab, para cribar
la calidad de los datos de cuestionario antes del análisis, basado en los
paquetes de R careless y mirt. Revisa la integridad de la base (perdidos,
valores fuera de rango, códigos sospechosos, duplicados, ítems sin varianza,
categorías escasas, suelo y techo); detecta la respuesta descuidada
(longstring, IRV, consistencia par-impar, sinónimos y antónimos
psicométricos, distancia de Mahalanobis, ítems de atención y tiempo); evalúa
el ajuste persona politómico (Gp normalizado, U3p y lzp, con cortes por
simulación); y combina todas esas señales por familia en una prioridad de
revisión para cada respondiente: ninguna, baja, media o alta. Una sola regla
nunca produce prioridad alta.

Todo se calcula dentro de cada dimensión (subescala) declarada, con los ítems inversos ya
recodificados. El módulo marca, explica y guarda columnas (prioridad, número
de señales, filtro propuesto e índices); nunca borra, imputa ni recodifica
casos: la decisión es del investigador. El panel de ayuda de jamovi explica
cada opción y cómo leer cada tabla (versión en español en
[docs/ayuda](docs/ayuda/ayuda-es.md)); el informe conserva solo lo que
depende de sus datos: un resumen de hallazgos, sus elecciones, avisos,
interpretaciones, un párrafo de método y el código R equivalente, en español o inglés según el idioma
configurado en jamovi. *(En desarrollo.)*
