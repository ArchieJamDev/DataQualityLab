# Data Quality Screening

## Overview

Checks questionnaire data before you analyse them, within each dimension
(subscale) you declare. It reviews four blocks:

- **Integrity of the data file**: missing values per item and per respondent,
  out-of-range and non-integer scores, suspicious codes (-99, 999…) that stand
  for missing values, duplicated IDs and identical rows, items without
  variance, rare categories, and floor and ceiling effects.
- **Careless responding**: long runs of the same answer (longstring), too
  little variation (intra-individual response variability, IRV), disagreement
  between the even and odd halves of the dimensions (even-odd consistency) or
  between items that should agree (psychometric synonyms and antonyms), a
  response pattern far from the rest (Mahalanobis distance), failed attention
  checks and completion times too short to read the items.
- **Person fit**: response patterns that do not fit how the rest of the sample
  answered the dimension (normed Guttman errors Gp, U3p and lzp), with cut-offs
  simulated from patterns that do fit.
- **Convergence**: how many *families* of signals flag each respondent, and
  the review priority that follows.

No single index proves that someone answered carelessly. An index can flag an
attentive respondent with an unusual but honest pattern, and miss a careless
one. That is why the analysis counts families of signals and proposes a
**review priority** (none, low, medium, high) instead of a verdict.

**Atypical does not mean invalid.** The analysis never deletes, imputes or
recodes a case in your data. It flags, explains, and can save columns (the
review priority, the number of signals, a proposed filter and every index)
that you may use as a jamovi filter, to compare your results with and without
the flagged cases (a sensitivity analysis).

> This is a development version: for now the analysis checks the declaration
> of dimensions and shows the summary, the choices and the reproducibility
> record. The blocks below are added one at a time.

## When to use it

- Right after collecting data, before computing scores, reliability or any
  model.
- When an online sample may include inattentive respondents, bots or
  duplicated submissions.
- Before excluding anyone, to document which cases were reviewed and why, and
  to report the decision in the Method section.

## Before you start

- **Declare the dimensions.** Put the items of each dimension in its own box,
  in questionnaire order (longstring and even-odd consistency use that order).
  If the instrument measures a single dimension, declare only that one. Each
  item belongs to exactly one dimension: every index of consistency, fit and
  atypicality is computed within a dimension, never on the whole mixed set of
  items.
- **List the negatively worded items.** The items you list are reversed
  (lowest + highest valid score − score) before computing consistency and
  person-fit indices; with none listed, every item is treated as positively
  worded. Longstring always uses the raw answers, as the respondent saw them.
  An unreversed negative item makes attentive respondents look inconsistent.
- **Check the valid score range** (Data): the lowest and highest score of
  the response format the respondents saw (1 to 5 by default). It applies to
  every dimension. If a dimension uses another format, write its own range
  under its name (for example 1-8 or 0 to 10); leave the box empty
  otherwise. A score outside the range is counted as out of range and
  treated as missing, so a range that is too narrow turns valid answers
  into errors.

## Assumptions and cautions

- **Short dimensions give unstable indices.** Dimensions with fewer than 4
  items are left out of even-odd consistency, and those with fewer than 6 items
  are left out of person fit. Even-odd consistency needs at least 3
  dimensions, because it correlates the even and odd half scores of each
  person across dimensions.
- **Even-odd consistency assumes each dimension is unidimensional.** If a
  dimension mixes two constructs, the index loses its meaning.
- **Mahalanobis distance needs enough respondents.** With fewer than 5
  respondents per item the covariance matrix is unstable.
- **Psychometric synonyms and antonyms need strongly correlated pairs.** With
  fewer than 3 pairs above the criterion the index is not computed.
- **Person fit needs complete patterns.** Respondents with missing items in a
  dimension are shown as *Not evaluable* for that dimension.

## Options

### Dimensions and variables

- **Dimensions**: one box per dimension, with its name, its own valid range
  only if it differs from the general one (for example 1-8), and its items.
  **Add New Dimension** creates another one.
- **Negatively Worded Items (Reversed)**: the items that are reversed before
  the consistency and person-fit indices.
- **Respondent ID** (optional): used to find duplicated IDs and to label the
  cases.
- **Attention Checks** (optional): each attention item with its correct
  answer or answers, written as numbers separated by commas (5, or 4, 5).
- **Completion Time** (optional): total time in seconds.

### Report Content

Key findings, About your choices, Method paragraph and the Reproducibility
record (with Self-contained R code, which includes the module's own functions
so the code runs without DataQualityLab installed).

### Data

The lowest and highest valid scores, which apply to every dimension without
an own range, and the codes that stand for missing values. These codes are counted as suspicious and treated as missing; they
are never changed in your data.

### Integrity

The percentage of missing items above which a respondent is flagged (20 %),
the percentage below which a response category is rare (5 %), and the
percentage at the lowest or highest score above which an item shows a floor or
ceiling effect (15 %; Terwee et al., 2007).

### Response Quality

Each index can be switched on or off, with its threshold:

| Index | Flags a respondent when | Source |
|---|---|---|
| Longstring | the longest run of identical answers in a dimension reaches half its items | Curran (2016) |
| IRV, low | the standard deviation of the person's answers is 0 in a dimension of 6 or more items | Dunn et al. (2018) |
| IRV, high (optional) | it is more than 2.5 standard deviations above the mean | Marjanovic et al. (2015) |
| Even-odd consistency | it is below .30 | Johnson (2005); Curran (2016) |
| Psychometric synonyms | the within-person correlation over pairs with r ≥ .60 is below 0 | Meade & Craig (2012) |
| Psychometric antonyms | the within-person correlation over pairs with r ≤ −.60 is above 0 | Meade & Craig (2012) |
| Mahalanobis D² | its χ² p value (df = items) is below .001 | Tabachnick & Fidell (2019) |
| Attention checks | one or more are failed | Meade & Craig (2012) |
| Completion time | less than 2 seconds per item | Huang et al. (2012) |

### Person Fit

Off by default, because its simulated cut-offs are the slow part of the
analysis. **Statistics**: normed Guttman errors (Gp) and U3p, which need no
model (Emons, 2008), and lzp, computed from an item response model fitted to
each dimension (Drasgow et al., 1985). **Cut-off**: simulated from patterns
that fit (1000 replications, tail level .05, as in PerFit; Tendeiro et al.,
2016), or fixed (lzp below −1.645). The **Seed** makes the simulation
reproducible.

### Decision

How many families of signals give a medium (2) and a high (3) review priority,
and whether the case table lists only flagged respondents or all of them.

### Plots and Plot Settings

The distribution of each index with its threshold, respondents by number of
signal families, the Mahalanobis Q-Q plot and the overlap between rules. The
plot settings (size, points, lines, legend, axis labels) apply to every plot;
colours follow jamovi's theme and palette.

## Results

### Analysis summary

Respondents, dimensions and items declared, the items of each dimension, the
valid score range, the reversed items, the missing-value codes, and the
optional ID, attention checks and completion time. Read it first: a wrong
declaration changes every other table.

### Methodological warnings

Shown only when a caution applies to your data and options: a dimension too
short for an index, too few dimensions for even-odd consistency, too few
respondents for Mahalanobis distance, or too few synonym pairs.

### Integrity

**Integrity by item.** One row per item. *Missing (%)* counts every answer
that cannot be used: empty cells, missing-value codes, out-of-range scores and
text that is not a number. *Out of range* and *Suspicious codes* break that
count down, so you can tell a data-entry error (a 7 on a 1-5 scale) from a
declared code (-99). *Non-integer* counts scores such as 2.5, which a Likert
item should not hold; they are kept as answers. *SD*, *Modal category*,
*Floor* and *Ceiling* are computed over usable answers only. *Rare
categories* lists the categories chosen by fewer than 5 % of respondents,
unused ones included (only for ranges of up to 11 categories). *Flag* names
what deserves a look.

How to read it: a floor or ceiling above 15 % (Terwee et al., 2007) means the
item separates respondents poorly at that end; it describes the item, not the
people, and is never a signal against a respondent. Rare categories make the
polytomous models of person fit unstable. Out-of-range scores and text are
almost always data-entry problems: fix them in the data before reading the
other blocks. A common misreading: a high modal percentage is not an error in
itself; it can reflect a construct on which most people agree.

**Missing items per respondent.** How many respondents miss no item, up to
half the threshold, up to the threshold, and more than the threshold (20 % by
default, flagged). The footnote lists the flagged rows. Their indices in the
later blocks rest on fewer answers, so read them with care.

**Duplicated IDs and identical rows.** Rows that share a respondent ID (when
one is declared) and groups of rows with the same answer to every declared
item. Rows with no answer at all are left out, because they are already
counted as missing. A duplicate may be a double submission, a test row or a
data-entry error; the table only points at the rows, and the decision is
yours.

**Items without variability.** Shown only when some item has a single value
among its usable answers. Such an item cannot order respondents, adds nothing
to any index of its dimension, and usually means a coding or export error.

### Response quality *(coming in a later development version)*

For each index and dimension: mean, SD, minimum, 5th percentile, median, 95th
percentile, maximum, the threshold applied and the percentage flagged. A
percentage far above 5 to 10 % usually means a threshold that does not fit the
response format, not a sample of careless respondents. The pairs used for
psychometric synonyms and antonyms are listed with their correlations.

### Person fit *(coming in a later development version)*

For each dimension and statistic: the respondents that could be evaluated,
mean, SD, the cut-off and where it comes from, and the percentage flagged.
High Gp and U3p and low lzp mean a pattern that does not fit the sample's
ordering of the items: careless responding, but also a misunderstood item,
guessing, or a respondent to whom the dimension applies differently.

### Convergence *(coming in a later development version)*

**Families, not indices.** Signals are counted by family: integrity,
invariance (longstring, low IRV), inconsistency (even-odd, synonyms,
antonyms), atypicality (Mahalanobis, high IRV), person fit, attention and
time. Longstring and low IRV measure the same thing, and Gp and U3p are highly
correlated, so counting them separately would inflate the evidence. Each
family adds at most one signal: 0 families gives no priority, 1 low, 2
medium, and 3 or more high. A single rule never gives a high priority.

The case table shows each respondent's indices, the number of signal families,
the review priority and the rules triggered. The other tables show how many
respondents each rule flags, how often two rules flag the same respondents
(with the phi coefficient), and the most frequent combinations.

**What to do with a high priority.** Look at the respondent's answers, not
only at the indices. Decide, and report, whether to keep or exclude these
cases; the safest report shows the main results with and without them.

### Key findings, About your choices, Applied interpretation

Written from your results and options: what was found, why it matters and what
to do next. *About your choices* explains each decision currently selected
and when an alternative would fit your data better.

### Method paragraph and Reproducibility

A paragraph for the Method section of a report, filled with your results, and
the software versions, seeds and equivalent R code of this run. The decision
to keep or exclude cases is left in brackets: it is yours.

## References

Curran, P. G. (2016). Methods for the detection of carelessly invalid
responses in survey data. *Journal of Experimental Social Psychology, 66*,
4–19. https://doi.org/10.1016/j.jesp.2015.07.006

Drasgow, F., Levine, M. V., & Williams, E. A. (1985). Appropriateness
measurement with polychotomous item response models and standardized indices.
*British Journal of Mathematical and Statistical Psychology, 38*(1), 67–86.
https://doi.org/10.1111/j.2044-8317.1985.tb00817.x

Dunn, A. M., Heggestad, E. D., Shanock, L. R., & Theilgard, N. (2018).
Intra-individual response variability as an indicator of insufficient effort
responding: Comparison to other indicators and relationships with individual
differences. *Journal of Business and Psychology, 33*(1), 105–121.
https://doi.org/10.1007/s10869-016-9479-0

Emons, W. H. M. (2008). Nonparametric person-fit analysis of polytomous item
scores. *Applied Psychological Measurement, 32*(3), 224–247.
https://doi.org/10.1177/0146621607302479

Huang, J. L., Curran, P. G., Keeney, J., Poposki, E. M., & DeShon, R. P.
(2012). Detecting and deterring insufficient effort responding to surveys.
*Journal of Business and Psychology, 27*(1), 99–114.
https://doi.org/10.1007/s10869-011-9231-8

Johnson, J. A. (2005). Ascertaining the validity of individual protocols from
Web-based personality inventories. *Journal of Research in Personality,
39*(1), 103–129. https://doi.org/10.1016/j.jrp.2004.09.009

Marjanovic, Z., Holden, R., Struthers, W., Cribbie, R., & Greenglass, E.
(2015). The inter-item standard deviation (ISD): An index that discriminates
between conscientious and random responders. *Personality and Individual
Differences, 84*, 79–83. https://doi.org/10.1016/j.paid.2014.08.021

Meade, A. W., & Craig, S. B. (2012). Identifying careless responses in survey
data. *Psychological Methods, 17*(3), 437–455.
https://doi.org/10.1037/a0028085

Tabachnick, B. G., & Fidell, L. S. (2019). *Using multivariate statistics*
(7th ed.). Pearson.

Tendeiro, J. N., Meijer, R. R., & Niessen, A. S. M. (2016). PerFit: An R
package for person-fit analysis in IRT. *Journal of Statistical Software,
74*(5), 1–27. https://doi.org/10.18637/jss.v074.i05

Terwee, C. B., Bot, S. D. M., de Boer, M. R., van der Windt, D. A. W. M.,
Knol, D. L., Dekker, J., Bouter, L. M., & de Vet, H. C. W. (2007). Quality
criteria were proposed for measurement properties of health status
questionnaires. *Journal of Clinical Epidemiology, 60*(1), 34–42.
https://doi.org/10.1016/j.jclinepi.2006.03.012
