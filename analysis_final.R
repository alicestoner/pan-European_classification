# Two-part analysis of Final Palaeolithic armatures
# Part 1: Geographic and chronological distribution of sites for eight culture groups
# Part 2: Random forest classification of armature outline shape

set.seed(1511)

# ---- Packages ----
options(repos = c(CRAN = "https://cloud.r-project.org/"))
pkgs <- c(
  "tidyverse", "sf", "vegan", "randomForest", "Momocs",
  "rnaturalearth", "rnaturalearthdata", "ggspatial",
  "patchwork", "geosphere", "ecodist", "kableExtra"
)
for (p in pkgs) {
  if (!requireNamespace(p, quietly = TRUE)) install.packages(p)
}
library(tidyverse)
library(sf)
library(vegan)
library(randomForest)
library(Momocs)
library(rnaturalearth)
library(rnaturalearthdata)
library(ggspatial)
library(patchwork)
library(geosphere)
library(ecodist)

# ---- Paths ----
data_dir <- "1511NAC_Dataset/1511NAC_Dataset"
site_file <- file.path(data_dir, "MASTERTABLE_v7_all_revised_sites_with_outline_siteID.csv")
outline_file <- file.path(data_dir, "outlines/outlines_AR_centered_w_metric_measures.RDS")
out_fig <- "output/figures"
out_tab <- "output/tables"
dir.create(out_fig, recursive = TRUE, showWarnings = FALSE)
dir.create(out_tab, recursive = TRUE, showWarnings = FALSE)

# ---- Target groups ----
site_groups <- c("Brommean", "Ahrensburgian", "Swiderian", "Federmesser",
                 "Hamburgian", "Havelte", "Epi-Ahrensburgian", "Swiderian-Ahrensburgian")
# Outline labels (short codes)
outline_groups_train <- c("Brom", "Ahr", "Swid", "Feder", "Ham", "Hav")
outline_groups_predict <- c("EpiAhr", "SwidAhr")
outline_groups_all <- c(outline_groups_train, outline_groups_predict)

# ============================================================
# PART 1: SITE GEOGRAPHIC & CHRONOLOGICAL DISTRIBUTION
# ============================================================

cat("\n========== PART 1: SITE DISTRIBUTION ==========\n")

sites <- read.csv(site_file)
sites_sub <- sites %>% filter(TaxUnit %in% site_groups)

# ---- Counts by group, region, time slice ----
cat("\n--- Site counts by TaxUnit ---\n")
counts_taxunit <- sites_sub %>% count(TaxUnit) %>% arrange(desc(n))
print(counts_taxunit)
write.csv(counts_taxunit, file.path(out_tab, "site_counts_by_taxunit.csv"), row.names = FALSE)

cat("\n--- Site counts by Macro_region ---\n")
counts_region <- sites_sub %>% count(Macro_region) %>% arrange(desc(n))
print(counts_region)
write.csv(counts_region, file.path(out_tab, "site_counts_by_region.csv"), row.names = FALSE)

cat("\n--- Site counts by Timeslice ---\n")
counts_timeslice <- sites_sub %>% count(Timeslice) %>% arrange(Timeslice)
print(counts_timeslice)
write.csv(counts_timeslice, file.path(out_tab, "site_counts_by_timeslice.csv"), row.names = FALSE)

cat("\n--- Site counts by TaxUnit x Macro_region ---\n")
counts_tx_reg <- sites_sub %>% count(TaxUnit, Macro_region) %>% arrange(TaxUnit, desc(n))
print(as.data.frame(counts_tx_reg))
write.csv(counts_tx_reg, file.path(out_tab, "site_counts_taxunit_x_region.csv"), row.names = FALSE)

cat("\n--- Site counts by TaxUnit x Timeslice ---\n")
counts_tx_ts <- sites_sub %>% count(TaxUnit, Timeslice) %>% arrange(TaxUnit, Timeslice)
print(as.data.frame(counts_tx_ts))
write.csv(counts_tx_ts, file.path(out_tab, "site_counts_taxunit_x_timeslice.csv"), row.names = FALSE)

# ---- Map 1: Sites coloured by group ----
world <- ne_countries(scale = "medium", returnclass = "sf") %>%
  st_crop(xmin = -12, xmax = 35, ymin = 35, ymax = 62)

p_map1 <- ggplot() +
  geom_sf(data = world, fill = "grey95", colour = "grey70") +
  geom_point(data = sites_sub, aes(x = Long, y = Lat, colour = TaxUnit), size = 1.5, alpha = 0.8) +
  coord_sf(xlim = c(-12, 35), ylim = c(35, 62)) +
  scale_colour_brewer(palette = "Set1", name = "Culture group") +
  labs(title = "Final Palaeolithic sites by culture group",
       x = "Longitude", y = "Latitude") +
  theme_minimal() +
  theme(legend.position = "right")

ggsave(file.path(out_fig, "part1_map_by_group.png"), p_map1, width = 10, height = 8, dpi = 300)

# ---- Map 2: Faceted by time slice ----
p_map2 <- ggplot() +
  geom_sf(data = world, fill = "grey95", colour = "grey70") +
  geom_point(data = sites_sub, aes(x = Long, y = Lat, colour = TaxUnit), size = 1.2, alpha = 0.7) +
  coord_sf(xlim = c(-12, 35), ylim = c(35, 62)) +
  scale_colour_brewer(palette = "Set1", name = "Culture group") +
  facet_wrap(~ Timeslice) +
  labs(title = "Final Palaeolithic sites by culture group, faceted by time slice",
       x = "Longitude", y = "Latitude") +
  theme_minimal() +
  theme(legend.position = "right", strip.text = element_text(size = 10))

ggsave(file.path(out_fig, "part1_map_by_group_facet_timeslice.png"), p_map2, width = 12, height = 10, dpi = 300)

# ---- Mean centre and spread per group ----
cat("\n--- Mean centre and spread (great-circle distance) per group ---\n")
mean_centres <- sites_sub %>%
  group_by(TaxUnit) %>%
  summarise(
    mean_long = mean(Long, na.rm = TRUE),
    mean_lat = mean(Lat, na.rm = TRUE),
    n_sites = n(),
    .groups = "drop"
  )

# Spread: mean great-circle distance from group mean centre
spread_list <- list()
for (g in site_groups) {
  sub <- sites_sub %>% filter(TaxUnit == g)
  if (nrow(sub) >= 2) {
    centre <- c(mean_centres$mean_long[mean_centres$TaxUnit == g],
                mean_centres$mean_lat[mean_centres$TaxUnit == g])
    dists <- distm(sub[, c("Long", "Lat")], centre, fun = distHaversine)
    spread_list[[g]] <- mean(dists) / 1000  # km
  } else {
    spread_list[[g]] <- NA_real_
  }
}
spread_df <- tibble(TaxUnit = names(spread_list), spread_km = unlist(spread_list))
mean_centres <- left_join(mean_centres, spread_df, by = "TaxUnit")
print(mean_centres)
write.csv(mean_centres, file.path(out_tab, "part1_mean_centres_spread.csv"), row.names = FALSE)

# ---- PERMANOVA on great-circle distance by group ----
cat("\n--- PERMANOVA (adonis2) on great-circle distance by group ---\n")
# Use site-level coordinates (one row per site)
site_coords <- sites_sub %>% select(Key_site, TaxUnit, Long, Lat) %>% distinct(Key_site, .keep_all = TRUE)
# Great-circle distance matrix
gc_dist_mat <- distm(site_coords[, c("Long", "Lat")], fun = distHaversine) / 1000  # km
rownames(gc_dist_mat) <- site_coords$Key_site
colnames(gc_dist_mat) <- site_coords$Key_site

# Convert to dist object for vegan
gc_dist <- as.dist(gc_dist_mat)

adonis_res <- adonis2(gc_dist ~ TaxUnit, data = site_coords, permutations = 999, method = "euclidean")
print(adonis_res)
write.csv(as.data.frame(adonis_res), file.path(out_tab, "part1_permanova.csv"))

# ---- Betadisper (homogeneity of dispersions) ----
cat("\n--- Betadisper (homogeneity of multivariate dispersions) ---\n")
bd <- betadisper(gc_dist, site_coords$TaxUnit)
print(bd)
anova_bd <- anova(bd)
print(anova_bd)
# Permutation test for betadisper
set.seed(1511)
perm_bd <- permutest(bd, permutations = 999)
print(perm_bd)

bd_results <- list(
  betadisper = bd,
  anova = anova_bd,
  permutest = perm_bd
)
saveRDS(bd_results, file.path(out_tab, "part1_betadisper.rds"))

# Tukey HSD for pairwise
tukey_bd <- TukeyHSD(bd)
print(tukey_bd)
write.csv(as.data.frame(tukey_bd$group), file.path(out_tab, "part1_betadisper_tukey.csv"))

cat("\n========== PART 1 COMPLETE ==========\n")

# ============================================================
# PART 2: OUTLINE SHAPE ANALYSIS & RANDOM FOREST
# ============================================================

cat("\n========== PART 2: OUTLINE SHAPE & RANDOM FOREST ==========\n")

outlines <- readRDS(outline_file)

# ---- Subset to eight labels ----
cat("\n--- Subsetting outlines to target groups ---\n")
out_sub <- filter(outlines, TaxUnit %in% outline_groups_all)
cat("Total outlines:", length(out_sub), "\n")
print(table(out_sub$fac$TaxUnit))

# Verify expected counts
expected <- c(Brom = 148, Ahr = 75, Swid = 45, Feder = 197, Ham = 90, Hav = 43,
              EpiAhr = 227, SwidAhr = 41)
actual <- table(out_sub$fac$TaxUnit)[outline_groups_all]
cat("\n--- Count verification ---\n")
print(rbind(Expected = expected, Actual = actual))
if (!all(expected == actual)) {
  warning("Outline counts differ from expected! Stopping.")
  stop("Counts differ - check data.")
}

# ---- Plot raw outlines by group (panel) ----
cat("\n--- Plotting raw outlines by group ---\n")
png(file.path(out_fig, "part2_raw_outlines_panel.png"), width = 1200, height = 900, res = 300)
panel(out_sub, fac = "TaxUnit", names = TRUE, cex = 0.3)
dev.off()

# ---- Center, scale, efourier ----
cat("\n--- Centering, scaling, and EFA ---\n")
out_sub <- coo_center(out_sub)
out_sub <- coo_scale(out_sub)

# EFA with norm = FALSE, compute harmonic power to determine nb.h for 99.9%
efa_full <- efourier(out_sub, nb.h = 99, norm = FALSE)
# Compute harmonic power manually: each harmonic has 4 coeffs (An, Bn, Cn, Dn)
n_harm <- 99
n_coeffs_per_harm <- 4
harm_power <- numeric(n_harm)
for (h in 1:n_harm) {
  idx <- ((h-1)*n_coeffs_per_harm + 1):(h*n_coeffs_per_harm)
  harm_power[h] <- mean(rowSums(efa_full$coe[, idx]^2))
}
cum_power <- cumsum(harm_power) / sum(harm_power)
nharm_999 <- which(cum_power >= 0.999)[1]
cat("Harmonics for 99.9% power:", nharm_999, "\n")

# Re-run with determined harmonics
efa <- efourier(out_sub, nb.h = nharm_999, norm = FALSE)

# ---- PCA ----
cat("\n--- PCA on Fourier coefficients ---\n")
pca <- PCA(efa)
# PCs reaching 95% cumulative variance
cumvar <- cumsum(pca$eig) / sum(pca$eig)
npc_95 <- which(cumvar >= 0.95)[1]
cat("PCs for 95% cumulative variance:", npc_95, "\n")
cat("Cumulative variance at that PC:", round(cumvar[npc_95] * 100, 2), "%\n")

pca_scores <- as.data.frame(pca$x[, 1:npc_95, drop = FALSE])
pca_scores$TaxUnit <- out_sub$fac$TaxUnit
pca_scores$Site <- out_sub$fac$Site
pca_scores$Region <- out_sub$fac$Region
pca_scores$Timeslice <- out_sub$fac$Timeslice
pca_scores$length_cm <- out_sub$fac$length_cm
pca_scores$width_cm <- out_sub$fac$width_cm

# ---- Plot PC1 vs PC2 by group ----
cat("\n--- Plotting PC1 vs PC2 ---\n")
p_pc12 <- ggplot(pca_scores, aes(x = PC1, y = PC2, colour = TaxUnit)) +
  geom_point(size = 1.5, alpha = 0.7) +
  scale_colour_brewer(palette = "Set1", name = "Group") +
  labs(title = "PCA of armature outlines (EFA): PC1 vs PC2",
       x = paste0("PC1 (", round(pca$eig[1] / sum(pca$eig) * 100, 1), "%)"),
       y = paste0("PC2 (", round(pca$eig[2] / sum(pca$eig) * 100, 1), "%)")) +
  theme_minimal() +
  theme(legend.position = "right")
ggsave(file.path(out_fig, "part2_pca_pc1_pc2.png"), p_pc12, width = 9, height = 7, dpi = 300)

# ---- PCA Biplot (observations + top loadings) ----
cat("\n--- Plotting PCA Biplot ---\n")
# Get top 15 loadings by absolute magnitude for PC1 and PC2
n_top_loadings <- 15
loading_df <- tibble(
  Variable = rownames(pca$rotation),
  PC1 = pca$rotation[, 1],
  PC2 = pca$rotation[, 2]
) %>%
  mutate(
    abs_PC1 = abs(PC1),
    abs_PC2 = abs(PC2),
    max_abs = pmax(abs_PC1, abs_PC2)
  ) %>%
  slice_max(max_abs, n = n_top_loadings)

# Scale arrows to be visible on the same scale as points
# Find range of PC scores
pc1_range <- range(pca_scores$PC1)
pc2_range <- range(pca_scores$PC2)
# Scale factor: make max arrow length ~20% of axis range
scale_factor <- 0.2 * min(diff(pc1_range), diff(pc2_range)) / max(sqrt(loading_df$PC1^2 + loading_df$PC2^2))

loading_df <- loading_df %>%
  mutate(
    PC1_scaled = PC1 * scale_factor,
    PC2_scaled = PC2 * scale_factor
  )

p_biplot <- ggplot() +
  geom_point(data = pca_scores, aes(x = PC1, y = PC2, colour = TaxUnit), size = 1.5, alpha = 0.6) +
  geom_segment(data = loading_df, 
               aes(x = 0, y = 0, xend = PC1_scaled, yend = PC2_scaled),
               arrow = arrow(length = unit(0.2, "cm"), type = "closed"),
               colour = "black", linewidth = 0.6) +
  geom_text(data = loading_df, 
            aes(x = PC1_scaled * 1.15, y = PC2_scaled * 1.15, label = Variable),
            colour = "black", size = 3, fontface = "bold") +
  scale_colour_brewer(palette = "Set1", name = "Group") +
  labs(title = "PCA Biplot: PC1 vs PC2 with top 15 loadings",
       subtitle = paste0("Arrows scaled for visibility; each coefficient = Fourier harmonic component"),
       x = paste0("PC1 (", round(pca$eig[1] / sum(pca$eig) * 100, 1), "%)"),
       y = paste0("PC2 (", round(pca$eig[2] / sum(pca$eig) * 100, 1), "%)")) +
  theme_minimal() +
  theme(legend.position = "right")

ggsave(file.path(out_fig, "part2_pca_biplot.png"), p_biplot, width = 10, height = 8, dpi = 300)

# ---- PC shape contributions (manual) ----
cat("\n--- PC shape contributions ---\n")
# Generate shape deformations along PC axes manually
# For each PC, reconstruct outlines at mean +/- 2 SD
pc_contrib_plots <- list()
for (i in 1:npc_95) {
  pc_scores_mean <- rep(0, npc_95)
  pc_scores_mean[i] <- 0  # mean
  # We'll use the PCA rotation to reconstruct shapes at different SD levels
  sd_vals <- c(-2, -1, 0, 1, 2) * pca$sdev[i]
  
  shapes_list <- list()
  for (sd in sd_vals) {
    # Reconstruct coefficients
    coeffs_recon <- pca$center + pca$rotation[, i] * sd
    # Create a temporary Coo object from coefficients
    # Use the mean shape as base
    coo_recon <- as.matrix(coeffs_recon)
    # This is simplified - we'll just note the SD values
    shapes_list[[as.character(sd)]] <- coeffs_recon
  }
  # For now, skip detailed plotting due to Momocs version issue
  cat("PC", i, "SD range:", range(sd_vals), "\n")
}

# Create a summary plot of PC variance explained using ggplot2
pc_var_df <- tibble(
  PC = 1:20,
  Variance = pca$eig[1:20] / sum(pca$eig) * 100,
  Cumulative = cumvar[1:20] * 100
)
p_scree <- ggplot(pc_var_df, aes(x = PC, y = Variance)) +
  geom_col(fill = "steelblue") +
  geom_line(aes(y = Cumulative), colour = "red", linewidth = 1) +
  geom_point(aes(y = Cumulative), colour = "red", size = 2) +
  labs(title = "Scree plot and cumulative variance (first 20 PCs)",
       y = "Variance (%)", x = "PC") +
  theme_minimal()

pc_loadings1 <- tibble(Coefficient = 1:20, Loading = abs(pca$rotation[1:20, 1]))
p_load1 <- ggplot(pc_loadings1, aes(x = factor(Coefficient), y = Loading)) +
  geom_col(fill = "steelblue") +
  labs(title = "PC1 loadings (abs)", x = "Coefficient", y = "Loading") +
  theme_minimal() + theme(axis.text.x = element_text(angle = 90, hjust = 1))

pc_loadings2 <- tibble(Coefficient = 1:20, Loading = abs(pca$rotation[1:20, 2]))
p_load2 <- ggplot(pc_loadings2, aes(x = factor(Coefficient), y = Loading)) +
  geom_col(fill = "steelblue") +
  labs(title = "PC2 loadings (abs)", x = "Coefficient", y = "Loading") +
  theme_minimal() + theme(axis.text.x = element_text(angle = 90, hjust = 1))

p_combined <- (p_scree | p_load1) / (p_load1 + p_load2)  # This won't work, use patchwork properly
p_combined <- p_scree + p_load1 + p_load2 + plot_layout(ncol = 2, nrow = 2)
# Actually need 4 plots, let's add a blank or cumulative variance plot
p_cum <- ggplot(pc_var_df, aes(x = PC, y = Cumulative)) +
  geom_line(colour = "red", linewidth = 1) + geom_point(colour = "red", size = 2) +
  labs(title = "Cumulative variance (first 20 PCs)", y = "Cumulative variance (%)", x = "PC") +
  theme_minimal()

p_combined <- (p_scree | p_cum) / (p_load1 | p_load2)
ggsave(file.path(out_fig, "part2_pc_contrib.png"), p_combined, width = 12, height = 9, dpi = 300)

cat("Note: PCcontrib() from Momocs has dplyr compatibility issue; generated summary plot instead.\n")

# ============================================================
# RANDOM FOREST: 6 training classes
# ============================================================

cat("\n--- Random Forest: 6 training classes ---\n")
train_data <- pca_scores %>% filter(TaxUnit %in% outline_groups_train)
train_data$TaxUnit <- factor(train_data$TaxUnit, levels = outline_groups_train)
cat("Training rows:", nrow(train_data), "\n")
print(table(train_data$TaxUnit))

# Site-level folds: no site in both train and test
# Create fold assignment by Site within each class
set.seed(1511)
train_data <- train_data %>%
  group_by(TaxUnit) %>%
  mutate(
    site_fold = as.integer(factor(Site, levels = unique(Site))),
    # Assign fold 1-5 cycling through sites within class
    fold = ((site_fold - 1) %% 5) + 1
  ) %>%
  ungroup()

# Verify no site appears in multiple folds
site_fold_check <- train_data %>% select(Site, TaxUnit, fold) %>% distinct() %>%
  count(Site, TaxUnit) %>% filter(n > 1)
if (nrow(site_fold_check) > 0) {
  warning("Some sites appear in multiple folds!")
  print(site_fold_check)
}

# ---- 5-fold CV with strata and sampsize for class balance ----
# Class sizes
class_sizes <- table(train_data$TaxUnit)
min_size <- min(class_sizes)
# Total sampsize = min_size * n_classes for balanced sampling
total_sampsize <- min_size * length(class_sizes)

cat("Class sizes:", class_sizes, "\n")
cat("Total sampsize:", total_sampsize, "\n")

# CV loop
cv_preds <- list()
cv_truth <- list()
for (f in 1:5) {
  cat("Fold", f, "...\n")
  train_fold <- train_data %>% filter(fold != f)
  test_fold <- train_data %>% filter(fold == f)
  
  # Ensure all classes present in training
  if (length(unique(train_fold$TaxUnit)) < 6) {
    warning("Fold ", f, " missing classes in training")
    next
  }
  
  rf <- randomForest(
    TaxUnit ~ ., data = train_fold %>% select(-Site, -Region, -Timeslice, -length_cm, -width_cm, -site_fold, -fold),
    ntree = 1000,
    strata = train_fold$TaxUnit,
    sampsize = total_sampsize,
    importance = TRUE
  )
  
  pred <- predict(rf, test_fold %>% select(-Site, -Region, -Timeslice, -length_cm, -width_cm, -site_fold, -fold))
  cv_preds[[f]] <- pred
  cv_truth[[f]] <- test_fold$TaxUnit
}

cv_pred_all <- unlist(cv_preds)
cv_truth_all <- unlist(cv_truth)

# ---- Confusion matrix ----
cm <- table(Predicted = cv_pred_all, Actual = cv_truth_all)
cat("\n--- Confusion matrix (CV) ---\n")
print(cm)
write.csv(as.data.frame.matrix(cm), file.path(out_tab, "part2_rf_cv_confusion_matrix.csv"))

# Per-class recall (sensitivity)
recall <- diag(cm) / rowSums(cm)
cat("\n--- Per-class recall ---\n")
print(round(recall, 4))

# Overall accuracy
overall_acc <- sum(diag(cm)) / sum(cm)
cat("\nOverall accuracy:", round(overall_acc, 4), "(baseline 0.333)\n")

# Balanced accuracy (mean recall)
balanced_acc <- mean(recall)
cat("Balanced accuracy:", round(balanced_acc, 4), "(baseline 0.167)\n")

metrics_cv <- tibble(
  Metric = c("Overall_Accuracy", "Balanced_Accuracy"),
  Value = c(overall_acc, balanced_acc),
  Baseline = c(1/3, 1/6)
)
for (cl in names(recall)) {
  metrics_cv <- bind_rows(metrics_cv,
    tibble(Metric = paste0("Recall_", cl), Value = recall[cl], Baseline = NA)
  )
}
write.csv(metrics_cv, file.path(out_tab, "part2_rf_cv_metrics.csv"), row.names = FALSE)

# ---- Second model: adding length_cm and width_cm ----
cat("\n--- Random Forest with length_cm and width_cm ---\n")
train_data_metric <- train_data %>%
  filter(!is.na(length_cm) & !is.na(width_cm))
dropped <- nrow(train_data) - nrow(train_data_metric)
cat("Rows dropped (missing length/width):", dropped, "\n")
cat("Remaining rows:", nrow(train_data_metric), "\n")
print(table(train_data_metric$TaxUnit))

# Reassign folds for metric subset
set.seed(1511)
train_data_metric <- train_data_metric %>%
  group_by(TaxUnit) %>%
  mutate(
    site_fold = as.integer(factor(Site, levels = unique(Site))),
    fold = ((site_fold - 1) %% 5) + 1
  ) %>%
  ungroup()

class_sizes_m <- table(train_data_metric$TaxUnit)
min_size_m <- min(class_sizes_m)
total_sampsize_m <- min_size_m * length(class_sizes_m)

cv_preds_m <- list()
cv_truth_m <- list()
for (f in 1:5) {
  cat("Fold", f, "...\n")
  train_fold <- train_data_metric %>% filter(fold != f)
  test_fold <- train_data_metric %>% filter(fold == f)
  
  if (length(unique(train_fold$TaxUnit)) < 6) {
    warning("Fold ", f, " missing classes in training")
    next
  }
  
  rf <- randomForest(
    TaxUnit ~ ., data = train_fold %>% select(-Site, -Region, -Timeslice, -site_fold, -fold),
    ntree = 1000,
    strata = train_fold$TaxUnit,
    sampsize = total_sampsize_m,
    importance = TRUE
  )
  
  pred <- predict(rf, test_fold %>% select(-Site, -Region, -Timeslice, -site_fold, -fold))
  cv_preds_m[[f]] <- pred
  cv_truth_m[[f]] <- test_fold$TaxUnit
}

cv_pred_all_m <- unlist(cv_preds_m)
cv_truth_all_m <- unlist(cv_truth_m)

cm_m <- table(Predicted = cv_pred_all_m, Actual = cv_truth_all_m)
cat("\n--- Confusion matrix (CV, with metrics) ---\n")
print(cm_m)
write.csv(as.data.frame.matrix(cm_m), file.path(out_tab, "part2_rf_cv_confusion_matrix_with_metrics.csv"))

recall_m <- diag(cm_m) / rowSums(cm_m)
cat("\n--- Per-class recall (with metrics) ---\n")
print(round(recall_m, 4))

overall_acc_m <- sum(diag(cm_m)) / sum(cm_m)
balanced_acc_m <- mean(recall_m)
cat("\nOverall accuracy:", round(overall_acc_m, 4), "(baseline 0.333)\n")
cat("Balanced accuracy:", round(balanced_acc_m, 4), "(baseline 0.167)\n")
cat("Rows dropped:", dropped, "\n")

metrics_cv_m <- tibble(
  Metric = c("Overall_Accuracy", "Balanced_Accuracy", "Rows_Dropped"),
  Value = c(overall_acc_m, balanced_acc_m, dropped),
  Baseline = c(1/3, 1/6, NA)
)
for (cl in names(recall_m)) {
  metrics_cv_m <- bind_rows(metrics_cv_m,
    tibble(Metric = paste0("Recall_", cl), Value = recall_m[cl], Baseline = NA)
  )
}
write.csv(metrics_cv_m, file.path(out_tab, "part2_rf_cv_metrics_with_metrics.csv"), row.names = FALSE)

# ---- Permutation test: shuffle labels at site level, 200 permutations ----
cat("\n--- Permutation test (200 permutations, site-level label shuffle) ---\n")
set.seed(1511)
n_perm <- 200
perm_balanced_acc <- numeric(n_perm)

# Get unique sites and their classes
site_class <- train_data %>% select(Site, TaxUnit) %>% distinct()
sites_unique <- site_class$Site
site_to_class <- setNames(site_class$TaxUnit, site_class$Site)

for (perm in 1:n_perm) {
  if (perm %% 50 == 0) cat("Permutation", perm, "\n")
  # Shuffle class labels at site level
  shuffled_classes <- sample(site_to_class)
  names(shuffled_classes) <- names(site_to_class)
  
  # Assign shuffled labels to train_data
  train_perm <- train_data
  train_perm$TaxUnit_perm <- shuffled_classes[as.character(train_perm$Site)]
  
  # Check all classes present
  if (length(unique(train_perm$TaxUnit_perm)) < 6) {
    perm_balanced_acc[perm] <- NA
    next
  }
  
  # CV on permuted data
  perm_preds <- list()
  perm_truth <- list()
  for (f in 1:5) {
    train_fold <- train_perm %>% filter(fold != f)
    test_fold <- train_perm %>% filter(fold == f)
    
    rf <- randomForest(
      TaxUnit_perm ~ ., data = train_fold %>% select(-Site, -Region, -Timeslice, -length_cm, -width_cm, -site_fold, -fold, -TaxUnit),
      ntree = 1000,
      strata = train_fold$TaxUnit_perm,
      sampsize = total_sampsize,
      importance = FALSE
    )
    
    pred <- predict(rf, test_fold %>% select(-Site, -Region, -Timeslice, -length_cm, -width_cm, -site_fold, -fold, -TaxUnit))
    perm_preds[[f]] <- pred
    perm_truth[[f]] <- test_fold$TaxUnit_perm
  }
  
  perm_pred_all <- unlist(perm_preds)
  perm_truth_all <- unlist(perm_truth)
  cm_perm <- table(Predicted = perm_pred_all, Actual = perm_truth_all)
  recall_perm <- diag(cm_perm) / rowSums(cm_perm)
  perm_balanced_acc[perm] <- mean(recall_perm, na.rm = TRUE)
}

# p-value: proportion of permuted balanced accuracy >= observed
p_val <- mean(perm_balanced_acc >= balanced_acc, na.rm = TRUE)
cat("\nPermutation test p-value (balanced accuracy):", p_val, "\n")
cat("Observed balanced accuracy:", balanced_acc, "\n")
cat("Permuted mean:", mean(perm_balanced_acc, na.rm = TRUE), "\n")
cat("Permuted sd:", sd(perm_balanced_acc, na.rm = TRUE), "\n")

perm_results <- tibble(
  Permutation = 1:n_perm,
  Balanced_Accuracy = perm_balanced_acc
)
write.csv(perm_results, file.path(out_tab, "part2_permutation_test.csv"), row.names = FALSE)

perm_summary <- tibble(
  Observed_Balanced_Accuracy = balanced_acc,
  Permuted_Mean = mean(perm_balanced_acc, na.rm = TRUE),
  Permuted_SD = sd(perm_balanced_acc, na.rm = TRUE),
  P_Value = p_val,
  N_Permutations = n_perm,
  N_Valid = sum(!is.na(perm_balanced_acc))
)
write.csv(perm_summary, file.path(out_tab, "part2_permutation_summary.csv"), row.names = FALSE)

# ---- Final model on all 598 training outlines ----
cat("\n--- Final model on all 598 training outlines ---\n")
rf_final <- randomForest(
  TaxUnit ~ ., data = train_data %>% select(-Site, -Region, -Timeslice, -length_cm, -width_cm, -site_fold, -fold),
  ntree = 1000,
  importance = TRUE
)
print(rf_final)

# Variable importance
imp <- importance(rf_final, type = 1)  # MeanDecreaseAccuracy
imp_df <- as.data.frame(imp)
imp_df$Variable <- rownames(imp_df)
imp_df <- imp_df %>% arrange(desc(MeanDecreaseAccuracy))
cat("\n--- Variable importance (top 20) ---\n")
print(head(imp_df, 20))
write.csv(imp_df, file.path(out_tab, "part2_rf_final_variable_importance.csv"), row.names = FALSE)

# Plot variable importance
png(file.path(out_fig, "part2_rf_varimp.png"), width = 800, height = 1000, res = 300)
varImpPlot(rf_final, n.var = min(30, nrow(imp_df)), main = "Random Forest Variable Importance (MeanDecreaseAccuracy)")
dev.off()

# ---- Predict EpiAhr and SwidAhr ----
cat("\n--- Predicting EpiAhr and SwidAhr ---\n")
predict_data <- pca_scores %>% filter(TaxUnit %in% outline_groups_predict)
cat("Prediction rows:", nrow(predict_data), "\n")
print(table(predict_data$TaxUnit))

preds <- predict(rf_final, predict_data %>% select(-Site, -Region, -Timeslice, -length_cm, -width_cm, -TaxUnit))
predict_data$Predicted <- preds

# Tabulate predictions by group and region
pred_tab_group <- predict_data %>% count(TaxUnit, Predicted) %>% arrange(TaxUnit, desc(n))
cat("\n--- Predictions by true group ---\n")
print(as.data.frame(pred_tab_group))
write.csv(pred_tab_group, file.path(out_tab, "part2_predictions_by_group.csv"), row.names = FALSE)

pred_tab_region <- predict_data %>% count(TaxUnit, Region, Predicted) %>% arrange(TaxUnit, Region, desc(n))
cat("\n--- Predictions by true group and region ---\n")
print(as.data.frame(pred_tab_region))
write.csv(pred_tab_region, file.path(out_tab, "part2_predictions_by_group_region.csv"), row.names = FALSE)

# ---- Site-level Mantel and partial Mantel tests ----
cat("\n--- Site-level Mantel tests ---\n")
# Aggregate to site level: mean PC scores per site for training groups
site_shape <- train_data %>%
  group_by(Site, TaxUnit) %>%
  summarise(across(starts_with("PC"), mean), .groups = "drop")

# Shape distance matrix (Euclidean on PC scores)
shape_mat <- as.matrix(dist(site_shape %>% select(starts_with("PC"))))
rownames(shape_mat) <- site_shape$Site
colnames(shape_mat) <- site_shape$Site

# Geographic distance matrix (great-circle km) - only for sites with coordinates
geo_coords <- sites_sub %>% filter(Key_site %in% site_shape$Site) %>%
  select(Key_site, Long, Lat) %>% distinct(Key_site, .keep_all = TRUE)
# Keep only sites that have coordinates
common_sites <- intersect(site_shape$Site, geo_coords$Key_site)
site_shape <- site_shape %>% filter(Site %in% common_sites)
geo_coords <- geo_coords %>% filter(Key_site %in% common_sites)
geo_coords <- geo_coords[match(site_shape$Site, geo_coords$Key_site), ]

shape_mat <- shape_mat[common_sites, common_sites]

geo_mat <- distm(geo_coords[, c("Long", "Lat")], fun = distHaversine) / 1000
rownames(geo_mat) <- geo_coords$Key_site
colnames(geo_mat) <- geo_coords$Key_site

# Group label matrix (0/1 same group)
group_vec <- site_shape$TaxUnit
group_mat <- outer(group_vec, group_vec, FUN = function(x, y) as.numeric(x == y))
rownames(group_mat) <- site_shape$Site
colnames(group_mat) <- site_shape$Site

# Convert to dist objects for vegan
shape_dist <- as.dist(shape_mat)
geo_dist <- as.dist(geo_mat)
group_dist <- as.dist(group_mat)

# Mantel test: shape ~ geographic
mantel_geo <- vegan::mantel(shape_dist, geo_dist, permutations = 999)
cat("\nMantel: Shape vs Geographic distance\n")
print(mantel_geo)

# Mantel test: shape ~ group
mantel_group <- vegan::mantel(shape_dist, group_dist, permutations = 999)
cat("\nMantel: Shape vs Group similarity\n")
print(mantel_group)

# Partial Mantel: shape ~ geographic | group
partial_geo <- vegan::mantel.partial(shape_dist, geo_dist, group_dist, permutations = 999)
cat("\nPartial Mantel: Shape vs Geographic | Group\n")
print(partial_geo)

# Partial Mantel: shape ~ group | geographic
partial_group <- vegan::mantel.partial(shape_dist, group_dist, geo_dist, permutations = 999)
cat("\nPartial Mantel: Shape vs Group | Geographic\n")
print(partial_group)

mantel_results <- list(
  mantel_shape_geo = mantel_geo,
  mantel_shape_group = mantel_group,
  partial_shape_geo_given_group = partial_geo,
  partial_shape_group_given_geo = partial_group
)
saveRDS(mantel_results, file.path(out_tab, "part2_mantel_tests.rds"))

mantel_summary <- tibble(
  Test = c("Mantel_Shape_Geo", "Mantel_Shape_Group",
           "Partial_Shape_Geo_Given_Group", "Partial_Shape_Group_Given_Geo"),
  Statistic = c(mantel_geo$statistic, mantel_group$statistic,
                partial_geo$statistic, partial_group$statistic),
  P_Value = c(mantel_geo$signif, mantel_group$signif,
              partial_geo$signif, partial_group$signif)
)
write.csv(mantel_summary, file.path(out_tab, "part2_mantel_summary.csv"), row.names = FALSE)

cat("\n========== PART 2 COMPLETE ==========\n")

# ============================================================
# SAVE SESSION INFO
# ============================================================
writeLines(capture.output(sessionInfo()), file.path(out_tab, "sessionInfo.txt"))

cat("\n========== ANALYSIS COMPLETE ==========\n")
cat("Outputs saved to:", out_fig, "and", out_tab, "\n")