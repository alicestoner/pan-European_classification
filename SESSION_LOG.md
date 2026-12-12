# Session Log: Pan-European Final Palaeolithic Armature Analysis

**Date:** 2026-12-07  
**Project:** `pan-European_classification`  
**Working Directory:** `C:\Users\John\OneDrive - Pacific Crest Real Estate\Documents\pan-European_classification`  
**Data Source:** `1511NAC_Dataset/1511NAC_Dataset/` (cloned from https://github.com/yesdavid/1511NAC_Dataset)

---

## Overview

Ran a complete two-part analysis of Final Palaeolithic armatures (tanged points) as specified:

- **Part 1:** Geographic and chronological distribution of sites for 8 culture groups
- **Part 2:** Random forest classification of armature outline shape (6 training groups → predict 2 contested groups)

All outputs saved to `output/figures/`, `output/tables/`, and `output/results_summary.md`.

---

## Environment Setup

```bash
# R version
R 4.6.1 (2026-06-24) -- "Happy Hop"

# Packages installed
- Momocs (from GitHub: MomX/Momocs) — for outline analysis (EFA, PCA)
- vegan — PERMANOVA, betadisper, Mantel tests
- randomForest — classification with 1000 trees
- sf, rnaturalearth, ggspatial — mapping
- tidyverse — data wrangling
- geosphere — great-circle distances
- ecodist — (masked vegan::mantel, used vegan:: explicitly)
```

**Seed:** `set.seed(1511)` at script start (all stochastic ops use this)

---

## Data

| File | Description |
|------|-------------|
| `MASTERTABLE_v7_all_revised_sites_with_outline_siteID.csv` | 103 sites × 35 columns (TaxUnit, Timeslice, Long, Lat, Macro_region, etc.) |
| `outlines/outlines_AR_centered_w_metric_measures.RDS` | Momocs `Out` object: 3,512 outlines; `$fac` has TaxUnit, Region, Site, Timeslice, length_cm, width_cm, etc. |

**Target groups (sites):** Brommean, Ahrensburgian, Swiderian, Federmesser, Hamburgian, Havelte, Epi-Ahrensburgian, Swiderian-Ahrensburgian  
**Target groups (outlines):** Brom, Ahr, Swid, Feder, Ham, Hav, EpiAhr, SwidAhr

**Outline counts verified (expected = actual):**
| Group | Count |
|-------|-------|
| Brom | 148 |
| Ahr | 75 |
| Swid | 45 |
| Feder | 197 |
| Ham | 90 |
| Hav | 43 |
| EpiAhr | 227 |
| SwidAhr | 41 |
| **Total** | **866** |

---

## Part 1: Site Distribution Results

### Site Counts
- **By TaxUnit:** Brommean 27, Federmesser 16, Swiderian 16, Epi-Ahrensburgian 11, Ahrensburgian 10, Havelte 9, Hamburgian 8, Swiderian-Ahrensburgian 6
- **By Macro_region:** Poland 31, Southern Scandinavia 28, Lithuania 17, Northern Germany 14, Belgium & S. Netherlands 12, Britain & Scotland 1
- **By Timeslice:** TS1=11, TS2=21, TS3=32, TS4=34, TS12=1, TS23=1, TS123=3

### Geographic Centres & Spreads (great-circle km)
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

### PERMANOVA (great-circle distance ~ TaxUnit)
- **R² = 0.469**, F = 10.48, **p = 0.001** (999 permutations)
- *Interpretation: Culture groups explain ~47% of geographic distance variation; highly significant.*

### Betadisper (homogeneity of dispersions)
- F = 0.83, **p = 0.555** (permutest p = 0.555)
- *Interpretation: No significant difference in within-group dispersion; PERMANOVA not driven by dispersion differences.*

### Tukey HSD (pairwise)
All pairwise comparisons non-significant (all p > 0.05 after adjustment).

---

## Part 2: Outline Shape Classification

### Preprocessing
- **Centering & scaling:** `coo_center()`, `coo_scale()`
- **EFA:** Elliptical Fourier Analysis, `norm = FALSE`
- **Harmonics for 99.9% power:** 75 (computed manually from coefficient power)
- **PCA on Fourier coeffs:** 7 PCs for 95.66% cumulative variance (396 coeffs total)

### Random Forest (6 training classes, 598 outlines)

**Design:** 5-fold CV, folds assigned by Site within class (no site leakage), balanced via `strata` + `sampsize = min_class_size × n_classes`

#### Model 1: PC scores only (7 PCs)
| Metric | Value | Baseline |
|--------|-------|----------|
| Overall Accuracy | **0.4565** | 0.333 |
| Balanced Accuracy | **0.4202** | 0.167 |

**Per-class recall:**
- Brom: 0.362, Ahr: 0.267, Swid: 0.389, Feder: 0.545, Ham: 0.439, Hav: 0.520

#### Model 2: PC scores + length_cm + width_cm (481 outlines, 117 dropped)
| Metric | Value | Baseline |
|--------|-------|----------|
| Overall Accuracy | 0.4075 | 0.333 |
| Balanced Accuracy | **0.4383** | 0.167 |

**Per-class recall:**
- Brom: 0.410, Ahr: 0.396, Swid: 0.258, Feder: 0.379, Ham: 0.386, **Hav: 0.800**

*Adding metrics slightly lowers overall accuracy but improves balanced accuracy; Havelte recall jumps from 0.52 → 0.80.*

#### Permutation Test (200 site-level label shuffles)
- Observed balanced accuracy: **0.420**
- Permuted mean: 0.120 (SD: 0.032)
- **p-value: 0.000** (highly significant)

#### Final Model Variable Importance (MeanDecreaseAccuracy)
1. PC5: 40.69
2. PC7: 40.15
3. PC4: 36.04
4. PC2: 34.64
5. PC1: 33.08
6. PC3: 25.07
7. PC6: 15.82

*Higher PCs (5, 7, 4) more important than PC1 — finer shape details drive classification.*

### Predictions for Contested Groups

| True Group | Predicted | Count |
|------------|-----------|-------|
| EpiAhr (227) | Feder | 101 |
| EpiAhr | Brom | 52 |
| EpiAhr | Ahr | 39 |
| EpiAhr | Ham | 32 |
| EpiAhr | Hav | 3 |
| SwidAhr (41) | Brom | 20 |
| SwidAhr | Feder | 9 |
| SwidAhr | Ham | 8 |
| SwidAhr | Ahr | 4 |

**By region:**
- EpiAhr in BSN (Belgium/S. Netherlands): 94 Feder, 51 Brom, 33 Ahr, 30 Ham, 3 Hav
- EpiAhr in PL (Poland): 7 Feder, 6 Ahr, 2 Ham, 1 Brom
- SwidAhr in PL: 20 Brom, 9 Feder, 8 Ham, 4 Ahr

*No single dominant classification for either contested group.*

### Mantel Tests (site-level, training groups, n sites matched)

| Test | Mantel r | p-value |
|------|----------|---------|
| Shape vs Geographic | 0.304 | 0.095 |
| Shape vs Group | -0.071 | 0.794 |
| Shape vs Geographic \| Group | 0.296 | 0.093 |
| Shape vs Group \| Geographic | -0.003 | 0.548 |

*Shape-geography correlation positive but marginally non-significant (p ≈ 0.09). No shape-group correlation.*

---

## Output Files

### Figures (`output/figures/`)
| File | Description |
|------|-------------|
| `part1_map_by_group.png` | Sites map colored by culture group |
| `part1_map_by_group_facet_timeslice.png` | Sites faceted by time slice |
| `part2_raw_outlines_panel.png` | Raw outlines by group (Momocs `panel()`) |
| `part2_pca_pc1_pc2.png` | PC1 vs PC2 scatter, colored by group |
| `part2_pca_biplot.png` | **Biplot:** PC1 vs PC2 + top 15 loading arrows |
| `part2_pc_contrib.png` | Scree, cumulative variance, PC1/PC2 loadings bars |
| `part2_rf_varimp.png` | Random forest variable importance |

### Tables (`output/tables/`)
| File | Description |
|------|-------------|
| `site_counts_by_*.csv` | Site counts by TaxUnit, Region, Timeslice, cross-tabs |
| `part1_mean_centres_spread.csv` | Geographic centres & spreads |
| `part1_permanova.csv` | PERMANOVA results |
| `part1_betadisper.rds` / `part1_betadisper_tukey.csv` | Dispersion test results |
| `part2_rf_cv_confusion_matrix.csv` | CV confusion matrix (PC only) |
| `part2_rf_cv_metrics.csv` | CV metrics (PC only) |
| `part2_rf_cv_confusion_matrix_with_metrics.csv` | CV confusion matrix (PC + metrics) |
| `part2_rf_cv_metrics_with_metrics.csv` | CV metrics (PC + metrics) |
| `part2_permutation_test.csv` | 200 permutation results |
| `part2_permutation_summary.csv` | Permutation test summary |
| `part2_rf_final_variable_importance.csv` | Full variable importance |
| `part2_predictions_by_group.csv` | EpiAhr/SwidAhr predictions by group |
| `part2_predictions_by_group_region.csv` | Predictions by group × region |
| `part2_mantel_tests.rds` / `part2_mantel_summary.csv` | Mantel test results |
| `sessionInfo.txt` | Full R session info |

### Summary
- `output/results_summary.md` — Key numbers, interpretations, changes from starter script, warnings
- `analysis_final.R` — Working script (runs clean end-to-end from fresh R session)

---

## Issues Encountered & Fixes

| Issue | Fix |
|-------|-----|
| `tanged_point_analysis.R` didn't exist | Wrote `analysis_final.R` from scratch per spec |
| Momocs `filter()` masks dplyr/stats | Used `Momocs::filter()` for Out objects |
| `efa$harmonicpower` not available | Computed harmonic power manually from coefficients |
| `pca$eig$variance` invalid | `pca$eig` is numeric vector; used directly |
| `PCcontrib()` uses defunct `mutate_()` | Replaced with ggplot2 summary plots |
| `randomForest sampsize` expects single int | Used `min_class_size × n_classes` |
| `TaxUnit` as character caused empty-class error | Converted to `factor()` with correct levels |
| `ecodist::mantel` masks `vegan::mantel` | Used `vegan::mantel()` and `vegan::mantel.partial()` explicitly |
| Tibble `print(n=Inf)` fails | Wrapped with `as.data.frame()` |
| Missing site coords in Mantel | Intersected sites present in both shape & geo data |

---

## Warnings (non-fatal)

1. Momocs `filter` masks `dplyr::filter` and `stats::filter`
2. `PCcontrib()` defunct — replaced with manual plots
3. `ecodist` masks `vegan::mantel` and `vegan::pco`
4. `randomForest` OOB error ~50% — consistent with CV difficulty
5. Mantel tests p ≈ 0.09 — suggestive but not significant at α=0.05
6. 117 outlines (19.6%) dropped in metric model (missing length/width)
7. Several packages built under R 4.6.2, running on 4.6.1 — no functional issues

---

## Reproducibility

```bash
cd "C:\Users\John\OneDrive - Pacific Crest Real Estate\Documents\pan-European_classification"
R --vanilla -e "source('analysis_final.R')"
```

Runs clean from fresh session. All randomness controlled by `set.seed(1511)`.