# Analysis Results Summary

## Key Numbers and Interpretation

### Part 1: Geographic and Chronological Distribution of Sites

**Site counts by culture group (8 groups):**
- Brommean: 27 sites
- Federmesser: 16 sites
- Swiderian: 16 sites
- Epi-Ahrensburgian: 11 sites
- Ahrensburgian: 10 sites
- Havelte: 9 sites
- Hamburgian: 8 sites
- Swiderian-Ahrensburgian: 6 sites
*Total: 103 sites across northern/central Europe*

**Mean centre and spread (great-circle distance) per group:**
| Group | Mean Long | Mean Lat | N Sites | Spread (km) |
|-------|-----------|----------|---------|-------------|
| Ahrensburgian | 12.1 | 54.6 | 10 | 200 |
| Brommean | 15.6 | 54.4 | 27 | 356 |
| Epi-Ahrensburgian | 9.33 | 51.9 | 11 | 385 |
| Federmesser | 9.68 | 53.4 | 16 | 313 |
| Hamburgian | 17.9 | 53.3 | 8 | 351 |
| Havelte | 8.21 | 55.1 | 9 | 175 |
| Swiderian | 22.1 | 52.5 | 16 | 215 |
| Swiderian-Ahrensburgian | 18.6 | 51.9 | 6 | 181 |

*Interpretation: Brommean and Hamburgian have the widest geographic spreads (~350 km), while Havelte and Swiderian-Ahrensburgian are more geographically concentrated (<200 km). Epi-Ahrensburgian has the most southerly mean centre (51.9°N).*

**PERMANOVA on great-circle distance by group:**
- R² = 0.469, F = 10.48, p = 0.001
*Interpretation: Culture groups explain ~47% of the variation in geographic distances between sites, highly significant. Groups are geographically distinct.*

**Betadisper (homogeneity of multivariate dispersions):**
- F = 0.83, p = 0.555 (permutest p = 0.555)
*Interpretation: No significant difference in geographic dispersion among groups (p > 0.05). The PERMANOVA result is not driven by differences in within-group dispersion.*

---

### Part 2: Armature Outline Shape Analysis and Classification

**Outline counts (verified against expected):**
| Group | Expected | Actual |
|-------|----------|--------|
| Brom | 148 | 148 ✓ |
| Ahr | 75 | 75 ✓ |
| Swid | 45 | 45 ✓ |
| Feder | 197 | 197 ✓ |
| Ham | 90 | 90 ✓ |
| Hav | 43 | 43 ✓ |
| EpiAhr | 227 | 227 ✓ |
| SwidAhr | 41 | 41 ✓ |
*Total: 866 outlines (598 training + 268 prediction)*

**EFA harmonics for 99.9% harmonic power:** 75 harmonics

**PCA on Fourier coefficients:**
- PCs for 95% cumulative variance: 7
- Cumulative variance at PC7: 95.66%

---

**Random Forest (6 training classes, 5-fold CV, site-level folds):**

**Model 1: PC scores only (598 outlines)**
| Metric | Value | Baseline |
|--------|-------|----------|
| Overall Accuracy | 0.4565 | 0.333 |
| Balanced Accuracy | 0.4202 | 0.167 |

**Per-class recall (Model 1):**
- Brom: 0.362
- Ahr: 0.267
- Swid: 0.389
- Feder: 0.545
- Ham: 0.439
- Hav: 0.520

*Interpretation: Classification is above chance (overall 45.7% vs 33.3% baseline; balanced 42.0% vs 16.7% baseline) but far from perfect. Federmesser and Havelte are best classified; Ahrensburgian is worst.*

**Model 2: PC scores + length_cm + width_cm (481 outlines, 117 dropped)**
| Metric | Value | Baseline |
|--------|-------|----------|
| Overall Accuracy | 0.4075 | 0.333 |
| Balanced Accuracy | 0.4383 | 0.167 |

**Per-class recall (Model 2):**
- Brom: 0.410
- Ahr: 0.396
- Swid: 0.258
- Feder: 0.379
- Ham: 0.386
- Hav: 0.800

*Interpretation: Adding metric measurements slightly decreases overall accuracy but improves balanced accuracy. Havelte recall improves markedly (0.52 → 0.80). 117 outlines (19.6%) dropped due to missing length/width.*

**Permutation test (200 permutations, site-level label shuffle):**
- Observed balanced accuracy: 0.420
- Permuted mean: 0.120 (SD: 0.032)
- p-value: 0.000
*Interpretation: Classification performance is highly significant (p < 0.005), well above the null distribution.*

**Final model variable importance (top 7):**
1. PC5: 40.69
2. PC7: 40.15
3. PC4: 36.04
4. PC2: 34.64
5. PC1: 33.08
6. PC3: 25.07
7. PC6: 15.82

*Interpretation: Higher PCs (5, 7, 4) contribute more to classification than PC1, suggesting shape differences are captured in finer-scale variation.*

---

**Predictions for contested groups (EpiAhr n=227, SwidAhr n=41):**

| True Group | Predicted | Count |
|------------|-----------|-------|
| EpiAhr | Feder | 101 |
| EpiAhr | Brom | 52 |
| EpiAhr | Ahr | 39 |
| EpiAhr | Ham | 32 |
| EpiAhr | Hav | 3 |
| SwidAhr | Brom | 20 |
| SwidAhr | Feder | 9 |
| SwidAhr | Ham | 8 |
| SwidAhr | Ahr | 4 |

*Interpretation: Epi-Ahrensburgian outlines are predominantly classified as Federmesser (44.5%) or Brommean (22.9%). Swiderian-Ahrensburgian are mostly classified as Brommean (48.8%) or Federmesser (22.0%). Neither contested group shows a single dominant classification.*

**Predictions by region:**
- EpiAhr in Belgium/Southern Netherlands (BSN): 94 Feder, 51 Brom, 33 Ahr, 30 Ham, 3 Hav
- EpiAhr in Poland (PL): 7 Feder, 6 Ahr, 2 Ham, 1 Brom
- SwidAhr in Poland (PL): 20 Brom, 9 Feder, 8 Ham, 4 Ahr

---

**Mantel tests (site-level, training groups):**

| Test | Statistic (r) | p-value |
|------|---------------|---------|
| Shape vs Geographic | 0.304 | 0.095 |
| Shape vs Group | -0.071 | 0.794 |
| Shape vs Geographic | Group | 0.296 | 0.093 |
| Shape vs Group | Geographic | -0.003 | 0.548 |

*Interpretation: Shape distance shows a positive but marginally non-significant correlation with geographic distance (r = 0.30, p = 0.095). No significant correlation with cultural group membership. Geographic distance explains shape variation better than group labels, but neither reaches p < 0.05.*

---

## Changes from Starter Script

**Note: The starter script `tanged_point_analysis.R` did not exist in the project.** The analysis was written from scratch based on the specifications. Key implementation decisions:

1. **Used `filter()` from Momocs** instead of `[` subsetting for Out objects — direct indexing doesn't properly subset the `$fac` metadata.

2. **Computed harmonic power manually** from EFA coefficients — `efa$harmonicpower` doesn't exist in this Momocs version. Each harmonic has 4 coefficients (An, Bn, Cn, Dn); power = mean row sum of squares.

3. **Fixed PCA variance extraction** — `pca$eig` is a numeric vector, not a data frame with `$variance`.

4. **Replaced `PCcontrib()`** (dplyr compatibility issue with `mutate_()`) with manual ggplot2 summary plots (scree, cumulative variance, PC1/PC2 loadings).

5. **Fixed `randomForest` sampsize** — must be a single total sample size integer, not a per-class vector. Used `min_class_size * n_classes`.

6. **Ensured TaxUnit is a factor** with correct levels for training data (6 classes) — prevents empty-class errors.

7. **Used `vegan::mantel` explicitly** — `ecodist::mantel` masks `vegan::mantel` and has different interface.

8. **Handled missing site coordinates** in Mantel tests by intersecting sites present in both shape and geographic data.

9. **Converted tibble prints to `as.data.frame()`** — `print(tibble, n = Inf)` fails in this R version.

10. **Set `set.seed(1511)` at top** as required; all stochastic operations use this seed.

---

## Warnings

1. **Momocs `filter` masks `dplyr::filter` and `stats::filter`** — used `Momocs::filter()` explicitly for Out objects.

2. **`PCcontrib()` defunct due to `mutate_()`** — replaced with manual plots (see above).

3. **`ecodist` masks `vegan::mantel` and `vegan::pco`** — used `vegan::` prefix.

4. **`randomForest` OOB error rate ~50%** — consistent with CV results; classification is challenging.

5. **Mantel tests show marginal significance (p ~ 0.09)** — shape-geography correlation is suggestive but not significant at α = 0.05.

6. **117 outlines (19.6%) dropped in metric model** due to missing length/width.

7. **`ggplot2`, `sf`, `vegan` built under R 4.6.2** — running on R 4.6.1; no functional issues observed.

---

## Output Files

**Figures (output/figures/):**
- `part1_map_by_group.png` — Sites coloured by culture group
- `part1_map_by_group_facet_timeslice.png` — Faceted by time slice
- `part2_raw_outlines_panel.png` — Raw outlines by group
- `part2_pca_pc1_pc2.png` — PC1 vs PC2 scatter by group
- `part2_pc_contrib.png` — Scree, cumulative variance, PC1/PC2 loadings
- `part2_rf_varimp.png` — Random forest variable importance

**Tables (output/tables/):**
- Site counts by TaxUnit, Region, Timeslice, and cross-tabulations
- `part1_mean_centres_spread.csv` — Geographic centres and spreads
- `part1_permanova.csv` — PERMANOVA results
- `part1_betadisper.rds` / `part1_betadisper_tukey.csv` — Dispersion tests
- `part2_rf_cv_confusion_matrix.csv` — CV confusion matrix (PC only)
- `part2_rf_cv_metrics.csv` — CV metrics (PC only)
- `part2_rf_cv_confusion_matrix_with_metrics.csv` — CV confusion matrix (PC + metrics)
- `part2_rf_cv_metrics_with_metrics.csv` — CV metrics (PC + metrics)
- `part2_permutation_test.csv` — 200 permutation results
- `part2_permutation_summary.csv` — Permutation test summary
- `part2_rf_final_variable_importance.csv` — Full variable importance
- `part2_predictions_by_group.csv` — EpiAhr/SwidAhr predictions
- `part2_predictions_by_group_region.csv` — Predictions by region
- `part2_mantel_tests.rds` / `part2_mantel_summary.csv` — Mantel test results
- `sessionInfo.txt` — Full session info