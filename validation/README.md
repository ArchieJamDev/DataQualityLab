# Validation

Scripts that check DataQualityLab against the packages it builds on. Unlike
`tests/` (which checks graceful behavior on pathological input), these
scripts check that the numbers are identical to a direct call.

| Script | Checks |
| --- | --- |
| `careless_equivalence.R` | Longstring (maximum and average), IRV, even-odd consistency, psychometric synonyms and antonyms (with the pairs used) and Mahalanobis D² of `dqscreen()` vs. direct calls to careless on the same declared scales |
| `personfit_equivalence.R` | Gp normalized and U3p computed by the module vs. `PerFit::Gnormed.poly()` and `PerFit::U3poly()` (tolerance 1e-8), lzp vs. `mirt::personfit()` on the same graded response model, and the simulated cut-offs vs. `PerFit::cutoff()` with the same seed (within ±5 %, because they are stochastic), on three simulated data sets and one real one |
| `convergence_equivalence.R` | Signal families, review priority and the proposed filter recomputed by hand from the saved columns |

*Status: planned for version 1 (DEVELOPER_GUIDE.md §18). The scripts are
added with the block they validate.*

Run from the repository root after installing the module as an R package:

```sh
R CMD INSTALL .
Rscript validation/careless_equivalence.R
Rscript validation/personfit_equivalence.R
Rscript validation/convergence_equivalence.R
```

Every script also runs in the `Validate jamovi module` workflow on every push
and pull request to `main`, and stops it on any mismatch.

Results are written next to each script (`*_results.csv`).

---

# Validación

Scripts que comparan DataQualityLab con los paquetes en los que se basa:
careless para los índices de respuesta descuidada, PerFit y mirt para el
ajuste persona, y un recálculo manual de la convergencia. A diferencia de
`tests/`, que comprueba el comportamiento ante entradas patológicas, estos
scripts comprueban que los números coinciden con una llamada directa. Se
añaden junto con el bloque que validan y corren en CI en cada push.
