# DataQualityLab Architecture

**Version:** 1.0 (2026-12-13: adopted from MokkenLab's ARCHITECTURE.md v1.0,
itself adopted from EGAnetLab's v1.0 and AssumptionsLab's v1.2, keeping every
architectural rule that came out of jamovi's official review of
AssumptionsLab; sections 6, 10, 11, 14 and 16 rewritten for questionnaire
data-quality screening: integrity, careless responding and person fit)  
**Project:** DataQualityLab  
**License:** GNU General Public License v3.0  
**Author:** Arquímedes De León Chacón Chacón

---

# Table of Contents

1. Introduction
2. Architectural Philosophy
3. High-Level Architecture
4. Directory Structure
5. Module Architecture
6. Data Flow
7. Analysis Lifecycle
8. Report Generation Architecture
9. Interpretation Engine
10. Graphical Architecture
11. Methodological Library
12. Internationalization
13. Documentation Architecture
14. Future Expansion
15. Design Principles

16. Careless-Responding and Person-Fit Architecture

---

# 1. Introduction

DataQualityLab has been designed as a modular scientific software platform
for screening questionnaire data before any psychometric or substantive
analysis: data integrity, careless (insufficient-effort) responding, person
fit, and the convergence of these signals into a review priority for each
respondent. It flags, explains and saves; it never deletes, imputes or
recodes a case.

The architecture prioritizes

• scientific rigor;

• modularity;

• maintainability;

• educational value;

• reproducibility.

Every component has a clearly defined responsibility.

-------------------------------------------------------------------------------

# Introducción

DataQualityLab ha sido diseñado como una plataforma modular para cribar los
datos de cuestionario antes de cualquier análisis psicométrico o sustantivo:
integridad de la base, respuesta descuidada (esfuerzo insuficiente), ajuste
persona y convergencia de esas señales en una prioridad de revisión para cada
respondiente. Marca, explica y guarda; nunca borra, imputa ni recodifica un
caso.

La arquitectura prioriza

• rigor científico;

• modularidad;

• mantenibilidad;

• valor educativo;

• reproducibilidad.

Cada componente posee una responsabilidad claramente definida.

-------------------------------------------------------------------------------

# 2. Architectural Philosophy

The architecture follows five fundamental principles.

### Separation of responsibilities

Each file performs one well-defined task.

### Progressive workflow

Every analysis follows the same logical sequence.

### Educational software

The software explains statistical decisions rather than merely producing
results.

### Scientific transparency

Every methodological decision can be identified inside the source code.

### Scalability

New analyses should integrate without modifying the existing architecture.

-------------------------------------------------------------------------------

# Filosofía arquitectónica

Cada nuevo módulo debe adaptarse a la arquitectura existente.

La arquitectura nunca debe adaptarse a un módulo específico.

-------------------------------------------------------------------------------

# 3. High-Level Architecture

```
                USER

                  │

                  ▼

        User Interface (.yaml)

                  │

                  ▼

        Analysis Engine (.R)

                  │

                  ▼

    Statistical Computations

                  │

                  ▼

      Diagnostic Evaluation

                  │

                  ▼

 Methodological Interpretation

                  │

                  ▼

        Report Generation

                  │

                  ▼

            Final Output
```

-------------------------------------------------------------------------------

# Arquitectura general

Toda información sigue un flujo unidireccional.

No existen ciclos innecesarios.

-------------------------------------------------------------------------------

# 4. Directory Structure

```
DataQualityLab/

│

├── R/

├── jamovi/

│   └── icons/

├── inst/

│   └── i18n/

├── data/

├── data-raw/

├── docs/

├── tests/

├── validation/

├── .github/

├── README.md

├── LICENSE

├── CODE_STYLE.md

├── CONTRIBUTING.md

├── DEVELOPER_GUIDE.md

├── ARCHITECTURE.md

├── NEWS.md

├── CITATION.cff

├── DESCRIPTION

└── NAMESPACE
```

-------------------------------------------------------------------------------

## Responsibilities

### R/

Implements every statistical algorithm. Computation lives in topic files
that do not depend on jmvcore, so they can be tested with testthat and
reused verbatim in the emitted R code: `integrity-helpers.R` (missing data,
range, duplicates, zero variance, rare categories, floor and ceiling),
`careless-helpers.R` (wrappers around careless), `personfit-helpers.R` (Gp,
U3p, lzp and their simulated cut-offs) and `convergence-helpers.R` (signal
families, review priority, overlap between rules). `R/shared-helpers.R`
holds every small function (`.dq_*()`) used by more than one file:
translation, HTML block builders, row-adding wrappers, number cleaning, plot
settings, scale preparation (declared scales, reversal, score range) and
error capture. A new duplicate belongs there, not copy-pasted into a second
file. See DEVELOPER_GUIDE.md §13.

### jamovi/

Defines analysis options and user interfaces. Also holds the ribbon icon,
`jamovi/icons/dataqualitylab.svg`, which `menuIcons:` in `0000.yaml` maps to the
*DataQuality Lab* menu group; it is the module's only icon route.

### inst/

Package-installed resources: translations (`inst/i18n/`) and the plain-text
`CITATION` file.

### data/ and data-raw/

`data/` ships the example datasets shown inside jamovi (registered under
`datasets:` in `jamovi/0000.yaml`); `data-raw/prepare_dataset.R` produces
them reproducibly. Their sources are listed in `data/README.md`.

### docs/

Contains project documentation.

### tests/

Stores validation procedures: `tests/testthat/` for unit and integration
tests, `validation/` for numerical equivalence against direct calls to
careless, mirt and PerFit, with its results CSV.

-------------------------------------------------------------------------------

# 5. Module Architecture

Every analysis consists of four primary components.

```
analysis.a.yaml

↓

analysis.u.yaml

↓

analysis.r.yaml

↓

analysis.b.R
```

-------------------------------------------------------------------------------

## analysis.a.yaml

Defines

• options

• variables

• controls

• defaults

-------------------------------------------------------------------------------

## analysis.u.yaml

Defines

• layout

• groups

• visibility

• interface organization

-------------------------------------------------------------------------------

## analysis.r.yaml

Defines

• result tables

• images

• HTML outputs

• textual reports

-------------------------------------------------------------------------------

## analysis.b.R

Implements

• validation

• computations

• diagnostics

• graphics

• interpretations

• reporting

-------------------------------------------------------------------------------

# 6. Data Flow

```
Scale declaration (named scales, each a group of items in questionnaire
order; a general valid score range and an own range for a dimension that
differs; negatively worded items)

↓

Input Validation (Category A: at least one scale with items, a declared
score range below its maximum in every dimension, no reversed item outside
every scale; Category B warnings: scales too
short for even-odd consistency or person fit)

↓

Integrity block on the raw data (missing values by item and person,
out-of-range and non-integer scores, suspicious codes treated as NA,
duplicate IDs and rows, zero variance, rare categories, floor and ceiling)

↓

Reversal of negatively worded items (declared min + max - score). Longstring
reads the raw responses, as the respondent saw them; every consistency and
fit index reads the reversed ones

↓

Careless-responding block within each declared scale (longstring, IRV,
even-odd, psychometric synonyms and antonyms, Mahalanobis D², attention
items, optional response time), careless calls wrapped in .dq_capture()

↓

Person-fit block within each scale (Gp normalized and U3p with the module's
own code, lzp from one graded response model per scale fitted with mirt;
cut-offs simulated from model-fitting patterns), cached per scale and seed

↓

Convergence: each family counts at most one signal; 0/1/2/≥3 families ->
None/Low/Medium/High review priority

↓

Tables, saved columns (DQ priority, signals, proposed filter, indices),
plots (state = what is drawn only)

↓

Interpretation Engine (four questions), key findings, method paragraph and
reproducibility record

↓

Output
```

-------------------------------------------------------------------------------

# Flujo de datos

Cada etapa depende únicamente de la anterior.

No deben existir cálculos redundantes: cada índice se calcula una sola vez
por ejecución y por escala, y se reutiliza para tablas, columnas guardadas,
gráficos, convergencia e interpretación. El modelo de respuesta graduada de
cada escala se estima una sola vez y sirve tanto para lzp como para simular
los cortes. Todo se calcula dentro de la escala declarada, nunca sobre la
matriz completa mezclada, y ninguna etapa elimina filas: los casos marcados
siguen en los datos y en las tablas.

-------------------------------------------------------------------------------

# 7. Analysis Lifecycle

Every module should follow exactly the same lifecycle.

```
Initialization

↓

Validation

↓

Preparation

↓

Analysis

↓

Diagnostics

↓

Interpretation

↓

Recommendations

↓

Report

↓

Finish
```

This workflow must remain consistent throughout the project.

-------------------------------------------------------------------------------

# Ciclo de vida del análisis

La experiencia del usuario debe ser idéntica en todos los módulos.

-------------------------------------------------------------------------------

# 8. Report Generation Architecture

Reports are generated after every statistical computation has been completed.

The report is composed of

Introduction

↓

Descriptive Statistics

↓

Assumption Diagnostics

↓

Interpretation

↓

Recommendations

↓

References

Each section should be generated independently.

A report is only ever fully blocked (`jmvcore::reject()`) by a condition
that prevents the whole analysis from running. A single failed diagnostic
test never blocks the report — its row always renders, tiered "Not
computable" with a specific footnote. See CODE_STYLE.md §19.1.

-------------------------------------------------------------------------------

# Arquitectura del informe

La generación del informe nunca debe mezclarse con los cálculos estadísticos.

Un informe solo queda completamente bloqueado (`jmvcore::reject()`) por
una condición que impide ejecutar todo el análisis. Una única prueba
diagnóstica fallida nunca bloquea el informe — su fila siempre se
renderiza, como "No computable" con una nota al pie específica. Ver
CODE_STYLE.md §19.1.

-------------------------------------------------------------------------------

# 9. Interpretation Engine

The interpretation engine represents one of the most important components of
DataQualityLab.

Its objective is to transform statistical outputs into methodological
recommendations.

```
Statistical Results

↓

Methodological Rules

↓

Interpretation Templates

↓

Educational Explanation

↓

Recommendations
```

The engine should never merely reproduce numerical values.

-------------------------------------------------------------------------------

# Motor de interpretación

Toda interpretación debe responder

¿Qué ocurrió?

¿Por qué?

¿Qué significa?

¿Qué debe hacer ahora el investigador?

-------------------------------------------------------------------------------

# 10. Graphical Architecture

Graphs are organized according to methodological purpose.

```
Indices (one histogram per index, threshold line, flagged zone shaded)

↓

Atypicality (Q-Q plot of Mahalanobis D² against χ², flagged cases marked)

↓

Convergence (persons by number of signal families, coloured by priority;
heat map of the overlap between rules)
```

Every plot is a ggplot built on `+ ggtheme`, so it follows jamovi's
Theme/Palette and survives export (render functions read only `image$state`,
which holds only what is drawn: the index values, the threshold and the
flags, never the raw data frame). The threshold drawn is always the one
applied in the tables, read from the same object, so a plot can never
disagree with the flags it illustrates.

Every plot reads one shared set of plot settings through `.dq_plot_style()`,
`.dq_plot_theme()` and `.dq_set_size()`: width and height (or automatic),
point size, line width, legend position, x-axis label angle and value
labels. Colours come from jamovi's own palette through `.dq_global_palette()`
(`jmvcore::colorPalette()`), so plots match every other module; there is no
module palette option. The three priority levels use consecutive palette
colours, never a red/green pair.

-------------------------------------------------------------------------------

# Arquitectura gráfica

Los gráficos constituyen herramientas metodológicas.

No elementos decorativos.

Un histograma por índice con el umbral y la zona marcada, un Q-Q de la
distancia de Mahalanobis frente a χ², las barras de personas por número de
familias de señales coloreadas por prioridad y un mapa de calor del solape
entre reglas. Todos son ggplot sobre `+ ggtheme`, leen solo `image$state` y
dibujan el mismo umbral que aplican las tablas, así que un gráfico nunca
contradice las marcas que ilustra.

Todos los gráficos leen un mismo conjunto de ajustes mediante
`.dq_plot_style()`, `.dq_plot_theme()` y `.dq_set_size()`: ancho y alto (o
automático), tamaño de punto, grosor de línea, leyenda, ángulo del eje X y
etiquetas de valor. Los colores vienen de la paleta de jamovi mediante
`.dq_global_palette()` (`jmvcore::colorPalette()`); no hay opción de paleta
propia, y los tres niveles de prioridad nunca se distinguen solo con rojo y
verde.

-------------------------------------------------------------------------------

# 11. Methodological Library

Teaching is split by whether the text depends on the data (decision of
2026-12-13, following jamovi's help panel, jamovi/jamovi PR 1932, and the
review of ItemSemanticLab 1.0.4). Fixed text, the same for every dataset
("How to read" each table, foundations, "Before you start", the long
introduction), lives in the help panel: `jamovi/docs/index.md` and
`jamovi/docs/dqscreen.md` (English, shown by jamovi 29), mirrored in
`docs/ayuda/ayuda-es.md` and `docs/ayuda/ayuda-en.md`. The report keeps only
dynamic text, as `Text` results (jamovi >= 28.11, hence `minApp: 28.14.0`),
brief and switchable in the Report Content box: one line under the title,
the key findings, "About your choices" (the thresholds and decisions
currently selected), the warnings that apply to these data, the applied
interpretation that answers the four questions of §9, and the method
paragraph. One warning is always visible: atypical does not mean invalid,
and no single rule justifies excluding a case. All report text is in
`texts.R` (sections `key`, `choices`, `warnings` and one per analysis),
wrapped in `.()` and translated through jamovi's catalog (§12); the help
documents are translated by hand. The build workflow adds `jamovi/icons/`
and `jamovi/docs/` to the .jmo, because jmvtools does not copy them.

Every default threshold states its source: a published criterion where the
literature fixes one, or an operational criterion declared as such where it
does not. The thresholds are printed in each table's footnote and in the
method paragraph, whose final decision ("[keep / exclude]") is deliberately
left for the researcher to fill in.

Per-analysis citations use jamovi's native mechanism (`jamovi/00refs.yaml` +
`refs:` on each `Table`). The complete APA 7th edition reference list lives in
`docs/Bibliography.md`. There is no Bibliography analysis in the menu.

-------------------------------------------------------------------------------

# Biblioteca metodológica

La enseñanza vive dentro del análisis y no en un análisis de biblioteca
aparte: cada tabla va precedida de un bloque "Cómo leer" (opción de la caja
Contenido del informe, desactivada por defecto para que la salida sea
compacta) que dice qué mide el índice, cómo funciona, qué valores esperar y
la lectura errónea más común; un bloque "Acerca de sus elecciones" explica
cada umbral y decisión seleccionados y cuándo conviene otra; y la
interpretación responde las cuatro preguntas de §9. Un bloque de avisos
metodológicos, visible solo cuando aplica, encabeza la salida, y un aviso se
muestra siempre: atípico no significa inválido, y ninguna regla sola
justifica excluir un caso. Todo es texto de `texts.R`, envuelto en `.()` y
traducido con el catálogo de jamovi (§12).

Cada umbral por defecto declara su fuente: un criterio publicado cuando la
literatura lo fija, o un criterio operativo declarado como tal cuando no. Los
umbrales se imprimen en la nota de cada tabla y en el párrafo de método, cuya
decisión final ("[mantener / excluir]") se deja a propósito en manos del
investigador.

Las citas por análisis usan el mecanismo nativo de jamovi
(`jamovi/00refs.yaml` + `refs:` en cada `Table`). La lista completa en APA 7.ª
edición vive en `docs/Bibliography.md`.

-------------------------------------------------------------------------------

# 12. Internationalization

DataQualityLab follows a bilingual philosophy, implemented as two separate
mechanisms that must not be confused with one another.

```
Source code                    Interface and report
comments                       (jamovi i18n)

English, then a Spanish        Follows jamovi's own language setting.
"# ES:" block below            jamovi/i18n/catalog.pot + es.po hold:
(CODE_STYLE.md)                 - every title/description/label in
                                  .a.yaml/.u.yaml/.r.yaml/0000.yaml,
                                  extracted with no markup;
                                - every .("...") string in R/*.R
                                  (texts.R, *.b.R, shared-helpers.R).
                               inst/i18n/es.json is built from es.po.
```

Both the interface and the report use jamovi's own catalog, not a custom
reimplementation. The compiler extracts the yaml strings and every `.()`
literal in the R sources; `jmvtools::i18nUpdate("es")` re-syncs `es.po` as
strings change, and `jmvtools::prepare()` writes `inst/i18n/es.json`. Because
gettext's model is one source string to one translation, every source string
is written in English; when one English word needs two Spanish translations,
it carries a context (`.("Wald-based [inline]")`).

Report text lives in `R/texts.R` as `.dq_text_table(.)`, a function of the
translator, so every entry is a `.()` literal the compiler can see. Each run
builds it once with `.dq_lang(options)` and reads it with `.dq_text(lang,
section, key)`.

`.()` does not freeze. `jmvcore::Options$translate()` creates its translator
for each `Options` object, from the language jamovi sends with each run, and
`createTranslator()` caches one translator per package and language. A change
of jamovi's language therefore reaches the next run without a restart.
`tests/testthat/test-dqscreen.R` runs the same analysis in Spanish, English
and Spanish again in one process. MokkenLab learned this the hard way: an
earlier version kept a per-analysis `reportLang` option on the false belief
that `.()` froze at load time, and removed it in its 1.0.0. DataQualityLab
never had one.

A future language needs only one more `.po` file.

The module has no language option of its own: to read the results in
another language, the user changes jamovi's language in its settings.

-------------------------------------------------------------------------------

# Internacionalización

La arquitectura de DataQualityLab sigue una filosofía bilingüe, implementada como
dos mecanismos separados que no deben confundirse entre sí.

```
Comentarios de                 Interfaz e informe
código fuente                  (i18n de jamovi)

Inglés, seguido de un          Sigue el ajuste de idioma de jamovi.
bloque "# ES:" en español      jamovi/i18n/catalog.pot + es.po guardan:
(CODE_STYLE.md)                 - cada title/description/label de
                                  .a.yaml/.u.yaml/.r.yaml/0000.yaml,
                                  extraídos sin ninguna marca;
                                - cada string .("...") de R/*.R
                                  (texts.R, *.b.R, shared-helpers.R).
                               inst/i18n/es.json se genera desde es.po.
```

La interfaz y el informe usan el catálogo propio de jamovi, no una
reimplementación. El compilador extrae los strings del yaml y cada literal
`.()` de los fuentes R; `jmvtools::i18nUpdate("es")` resincroniza `es.po`
cuando cambian los strings, y `jmvtools::prepare()` escribe
`inst/i18n/es.json`. Como el modelo de gettext es un string fuente por cada
traducción, todo string fuente se escribe en inglés; cuando una palabra
inglesa necesita dos traducciones, lleva un contexto
(`.("Wald-based [inline]")`).

El texto del informe vive en `R/texts.R` como `.dq_text_table(.)`, una
función del traductor, así que cada entrada es un literal `.()` visible para
el compilador. Cada ejecución lo construye una vez con `.dq_lang(options)` y
lo lee con `.dq_text(lang, section, key)`.

`.()` no se congela. `jmvcore::Options$translate()` crea su traductor para
cada objeto `Options`, con el idioma que jamovi envía en cada ejecución, y
`createTranslator()` guarda un traductor por paquete e idioma. Un cambio del
idioma de jamovi llega a la siguiente ejecución sin reiniciar.
`tests/testthat/test-dqscreen.R` ejecuta el mismo análisis en español,
inglés y de nuevo español en un solo proceso. MokkenLab tuvo una opción
`reportLang` por análisis, basada en la creencia errónea de que `.()` se
congelaba al cargar, y la quitó en su versión 1.0.0. DataQualityLab nunca la
tuvo.

Un idioma futuro solo necesita un archivo `.po` más.

El módulo no tiene opción de idioma propia: para leer los resultados en otro
idioma, el usuario cambia el idioma de jamovi en sus preferencias.

-------------------------------------------------------------------------------

# 13. Documentation Architecture

Documentation exists at four levels.

```
Repository

↓

Module

↓

Source File

↓

Function
```

Each level should answer progressively more detailed questions.

Repository

What is DataQualityLab?

Module

What analysis is implemented?

Source File

How is the analysis organized?

Function

How is each task performed?

-------------------------------------------------------------------------------

# Arquitectura documental

La documentación constituye un componente de la arquitectura.

No un elemento accesorio.

-------------------------------------------------------------------------------

# 14. Future Expansion

Version 1 publishes a single analysis, Data Quality Screening (`dqscreen`),
because convergence needs every index computed on the same declaration of
scales. Its blocks map to packages and functions as follows:

| Block | Source |
| --- | --- |
| Integrity | Module code (`integrity-helpers.R`) |
| Careless responding | careless: `longstring(avg = TRUE)`, `irv`, `evenodd(diag = TRUE)`, `psychsyn`, `psychant`, `psychsyn_critval`, `mahad` |
| Person fit (polytomous) | Module code for Gp normalized and U3p (Emons, 2008); mirt: `mirt(itemtype = "graded")`, `fscores`, `personfit` (Zh = lzp), `simdata` for the simulated cut-offs |
| Convergence | Module code (`convergence-helpers.R`) |
| Validation only | PerFit (`Gnormed.poly`, `U3poly`, `lzpoly`, `cutoff`), in Suggests |

Planned for later versions, each without structural changes: missing-data
mechanisms (MCAR/MAR), response time as a full family, dichotomous person
fit (lz, lz*, Ht, U3, ZU3, G normalized; lz* is where importing PerFit pays
off), full UpSet-style combination profiles, and export of the report to a
document. The contract with the rest of the suite (FiabilityLab, MokkenLab
and PLSsemLab reading the saved proposed-filter column) needs a small change
in each of those modules and is outside DataQualityLab's version 1.

Deliberately out of scope: influence on a fitted model (AssumptionsLab),
reliability (FiabilityLab), item semantics (ItemSemanticLab) and imputation.

-------------------------------------------------------------------------------

# Expansión futura

La versión 1 publica un único análisis, Cribado de calidad de datos
(`dqscreen`), porque la convergencia necesita todos los índices calculados
sobre la misma declaración de escalas (tabla de arriba). Quedan para
versiones posteriores, sin cambios estructurales: mecanismos de perdidos,
tiempo de respuesta como familia completa, ajuste persona dicotómico,
perfiles de combinaciones tipo UpSet y exportación del informe. Fuera de
alcance: influencia en un modelo (AssumptionsLab), fiabilidad (FiabilityLab),
semántica de ítems (ItemSemanticLab) e imputación.

-------------------------------------------------------------------------------

# 15. Design Principles

Every architectural decision should satisfy the following principles.

### Scientific

Algorithms should faithfully implement accepted statistical procedures.

### Educational

Users should understand every methodological decision.

### Modular

Components should remain independent whenever possible.

### Transparent

Every important decision should be documented.

### Maintainable

Future developers should understand the architecture without external guidance.

### Consistent

Every module should behave as part of the same software ecosystem.

### Reproducible

Analyses should produce reproducible results from identical data.

-------------------------------------------------------------------------------

# Principios de diseño

La arquitectura de DataQualityLab pretende equilibrar

ingeniería del software,

metodología estadística,

experiencia del usuario

y

valor educativo.

Estos principios deberán preservarse durante toda la evolución del proyecto.

-------------------------------------------------------------------------------

# 16. Careless-Responding and Person-Fit Architecture

Five conditions shape DataQualityLab.

**Flag, never exclude.** No stage removes, imputes or recodes a row. The
saved column *Proposed filter* (`keepOV`, 1 for priority None or Low) is a
proposal the user switches on as a jamovi filter; the guide explains how to
compare results with and without it as a sensitivity analysis.

**Within the construct.** Even-odd consistency, person fit and Mahalanobis
distance are computed within each declared scale (an `Array` of `Group`
option, as in jmv's confirmatory factor analysis), never on the whole mixed
matrix. Scales with fewer than 4 items are left out of even-odd consistency
and with fewer than 6 out of person fit, with a warning; with fewer than 3
scales even-odd consistency is not computed, because the correlation between
halves needs at least 3 pairs of scores per person.

**Convergence by family.** Signals are counted by family (integrity,
invariance, inconsistency, atypicality, person fit, attention, time), never
by index: longstring and low IRV measure the same thing, and Gp and U3p
correlate very highly, so counting them separately would inflate convergence
with redundant evidence. 0, 1, 2 and 3 or more families give the review
priorities None, Low, Medium and High; a single rule never yields High. The
case table still shows every index, so the user sees what triggered each
family.

**Own code for Gp and U3p.** Gp normalized and U3p need no IRT model: they
order the item steps by their sample popularity and count weighted
inversions. They are computed with the module's own vectorized code instead
of PerFit, whose dependencies (ltm, fda, Hmisc, irtoys) would have to ship in
the .jmo for three systems, and which requires equal numbers of categories
scored 0 to Ncat - 1. lzp is mirt's `personfit()` Zh on the one graded
response model fitted per scale. Cut-offs follow the logic of
`PerFit::cutoff()` (1000 replications, α = .05, bootstrap of the quantile,
cut-off = median) with parametric (`mirt::simdata`) or nonparametric
simulation. Person fit is computed only for patterns complete within the
scale; the rest are shown as "Not evaluable". The tests compare the
statistics with PerFit at a tolerance of 1e-8 and the stochastic cut-offs
within ±5 %.

**Computation time and reproducibility.** The simulated cut-offs (1000
replications × scales) are the slow part. jamovi re-runs `.run()` on every
option change, so they go through `.dq_cached_capture()`: results are kept in
a hidden `cacheStore` element, keyed by a hash of the data and of every
argument, capped at 8 entries and 2 MB because it is saved with the .omv
file. Every stochastic step runs under the visible `seed` option with R's
previous random state restored afterwards, and the analysis ends with the
software versions, the seeds and the equivalent R code
(`.dq_repro_block()`), self-contained by default, checked by the tests to
parse and, in validation, to reproduce the results in a clean R session.

-------------------------------------------------------------------------------

# Arquitectura específica de respuesta descuidada y ajuste persona

Cinco condiciones dan forma a DataQualityLab: marcar sin excluir (la columna
*Filtro propuesto* es una propuesta que el usuario activa), calcular dentro
del constructo (cada índice de consistencia, ajuste y atipicidad se calcula
por escala declarada), contar la convergencia por familia y no por índice
(una sola regla nunca da prioridad alta), código propio para Gp y U3p con lzp
de mirt y cortes por simulación validados contra PerFit, y caché con semilla
visible para el cómputo lento, con registro de reproducibilidad al final.

-------------------------------------------------------------------------------

# Final Statement

DataQualityLab is designed to make data screening teachable: every flag it
raises can be traced to its source literature, explained in plain language
and reproduced in R, and the decision to keep or exclude a case always stays
with the researcher.

-------------------------------------------------------------------------------

# Declaración final

DataQualityLab está diseñado para que el cribado de datos pueda enseñarse:
cada marca que levanta puede rastrearse hasta su literatura de origen,
explicarse en lenguaje claro y reproducirse en R, y la decisión de mantener o
excluir un caso siempre queda en manos del investigador.

-------------------------------------------------------------------------------

**End of document**
