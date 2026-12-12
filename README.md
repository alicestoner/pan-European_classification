# Pan-European Classificiation


Hypothesis

I used Claude Sonnet 5 to brainstorm ideas for this section. The AI said
I should not claim “people moved” or “ideas spread”, do not write a null
that just says “there is no pattern”, do not make it vague, clustering
is not sufficient evidence, and don’t bundle all artifacts together as
they might have independently spread.

Hypothesis: The distribution of lithic cultural groups (brommean,
Ahrensburgian, and Swiderian) across Late Glacial Europe between space
and time suggests a non-random, directional gradient. Null Hypothesis:
The spatial and temporal distribution of lithic cultural groups
(brommean, Ahrensburgian, and Swiderian) across Late Glacial Europe
cannot be distinguished from random. Alternative explanation:This
pattern may be inacurately produced by sampling bias. For example, sites
sampled more intensively might be overestimated while those that were
not excavated as intensively might be underestimated.

viariables

``` r
# get file path
getwd()
```

    [1] "C:/Users/John/OneDrive - Pacific Crest Real Estate/Documents/pan-European_classification"

``` r
list.files()
```

     [1] "1511NAC_Dataset"                            
     [2] "analysis_final.R"                           
     [3] "data"                                       
     [4] "fields.yaml"                                
     [5] "fields_compat.yaml"                         
     [6] "fields_for_validation.yaml"                 
     [7] "generate_report.py"                         
     [8] "Late Glacial European Lithics (15-11 ka BP)"
     [9] "lithics_project_session.md"                 
    [10] "outline.yaml"                               
    [11] "output"                                     
    [12] "pan-European_classification.Rproj"          
    [13] "README.md"                                  
    [14] "README.qmd"                                 
    [15] "README.rmarkdown"                           
    [16] "README_files"                               
    [17] "report.md"                                  
    [18] "results"                                    
    [19] "SESSION_LOG.md"                             
    [20] "test_harm.R"                                
    [21] "Tutorial.qmd"                               

``` r
file.exists("C:\\Users\\John\\oneDrive - Pacific Crest Real Estate\\Documents\\pan-European_classification\\data")
```

    [1] TRUE

``` r
normalizePath("C:\\Users\\John\\oneDrive - Pacific Crest Real Estate\\Documents\\pan-European_classification\\data", mustWork = FALSE)
```

    [1] "C:\\Users\\John\\OneDrive - Pacific Crest Real Estate\\Documents\\pan-European_classification\\data"

``` r
# read my data 
library(dplyr)
```

    Attaching package: 'dplyr'

    The following objects are masked from 'package:stats':

        filter, lag

    The following objects are masked from 'package:base':

        intersect, setdiff, setequal, union

``` r
library(readr)

lithics <- read.csv("data/outlines_AR_fac_artefactnames_w_metric_measures.csv")


lithics %>%
  select(TaxUnit, Timeslice, Timeslice_range_from, Timeslice_range_to,
         Region, Site, Long, Lat, ToolClass) %>%
  slice(1:5)
```

       TaxUnit Timeslice Timeslice_range_from Timeslice_range_to Region      Site
    1 LEpigrav       TS1                    1                  1    ASH Esztergom
    2 LEpigrav       TS1                    1                  1    ASH Esztergom
    3 LEpigrav       TS1                    1                  1    ASH Esztergom
    4 LEpigrav       TS1                    1                  1    ASH Esztergom
    5 LEpigrav       TS1                    1                  1    ASH Esztergom
          Long     Lat ToolClass
    1 18.74034 47.7857        AR
    2 18.74034 47.7857        AR
    3 18.74034 47.7857        AR
    4 18.74034 47.7857        AR
    5 18.74034 47.7857        AR

The key variables I need to test my hypothesis are site, artifact type,
and timeslice. Testing these three variable will allow me to analyze the
time and location of an artifact. The location where the oldest artifact
of that type is found will tell me where it might have originated. The
weakest link is region because site will tell us a more specific region
anyways. I can’t think of any more variables I might need, the dataset
contains a large amount of information.

A first look without machine learning

``` r
library(tidyverse)
```

    Warning: package 'ggplot2' was built under R version 4.6.2

    ── Attaching core tidyverse packages ──────────────────────── tidyverse 2.0.0 ──
    ✔ forcats   1.0.1     ✔ stringr   1.6.0
    ✔ ggplot2   4.0.5     ✔ tibble    3.3.1
    ✔ lubridate 1.9.5     ✔ tidyr     1.3.2
    ✔ purrr     1.2.2     
    ── Conflicts ────────────────────────────────────────── tidyverse_conflicts() ──
    ✖ dplyr::filter() masks stats::filter()
    ✖ dplyr::lag()    masks stats::lag()
    ℹ Use the conflicted package (<http://conflicted.r-lib.org/>) to force all conflicts to become errors

``` r
unique(lithics$ToolClass)
```

    [1] "AR" "D" 

``` r
unique(lithics$TaxUnit)
```

     [1] "LEpigrav" "AzilTECE" "LPal"     "AzilTSG"  "REpigrav" "Mag"     
     [7] "Feder"    "EpiAhr"   "ABPFeder" "EpiMag"   "ABPTishn" "Meso"    
    [13] "FMag"     "UMag"     "EMag"     "PAzil"    "EAzil"    "Sauv"    
    [19] "LAzil"    "Ham"      "Ahr"      "Brom"     "Swid"     "Bell"    
    [25] "Hav"      "Magle"    "ESauv"    "Kam"      "Wito"     "Perst"   
    [31] "Wolk"     "Plu"      "SwidAhr"  "LMagTKE"  "TransMag" "Fuerst"  
    [37] "Atzen"    "BeurA"    "EMeso"    "ELab"     "LLab"     "Cres"    
    [43] "HFeder"   "AFeder"   "FBT"     

``` r
## asked AI to create the code below:
library(tidyverse)

lithics <- read.csv("data/outlines_AR_fac_artefactnames_w_metric_measures.csv")

lithics_sub <- lithics %>%
  mutate(Trait = case_when(
    TaxUnit %in% c("Ahr", "Swid", "Brom") ~ "Tanged points",
    TaxUnit %in% c("Feder", "ABPFeder", "HFeder", "AFeder") ~ "Zinken",
    TaxUnit %in% c("Sauv", "ESauv", "Meso", "EMeso", "Magle") ~ "Geometric microliths",
    TRUE ~ NA_character_
  )) %>%
  drop_na(Trait, Long, Lat, Timeslice)

world_map <- map_data("world")

ggplot() +
  geom_polygon(data = world_map, aes(x = long, y = lat, group = group),
               fill = "grey95", colour = "grey70") +
  geom_point(data = lithics_sub, aes(x = Long, y = Lat, color = Timeslice),
             size = 2, alpha = 0.8) +
  coord_fixed(xlim = c(-10, 40), ylim = c(35, 60)) +
  facet_wrap(~ Trait) +
  scale_color_viridis_d(name = "Time Period") +
  labs(
    title = "Spatial-Temporal Distribution of Toolkit Traits Across Late Glacial Europe",
    subtitle = "Faceted by trait type, coloured by time period",
    x = "Longitude", y = "Latitude"
  ) +
  theme_minimal()
```

![](README_files/figure-commonmark/unnamed-chunk-4-1.png)

``` r
unique(lithics$Timeslice)
```

    [1] "TS1"  "TS2"  "TS23" "TS24" "TS34" "TS4"  "TS3"  "TS12" "TS13"

Figure 1 shows the time period and location distribution of the three
types of lithics arranged on a map. The timeslices are arranged in 1000
year intervals between 15-11 ka BP. TS12 means timeslices 1-2 and TS13
means timesclices 1-3.This figure shows that geometric microliths spread
the furthest out of all toolkits in TS4. The two TS3 points in spain of
the geometric microlith graph shows that’s where this tool kit was
likely invented and then spread from there. It also shows that Zinken
was most present in TS1, TS2, and TS3 but not in TS4. It also shows a
pattern of movement to the West because older Zinken tools were found
near Denmark and then more younger Zinken were found in the UK The
Tanged points map shows that there were seen in both Denmark and up
towards Latvia and then seen later in TS4 in between the two. This could
suggest independent invention of Tanged points tool. To further analyze
this dataset I can use ML to identify regions where toolkit traits shift
over time using the length and weight columns. This might tell us wht
the tool originated like and how it changes as it moves across space.
This would help us answer the question if tanged points were
individually invented.

Predictions

My expected output will look like a FAMD factor map or a cluster plot.
My benchmark will be a null model that randomly relabels the timescale
for each point, 1,000 times. If my hypothesis is correct, the
correlation in the benchmark model will be very low while the
correlation in my model will be higher. If my null hypothesis is correct
then both the benchmark and my analysis will have a low correlation. If
my alternative explanation is correct then the benchmark and my analysis
will show low correlation.

Methods

I will use a random forest classifier with the randomforest package to
predict cultural lables based off a pricipal component analysis using
Momocs on shape variables. Reide et al. (2024) uses a similar workflow
on this dataset, pairing it with a single tree version of a random
forest to test whether culture names across Europe are supported by
toolkits, technology, and armeture shape. In Reide et al., they find
that Brommean did not hold up as an individual unit. In my study, I will
be following up on findings from Riede et al(2024). My input variables
are the principal component scores that capture 95% of shape variation
from the outline dataset in the armature file, and my label is TaxUnit
restricted to six groups used for training and testing (Brommean,
Ahrensburgian, Swiderian, Federmesser, and Hamburgian, Havelte (598
armatures)) and two contested groups (Epi-Ahrensburgian, and
Swiderian-Ahrensburgian(268 armatures)) held out and classified
afterwards.The measurements for the artefacts are already centered and
scaled so they have already been pre-processed. For validation, I use
five-fold cross-validation with folds assigned by the site column, so
armatures from one site don’t appear in both training and test data. My
benchmark metric is 33% because always guessing the largest group
(federmesser) would result in a score of 33%.

Dataset Hussain, Shumon T., et. al (2023) A Pan-European Dataset
Revealing Variability in Lithic Technology, Toolkits, and Artefact
Shapes ~ 15-11 Kya’ (version 0.1.1) \[data set\]. Sci Data 10.
https://doi.org/10.5281/zenodo.7940337

Results

I used Claude Fable 5.2 to generate code for this analysis. I the asked
claude to give me a promt to enter into opencode to generate the same
code into Rstudio for my analysis.

``` r
set.seed(1511)
```

``` r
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
```

    Registered S3 method overwritten by 'ecodist':
      method   from 
      dim.dist proxy

``` r
library(tidyverse)
library(sf)
```

    Warning: package 'sf' was built under R version 4.6.2

    Linking to GEOS 3.14.1, GDAL 3.12.1, PROJ 9.7.1; sf_use_s2() is TRUE

``` r
library(vegan)
```

    Warning: package 'vegan' was built under R version 4.6.2

    Loading required package: permute

    Warning: package 'permute' was built under R version 4.6.2

``` r
library(randomForest)
```

    randomForest 4.7-1.2

    Type rfNews() to see new features/changes/bug fixes.

    Attaching package: 'randomForest'

    The following object is masked from 'package:ggplot2':

        margin

    The following object is masked from 'package:dplyr':

        combine

``` r
library(Momocs)
```

    Attaching package: 'Momocs'

    The following object is masked from 'package:randomForest':

        combine

    The following object is masked from 'package:tidyr':

        chop

    The following objects are masked from 'package:dplyr':

        arrange, combine, filter, mutate, rename, sample_frac, sample_n,
        select, slice

    The following object is masked from 'package:stats':

        filter

``` r
library(rnaturalearth)
```

    Warning: package 'rnaturalearth' was built under R version 4.6.2

``` r
library(rnaturalearthdata)
```

    Warning: package 'rnaturalearthdata' was built under R version 4.6.2

    Attaching package: 'rnaturalearthdata'

    The following object is masked from 'package:rnaturalearth':

        countries110

``` r
library(ggspatial)
```

    Warning: package 'ggspatial' was built under R version 4.6.2

``` r
library(patchwork)
library(geosphere)
```

    Warning: package 'geosphere' was built under R version 4.6.2

``` r
library(ecodist)
```

    Warning: package 'ecodist' was built under R version 4.6.2

    Attaching package: 'ecodist'

    The following objects are masked from 'package:vegan':

        mantel, pco

``` r
# ---- Paths ----
data_dir <- "1511NAC_Dataset/1511NAC_Dataset"
site_file <- file.path(data_dir, "MASTERTABLE_v7_all_revised_sites_with_outline_siteID.csv")
outline_file <- file.path(data_dir, "outlines/outlines_AR_centered_w_metric_measures.RDS")
out_fig <- "output/figures"
out_tab <- "output/tables"
dir.create(out_fig, recursive = TRUE, showWarnings = FALSE)
dir.create(out_tab, recursive = TRUE, showWarnings = FALSE)
```

``` r
# ---- Target groups ----
site_groups <- c("Brommean", "Ahrensburgian", "Swiderian", "Federmesser",
                 "Hamburgian", "Havelte", "Epi-Ahrensburgian", "Swiderian-Ahrensburgian")
```

``` r
# Outline labels (short codes)
outline_groups_train <- c("Brom", "Ahr", "Swid", "Feder", "Ham", "Hav")
outline_groups_predict <- c("EpiAhr", "SwidAhr")
outline_groups_all <- c(outline_groups_train, outline_groups_predict)
```

# ============================================================

# PART 1: SITE GEOGRAPHIC & CHRONOLOGICAL DISTRIBUTION

# ============================================================

``` r
cat("\n========== PART 1: SITE DISTRIBUTION ==========\n")
```

    ========== PART 1: SITE DISTRIBUTION ==========

``` r
sites <- read.csv(site_file)
sites_sub <- sites %>% filter(TaxUnit %in% site_groups)
```

``` r
# ---- Counts by group, region, time slice ----
cat("\n--- Site counts by TaxUnit ---\n")
```

    --- Site counts by TaxUnit ---

``` r
counts_taxunit <- sites_sub %>% count(TaxUnit) %>% arrange(desc(n))
print(counts_taxunit)
```

                      TaxUnit  n
    1                Brommean 27
    2             Federmesser 16
    3               Swiderian 16
    4       Epi-Ahrensburgian 11
    5           Ahrensburgian 10
    6                 Havelte  9
    7              Hamburgian  8
    8 Swiderian-Ahrensburgian  6

``` r
write.csv(counts_taxunit, file.path(out_tab, "site_counts_by_taxunit.csv"), row.names = FALSE)
```

``` r
cat("\n--- Site counts by Macro_region ---\n")
```

    --- Site counts by Macro_region ---

``` r
counts_region <- sites_sub %>% count(Macro_region) %>% arrange(desc(n))
print(counts_region)
```

                          Macro_region  n
    1                           Poland 31
    2             Southern Scandinavia 28
    3                        Lithuania 17
    4                 Northern Germany 14
    5 Belgium and Southern Netherlands 12
    6             Britain and Scotland  1

``` r
write.csv(counts_region, file.path(out_tab, "site_counts_by_region.csv"), row.names = FALSE)
```

``` r
cat("\n--- Site counts by Timeslice ---\n")
```

    --- Site counts by Timeslice ---

``` r
counts_timeslice <- sites_sub %>% count(Timeslice) %>% arrange(Timeslice)
print(counts_timeslice)
```

      Timeslice  n
    1         1 11
    2         2 21
    3         3 32
    4         4 34
    5        12  1
    6        23  1
    7       123  3

``` r
write.csv(counts_timeslice, file.path(out_tab, "site_counts_by_timeslice.csv"), row.names = FALSE)
```

``` r
cat("\n--- Site counts by TaxUnit x Macro_region ---\n")
```

    --- Site counts by TaxUnit x Macro_region ---

``` r
counts_tx_reg <- sites_sub %>% count(TaxUnit, Macro_region) %>% arrange(TaxUnit, desc(n))
print(as.data.frame(counts_tx_reg))
```

                       TaxUnit                     Macro_region  n
    1            Ahrensburgian             Southern Scandinavia  5
    2            Ahrensburgian                 Northern Germany  4
    3            Ahrensburgian                        Lithuania  1
    4                 Brommean             Southern Scandinavia 11
    5                 Brommean                           Poland  8
    6                 Brommean                        Lithuania  6
    7                 Brommean                 Northern Germany  2
    8        Epi-Ahrensburgian Belgium and Southern Netherlands  7
    9        Epi-Ahrensburgian                           Poland  4
    10             Federmesser             Southern Scandinavia  6
    11             Federmesser Belgium and Southern Netherlands  5
    12             Federmesser                 Northern Germany  4
    13             Federmesser                        Lithuania  1
    14              Hamburgian                        Lithuania  3
    15              Hamburgian                           Poland  3
    16              Hamburgian                 Northern Germany  2
    17                 Havelte             Southern Scandinavia  6
    18                 Havelte                 Northern Germany  2
    19                 Havelte             Britain and Scotland  1
    20               Swiderian                           Poland 10
    21               Swiderian                        Lithuania  6
    22 Swiderian-Ahrensburgian                           Poland  6

``` r
write.csv(counts_tx_reg, file.path(out_tab, "site_counts_taxunit_x_region.csv"), row.names = FALSE)
```

``` r
cat("\n--- Site counts by TaxUnit x Timeslice ---\n")
```

    --- Site counts by TaxUnit x Timeslice ---

``` r
counts_tx_ts <- sites_sub %>% count(TaxUnit, Timeslice) %>% arrange(TaxUnit, Timeslice)
print(as.data.frame(counts_tx_ts))
```

                       TaxUnit Timeslice  n
    1            Ahrensburgian         3  5
    2            Ahrensburgian         4  5
    3                 Brommean         2  4
    4                 Brommean         3 23
    5        Epi-Ahrensburgian         3  4
    6        Epi-Ahrensburgian         4  7
    7              Federmesser         2 12
    8              Federmesser        23  1
    9              Federmesser       123  3
    10              Hamburgian         1  5
    11              Hamburgian         2  3
    12                 Havelte         1  6
    13                 Havelte         2  2
    14                 Havelte        12  1
    15               Swiderian         4 16
    16 Swiderian-Ahrensburgian         4  6

``` r
write.csv(counts_tx_ts, file.path(out_tab, "site_counts_taxunit_x_timeslice.csv"), row.names = FALSE)
```

``` r
# ---- Map 1: Sites coloured by group ----
world <- ne_countries(scale = "medium", returnclass = "sf") %>%
  st_crop(xmin = -12, xmax = 35, ymin = 35, ymax = 62)
```

    Warning: attribute variables are assumed to be spatially constant throughout
    all geometries

``` r
p_map1 <- ggplot() +
  geom_sf(data = world, fill = "grey95", colour = "grey70") +
  geom_point(data = sites_sub, aes(x = Long, y = Lat, colour = TaxUnit), size = 1.5, alpha = 0.8) +
  coord_sf(xlim = c(-12, 35), ylim = c(35, 62)) +
  scale_colour_brewer(palette = "Set1", name = "Culture group") +
  labs(title = "Final Palaeolithic sites by culture group",
       x = "Longitude", y = "Latitude") +
  theme_minimal() +
  theme(legend.position = "right")
```

``` r
ggsave(file.path(out_fig, "part1_map_by_group.png"), p_map1, width = 10, height = 8, dpi = 300)
```

``` r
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
```

``` r
ggsave(file.path(out_fig, "part1_map_by_group_facet_timeslice.png"), p_map2, width = 12, height = 10, dpi = 300)
```

``` r
# ---- Mean centre and spread per group ----
cat("\n--- Mean centre and spread (great-circle distance) per group ---\n")
```

    --- Mean centre and spread (great-circle distance) per group ---

``` r
mean_centres <- sites_sub %>%
  group_by(TaxUnit) %>%
  summarise(
    mean_long = mean(Long, na.rm = TRUE),
    mean_lat = mean(Lat, na.rm = TRUE),
    n_sites = n(),
    .groups = "drop"
  )
```

``` r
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
```

    # A tibble: 8 × 5
      TaxUnit                 mean_long mean_lat n_sites spread_km
      <chr>                       <dbl>    <dbl>   <int>     <dbl>
    1 Ahrensburgian               12.1      54.6      10      200.
    2 Brommean                    15.6      54.4      27      356.
    3 Epi-Ahrensburgian            9.33     51.9      11      385.
    4 Federmesser                  9.68     53.4      16      313.
    5 Hamburgian                  17.9      53.3       8      351.
    6 Havelte                      8.21     55.1       9      175.
    7 Swiderian                   22.1      52.5      16      215.
    8 Swiderian-Ahrensburgian     18.6      51.9       6      181.

``` r
write.csv(mean_centres, file.path(out_tab, "part1_mean_centres_spread.csv"), row.names = FALSE)
```

``` r
# ---- PERMANOVA on great-circle distance by group ----
cat("\n--- PERMANOVA (adonis2) on great-circle distance by group ---\n")
```

    --- PERMANOVA (adonis2) on great-circle distance by group ---

``` r
# Use site-level coordinates (one row per site)
site_coords <- sites_sub %>% select(Key_site, TaxUnit, Long, Lat) %>% distinct(Key_site, .keep_all = TRUE)
# Great-circle distance matrix
gc_dist_mat <- distm(site_coords[, c("Long", "Lat")], fun = distHaversine) / 1000  # km
rownames(gc_dist_mat) <- site_coords$Key_site
colnames(gc_dist_mat) <- site_coords$Key_site
```

``` r
# Convert to dist object for vegan
gc_dist <- as.dist(gc_dist_mat)
```

``` r
adonis_res <- adonis2(gc_dist ~ TaxUnit, data = site_coords, permutations = 999, method = "euclidean")
print(adonis_res)
```

    Permutation test for adonis under reduced model
    Permutation: free
    Number of permutations: 999

    adonis2(formula = gc_dist ~ TaxUnit, data = site_coords, permutations = 999, method = "euclidean")
             Df SumOfSqs      R2      F Pr(>F)    
    Model     7 10009420 0.46924 10.483  0.001 ***
    Residual 83 11321540 0.53076                  
    Total    90 21330960 1.00000                  
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

``` r
write.csv(as.data.frame(adonis_res), file.path(out_tab, "part1_permanova.csv"))
```

``` r
# ---- Betadisper (homogeneity of dispersions) ----
cat("\n--- Betadisper (homogeneity of multivariate dispersions) ---\n")
```

    --- Betadisper (homogeneity of multivariate dispersions) ---

``` r
bd <- betadisper(gc_dist, site_coords$TaxUnit)
```

    Warning in betadisper(gc_dist, site_coords$TaxUnit): some squared distances are
    negative and changed to zero

``` r
print(bd)
```

        Homogeneity of multivariate dispersions
        squared User-supplied distance

    Call: betadisper(d = gc_dist, group = site_coords$TaxUnit)

    No. of Positive Eigenvalues: 5
    No. of Negative Eigenvalues: 3

    Average distance to median:
              Ahrensburgian                Brommean       Epi-Ahrensburgian 
                      198.5                   336.1                   281.7 
                Federmesser              Hamburgian                 Havelte 
                      326.2                   339.4                   175.9 
                  Swiderian Swiderian-Ahrensburgian 
                      253.9                   176.0 

    Eigenvalues for PCoA axes:
         PCoA1      PCoA2      PCoA3      PCoA4      PCoA5      PCoA6      PCoA7 
     1.783e+07  3.507e+06  3.434e+03  5.364e+00  1.268e+00 -2.033e+00 -1.552e+03 
         PCoA8 
    -7.351e+03 

``` r
anova_bd <- anova(bd)
print(anova_bd)
```

    Analysis of Variance Table

    Response: Distances
              Df  Sum Sq Mean Sq F value Pr(>F)
    Groups     7  336962   48137  0.8302 0.5652
    Residuals 83 4812717   57985               

``` r
# Permutation test for betadisper
set.seed(1511)
perm_bd <- permutest(bd, permutations = 999)
print(perm_bd)
```

    Permutation test for homogeneity of multivariate dispersions
    Permutation: free
    Number of permutations: 999

    Response: Distances
              Df  Sum Sq Mean Sq      F N.Perm Pr(>F)
    Groups     7  336962   48137 0.8302    999  0.555
    Residuals 83 4812717   57985                     

``` r
bd_results <- list(
  betadisper = bd,
  anova = anova_bd,
  permutest = perm_bd
)
saveRDS(bd_results, file.path(out_tab, "part1_betadisper.rds"))
```

``` r
# Tukey HSD for pairwise
tukey_bd <- TukeyHSD(bd)
print(tukey_bd)
```

      Tukey multiple comparisons of means
        95% family-wise confidence level

    Fit: aov(formula = distances ~ group, data = df)

    $group
                                                      diff       lwr      upr
    Brommean-Ahrensburgian                     137.6389645 -151.9535 427.2315
    Epi-Ahrensburgian-Ahrensburgian             83.2195740 -260.8266 427.2658
    Federmesser-Ahrensburgian                  127.7827249 -192.1361 447.7016
    Hamburgian-Ahrensburgian                   140.9483449 -222.8992 504.7959
    Havelte-Ahrensburgian                      -22.5755748 -399.9313 354.7801
    Swiderian-Ahrensburgian                     55.4461556 -274.7401 385.6324
    Swiderian-Ahrensburgian-Ahrensburgian      -22.4327826 -440.0890 395.2234
    Epi-Ahrensburgian-Brommean                 -54.4193904 -333.0480 224.2093
    Federmesser-Brommean                        -9.8562395 -258.0784 238.3659
    Hamburgian-Brommean                          3.3093804 -299.4301 306.0488
    Havelte-Brommean                          -160.2145392 -479.0616 158.6326
    Swiderian-Brommean                         -82.1928088 -343.5146 179.1290
    Swiderian-Ahrensburgian-Brommean          -160.0717470 -525.7258 205.5823
    Federmesser-Epi-Ahrensburgian               44.5631509 -265.4662 354.5925
    Hamburgian-Epi-Ahrensburgian                57.7287709 -297.4545 412.9120
    Havelte-Epi-Ahrensburgian                 -105.7951488 -474.8039 263.2136
    Swiderian-Epi-Ahrensburgian                -27.7734184 -348.3870 292.8402
    Swiderian-Ahrensburgian-Epi-Ahrensburgian -105.6523566 -515.7826 304.4779
    Hamburgian-Federmesser                      13.1656200 -318.7010 345.0322
    Havelte-Federmesser                       -150.3582997 -496.9816 196.2650
    Swiderian-Federmesser                      -72.3365693 -366.9098 222.2366
    Swiderian-Ahrensburgian-Federmesser       -150.2155075 -540.3272 239.8962
    Havelte-Hamburgian                        -163.5239197 -551.0606 224.0128
    Swiderian-Hamburgian                       -85.5021893 -427.2774 256.2730
    Swiderian-Ahrensburgian-Hamburgian        -163.3811275 -590.2583 263.4960
    Swiderian-Havelte                           78.0217304 -278.0999 434.1434
    Swiderian-Ahrensburgian-Havelte              0.1427922 -438.3049 438.5905
    Swiderian-Ahrensburgian-Swiderian          -77.8789382 -476.4539 320.6960
                                                  p adj
    Brommean-Ahrensburgian                    0.8168448
    Epi-Ahrensburgian-Ahrensburgian           0.9949760
    Federmesser-Ahrensburgian                 0.9167072
    Hamburgian-Ahrensburgian                  0.9283756
    Havelte-Ahrensburgian                     0.9999996
    Swiderian-Ahrensburgian                   0.9995119
    Swiderian-Ahrensburgian-Ahrensburgian     0.9999998
    Epi-Ahrensburgian-Brommean                0.9986947
    Federmesser-Brommean                      1.0000000
    Hamburgian-Brommean                       1.0000000
    Havelte-Brommean                          0.7708035
    Swiderian-Brommean                        0.9763367
    Swiderian-Ahrensburgian-Brommean          0.8718375
    Federmesser-Epi-Ahrensburgian             0.9998261
    Hamburgian-Epi-Ahrensburgian              0.9996064
    Havelte-Epi-Ahrensburgian                 0.9860745
    Swiderian-Epi-Ahrensburgian               0.9999945
    Swiderian-Ahrensburgian-Epi-Ahrensburgian 0.9926245
    Hamburgian-Federmesser                    1.0000000
    Havelte-Federmesser                       0.8770506
    Swiderian-Federmesser                     0.9944883
    Swiderian-Ahrensburgian-Federmesser       0.9304981
    Havelte-Hamburgian                        0.8917627
    Swiderian-Hamburgian                      0.9938255
    Swiderian-Ahrensburgian-Hamburgian        0.9325755
    Swiderian-Havelte                         0.9972872
    Swiderian-Ahrensburgian-Havelte           1.0000000
    Swiderian-Ahrensburgian-Swiderian         0.9986912

``` r
write.csv(as.data.frame(tukey_bd$group), file.path(out_tab, "part1_betadisper_tukey.csv"))
```

``` r
cat("\n========== PART 1 COMPLETE ==========\n")
```

    ========== PART 1 COMPLETE ==========

# ============================================================

# PART 2: OUTLINE SHAPE ANALYSIS & RANDOM FOREST

# ============================================================

``` r
cat("\n========== PART 2: OUTLINE SHAPE & RANDOM FOREST ==========\n")
```

    ========== PART 2: OUTLINE SHAPE & RANDOM FOREST ==========

``` r
outlines <- readRDS(outline_file)
```

``` r
# ---- Subset to eight labels ----
cat("\n--- Subsetting outlines to target groups ---\n")
```

    --- Subsetting outlines to target groups ---

``` r
out_sub <- filter(outlines, TaxUnit %in% outline_groups_all)
cat("Total outlines:", length(out_sub), "\n")
```

    Total outlines: 866 

``` r
print(table(out_sub$fac$TaxUnit))
```

        Ahr    Brom  EpiAhr   Feder     Ham     Hav    Swid SwidAhr 
         75     148     227     197      90      43      45      41 

``` r
# Verify expected counts
expected <- c(Brom = 148, Ahr = 75, Swid = 45, Feder = 197, Ham = 90, Hav = 43,
              EpiAhr = 227, SwidAhr = 41)
actual <- table(out_sub$fac$TaxUnit)[outline_groups_all]
cat("\n--- Count verification ---\n")
```

    --- Count verification ---

``` r
print(rbind(Expected = expected, Actual = actual))
```

             Brom Ahr Swid Feder Ham Hav EpiAhr SwidAhr
    Expected  148  75   45   197  90  43    227      41
    Actual    148  75   45   197  90  43    227      41

``` r
if (!all(expected == actual)) {
  warning("Outline counts differ from expected! Stopping.")
  stop("Counts differ - check data.")
}
```

``` r
# ---- Plot raw outlines by group (panel) ----
cat("\n--- Plotting raw outlines by group ---\n")
```

    --- Plotting raw outlines by group ---

``` r
png(file.path(out_fig, "part2_raw_outlines_panel.png"), width = 1200, height = 900, res = 300)
panel(out_sub, fac = "TaxUnit", names = TRUE, cex = 0.3)
dev.off()
```

    png 
      2 

``` r
# ---- Center, scale, efourier ----
cat("\n--- Centering, scaling, and EFA ---\n")
```

    --- Centering, scaling, and EFA ---

``` r
out_sub <- coo_center(out_sub)
out_sub <- coo_scale(out_sub)
```

``` r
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
```

    Harmonics for 99.9% power: 75 

``` r
# Re-run with determined harmonics
efa <- efourier(out_sub, nb.h = nharm_999, norm = FALSE)
```

``` r
# ---- PCA ----
cat("\n--- PCA on Fourier coefficients ---\n")
```

    --- PCA on Fourier coefficients ---

``` r
pca <- PCA(efa)
# PCs reaching 95% cumulative variance
cumvar <- cumsum(pca$eig) / sum(pca$eig)
npc_95 <- which(cumvar >= 0.95)[1]
cat("PCs for 95% cumulative variance:", npc_95, "\n")
```

    PCs for 95% cumulative variance: 7 

``` r
cat("Cumulative variance at that PC:", round(cumvar[npc_95] * 100, 2), "%\n")
```

    Cumulative variance at that PC: 95.66 %

``` r
pca_scores <- as.data.frame(pca$x[, 1:npc_95, drop = FALSE])
pca_scores$TaxUnit <- out_sub$fac$TaxUnit
pca_scores$Site <- out_sub$fac$Site
pca_scores$Region <- out_sub$fac$Region
pca_scores$Timeslice <- out_sub$fac$Timeslice
pca_scores$length_cm <- out_sub$fac$length_cm
pca_scores$width_cm <- out_sub$fac$width_cm
```

``` r
# ---- Plot PC1 vs PC2 by group ----
cat("\n--- Plotting PC1 vs PC2 ---\n")
```

    --- Plotting PC1 vs PC2 ---

``` r
p_pc12 <- ggplot(pca_scores, aes(x = PC1, y = PC2, colour = TaxUnit)) +
  geom_point(size = 1.5, alpha = 0.7) +
  scale_colour_brewer(palette = "Set1", name = "Group") +
  labs(title = "PCA of armature outlines (EFA): PC1 vs PC2",
       x = paste0("PC1 (", round(pca$eig[1] / sum(pca$eig) * 100, 1), "%)"),
       y = paste0("PC2 (", round(pca$eig[2] / sum(pca$eig) * 100, 1), "%)")) +
  theme_minimal() +
  theme(legend.position = "right")
ggsave(file.path(out_fig, "part2_pca_pc1_pc2.png"), p_pc12, width = 9, height = 7, dpi = 300)
```

``` r
# ---- PCA Biplot (observations + top loadings) ----
cat("\n--- Plotting PCA Biplot ---\n")
```

    --- Plotting PCA Biplot ---

``` r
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
```

``` r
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
```

``` r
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
```

``` r
# ---- PC shape contributions (manual) ----
cat("\n--- PC shape contributions ---\n")
```

    --- PC shape contributions ---

``` r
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
```

    PC 1 SD range: -0.3047304 0.3047304 
    PC 2 SD range: -0.2942495 0.2942495 
    PC 3 SD range: -0.1151656 0.1151656 
    PC 4 SD range: -0.1105645 0.1105645 
    PC 5 SD range: -0.08517828 0.08517828 
    PC 6 SD range: -0.06814913 0.06814913 
    PC 7 SD range: -0.06198786 0.06198786 

``` r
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
```

    Note: PCcontrib() from Momocs has dplyr compatibility issue; generated summary plot instead.

# ============================================================

# RANDOM FOREST: 6 training classes

# ============================================================

``` r
cat("\n--- Random Forest: 6 training classes ---\n")
```

    --- Random Forest: 6 training classes ---

``` r
train_data <- pca_scores %>% filter(TaxUnit %in% outline_groups_train)
train_data$TaxUnit <- factor(train_data$TaxUnit, levels = outline_groups_train)
cat("Training rows:", nrow(train_data), "\n")
```

    Training rows: 598 

``` r
print(table(train_data$TaxUnit))
```

     Brom   Ahr  Swid Feder   Ham   Hav 
      148    75    45   197    90    43 

``` r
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
```

``` r
# Verify no site appears in multiple folds
site_fold_check <- train_data %>% select(Site, TaxUnit, fold) %>% distinct() %>%
  count(Site, TaxUnit) %>% filter(n > 1)
if (nrow(site_fold_check) > 0) {
  warning("Some sites appear in multiple folds!")
  print(site_fold_check)
}
```

``` r
# ---- 5-fold CV with strata and sampsize for class balance ----
# Class sizes
class_sizes <- table(train_data$TaxUnit)
min_size <- min(class_sizes)
# Total sampsize = min_size * n_classes for balanced sampling
total_sampsize <- min_size * length(class_sizes)

cat("Class sizes:", class_sizes, "\n")
```

    Class sizes: 148 75 45 197 90 43 

``` r
cat("Total sampsize:", total_sampsize, "\n")
```

    Total sampsize: 258 

``` r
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
```

    Fold 1 ...
    Fold 2 ...
    Fold 3 ...
    Fold 4 ...
    Fold 5 ...

``` r
cv_pred_all <- unlist(cv_preds)
cv_truth_all <- unlist(cv_truth)
```

``` r
# ---- Confusion matrix ----
cm <- table(Predicted = cv_pred_all, Actual = cv_truth_all)
cat("\n--- Confusion matrix (CV) ---\n")
```

    --- Confusion matrix (CV) ---

``` r
print(cm)
```

             Actual
    Predicted Brom Ahr Swid Feder Ham Hav
        Brom    59  31   12    27  23  11
        Ahr     12  12    9     4   5   3
        Swid     1   3    7     1   3   3
        Feder   56  23    9   153  29  11
        Ham     13   5    7    10  29   2
        Hav      7   1    1     2   1  13

``` r
write.csv(as.data.frame.matrix(cm), file.path(out_tab, "part2_rf_cv_confusion_matrix.csv"))
```

``` r
# Per-class recall (sensitivity)
recall <- diag(cm) / rowSums(cm)
cat("\n--- Per-class recall ---\n")
```

    --- Per-class recall ---

``` r
print(round(recall, 4))
```

      Brom    Ahr   Swid  Feder    Ham    Hav 
    0.3620 0.2667 0.3889 0.5445 0.4394 0.5200 

``` r
# Overall accuracy
overall_acc <- sum(diag(cm)) / sum(cm)
cat("\nOverall accuracy:", round(overall_acc, 4), "(baseline 0.333)\n")
```

    Overall accuracy: 0.4565 (baseline 0.333)

``` r
# Balanced accuracy (mean recall)
balanced_acc <- mean(recall)
cat("Balanced accuracy:", round(balanced_acc, 4), "(baseline 0.167)\n")
```

    Balanced accuracy: 0.4202 (baseline 0.167)

``` r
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
```

``` r
# ---- Second model: adding length_cm and width_cm ----
cat("\n--- Random Forest with length_cm and width_cm ---\n")
```

    --- Random Forest with length_cm and width_cm ---

``` r
train_data_metric <- train_data %>%
  filter(!is.na(length_cm) & !is.na(width_cm))
dropped <- nrow(train_data) - nrow(train_data_metric)
cat("Rows dropped (missing length/width):", dropped, "\n")
```

    Rows dropped (missing length/width): 117 

``` r
cat("Remaining rows:", nrow(train_data_metric), "\n")
```

    Remaining rows: 481 

``` r
print(table(train_data_metric$TaxUnit))
```

     Brom   Ahr  Swid Feder   Ham   Hav 
      146    62    43   106    90    34 

``` r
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
```

    Fold 1 ...
    Fold 2 ...
    Fold 3 ...
    Fold 4 ...
    Fold 5 ...

``` r
cv_pred_all_m <- unlist(cv_preds_m)
cv_truth_all_m <- unlist(cv_truth_m)

cm_m <- table(Predicted = cv_pred_all_m, Actual = cv_truth_all_m)
cat("\n--- Confusion matrix (CV, with metrics) ---\n")
```

    --- Confusion matrix (CV, with metrics) ---

``` r
print(cm_m)
```

             Actual
    Predicted Brom Ahr Swid Feder Ham Hav
        Brom    71  14   16    39  28   5
        Ahr      9  19    4     7   7   2
        Swid     5   6    8     3   9   0
        Feder   39  12    5    44  12   4
        Ham     21   8    9    13  34   3
        Hav      1   3    1     0   0  20

``` r
write.csv(as.data.frame.matrix(cm_m), file.path(out_tab, "part2_rf_cv_confusion_matrix_with_metrics.csv"))

recall_m <- diag(cm_m) / rowSums(cm_m)
cat("\n--- Per-class recall (with metrics) ---\n")
```

    --- Per-class recall (with metrics) ---

``` r
print(round(recall_m, 4))
```

      Brom    Ahr   Swid  Feder    Ham    Hav 
    0.4104 0.3958 0.2581 0.3793 0.3864 0.8000 

``` r
overall_acc_m <- sum(diag(cm_m)) / sum(cm_m)
balanced_acc_m <- mean(recall_m)
cat("\nOverall accuracy:", round(overall_acc_m, 4), "(baseline 0.333)\n")
```

    Overall accuracy: 0.4075 (baseline 0.333)

``` r
cat("Balanced accuracy:", round(balanced_acc_m, 4), "(baseline 0.167)\n")
```

    Balanced accuracy: 0.4383 (baseline 0.167)

``` r
cat("Rows dropped:", dropped, "\n")
```

    Rows dropped: 117 

``` r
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
```

``` r
# ---- Permutation test: shuffle labels at site level, 200 permutations ----
cat("\n--- Permutation test (200 permutations, site-level label shuffle) ---\n")
```

    --- Permutation test (200 permutations, site-level label shuffle) ---

``` r
set.seed(1511)
n_perm <- 200
perm_balanced_acc <- numeric(n_perm)
```

``` r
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
```

    Permutation 50 
    Permutation 100 
    Permutation 150 
    Permutation 200 

``` r
# p-value: proportion of permuted balanced accuracy >= observed
p_val <- mean(perm_balanced_acc >= balanced_acc, na.rm = TRUE)
cat("\nPermutation test p-value (balanced accuracy):", p_val, "\n")
```

    Permutation test p-value (balanced accuracy): 0 

``` r
cat("Observed balanced accuracy:", balanced_acc, "\n")
```

    Observed balanced accuracy: 0.4202328 

``` r
cat("Permuted mean:", mean(perm_balanced_acc, na.rm = TRUE), "\n")
```

    Permuted mean: 0.1197059 

``` r
cat("Permuted sd:", sd(perm_balanced_acc, na.rm = TRUE), "\n")
```

    Permuted sd: 0.03190154 

``` r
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
```

``` r
# ---- Final model on all 598 training outlines ----
cat("\n--- Final model on all 598 training outlines ---\n")
```

    --- Final model on all 598 training outlines ---

``` r
rf_final <- randomForest(
  TaxUnit ~ ., data = train_data %>% select(-Site, -Region, -Timeslice, -length_cm, -width_cm, -site_fold, -fold),
  ntree = 1000,
  importance = TRUE
)
print(rf_final)
```

    Call:
     randomForest(formula = TaxUnit ~ ., data = train_data %>% select(-Site,      -Region, -Timeslice, -length_cm, -width_cm, -site_fold, -fold),      ntree = 1000, importance = TRUE) 
                   Type of random forest: classification
                         Number of trees: 1000
    No. of variables tried at each split: 2

            OOB estimate of  error rate: 49.67%
    Confusion matrix:
          Brom Ahr Swid Feder Ham Hav class.error
    Brom    68  13    1    53  10   3   0.5405405
    Ahr     28  20    4    15   6   2   0.7333333
    Swid    16   6    9     7   5   2   0.8000000
    Feder   30   5    1   146  12   3   0.2588832
    Ham     24   6    2    18  40   0   0.5555556
    Hav      7   1    4    10   3  18   0.5813953

``` r
# Variable importance
imp <- importance(rf_final, type = 1)  # MeanDecreaseAccuracy
imp_df <- as.data.frame(imp)
imp_df$Variable <- rownames(imp_df)
imp_df <- imp_df %>% arrange(desc(MeanDecreaseAccuracy))
cat("\n--- Variable importance (top 20) ---\n")
```

    --- Variable importance (top 20) ---

``` r
print(head(imp_df, 20))
```

        MeanDecreaseAccuracy Variable
    PC5             40.69176      PC5
    PC7             40.15278      PC7
    PC4             36.03707      PC4
    PC2             34.64125      PC2
    PC1             33.07949      PC1
    PC3             25.07037      PC3
    PC6             15.82063      PC6

``` r
write.csv(imp_df, file.path(out_tab, "part2_rf_final_variable_importance.csv"), row.names = FALSE)
```

``` r
# Plot variable importance
png(file.path(out_fig, "part2_rf_varimp.png"), width = 800, height = 1000, res = 300)
varImpPlot(rf_final, n.var = min(30, nrow(imp_df)), main = "Random Forest Variable Importance (MeanDecreaseAccuracy)")
dev.off()
```

    png 
      2 

``` r
# ---- Predict EpiAhr and SwidAhr ----
cat("\n--- Predicting EpiAhr and SwidAhr ---\n")
```

    --- Predicting EpiAhr and SwidAhr ---

``` r
predict_data <- pca_scores %>% filter(TaxUnit %in% outline_groups_predict)
cat("Prediction rows:", nrow(predict_data), "\n")
```

    Prediction rows: 268 

``` r
print(table(predict_data$TaxUnit))
```

     EpiAhr SwidAhr 
        227      41 

``` r
preds <- predict(rf_final, predict_data %>% select(-Site, -Region, -Timeslice, -length_cm, -width_cm, -TaxUnit))
predict_data$Predicted <- preds
```

``` r
# Tabulate predictions by group and region
pred_tab_group <- predict_data %>% count(TaxUnit, Predicted) %>% arrange(TaxUnit, desc(n))
cat("\n--- Predictions by true group ---\n")
```

    --- Predictions by true group ---

``` r
print(as.data.frame(pred_tab_group))
```

      TaxUnit Predicted   n
    1  EpiAhr     Feder 101
    2  EpiAhr      Brom  52
    3  EpiAhr       Ahr  39
    4  EpiAhr       Ham  32
    5  EpiAhr       Hav   3
    6 SwidAhr      Brom  20
    7 SwidAhr     Feder   9
    8 SwidAhr       Ham   8
    9 SwidAhr       Ahr   4

``` r
write.csv(pred_tab_group, file.path(out_tab, "part2_predictions_by_group.csv"), row.names = FALSE)

pred_tab_region <- predict_data %>% count(TaxUnit, Region, Predicted) %>% arrange(TaxUnit, Region, desc(n))
cat("\n--- Predictions by true group and region ---\n")
```

    --- Predictions by true group and region ---

``` r
print(as.data.frame(pred_tab_region))
```

       TaxUnit Region Predicted  n
    1   EpiAhr     PL     Feder  7
    2   EpiAhr     PL       Ahr  6
    3   EpiAhr     PL       Ham  2
    4   EpiAhr     PL      Brom  1
    5   EpiAhr    BSN     Feder 94
    6   EpiAhr    BSN      Brom 51
    7   EpiAhr    BSN       Ahr 33
    8   EpiAhr    BSN       Ham 30
    9   EpiAhr    BSN       Hav  3
    10 SwidAhr     PL      Brom 20
    11 SwidAhr     PL     Feder  9
    12 SwidAhr     PL       Ham  8
    13 SwidAhr     PL       Ahr  4

``` r
write.csv(pred_tab_region, file.path(out_tab, "part2_predictions_by_group_region.csv"), row.names = FALSE)
```

``` r
# ---- Site-level Mantel and partial Mantel tests ----
cat("\n--- Site-level Mantel tests ---\n")
```

    --- Site-level Mantel tests ---

``` r
# Aggregate to site level: mean PC scores per site for training groups
site_shape <- train_data %>%
  group_by(Site, TaxUnit) %>%
  summarise(across(starts_with("PC"), mean), .groups = "drop")
```

``` r
# Shape distance matrix (Euclidean on PC scores)
shape_mat <- as.matrix(dist(site_shape %>% select(starts_with("PC"))))
rownames(shape_mat) <- site_shape$Site
colnames(shape_mat) <- site_shape$Site
```

``` r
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
```

``` r
# Group label matrix (0/1 same group)
group_vec <- site_shape$TaxUnit
group_mat <- outer(group_vec, group_vec, FUN = function(x, y) as.numeric(x == y))
rownames(group_mat) <- site_shape$Site
colnames(group_mat) <- site_shape$Site
```

``` r
# Convert to dist objects for vegan
shape_dist <- as.dist(shape_mat)
geo_dist <- as.dist(geo_mat)
group_dist <- as.dist(group_mat)
```

``` r
# Mantel test: shape ~ geographic
mantel_geo <- vegan::mantel(shape_dist, geo_dist, permutations = 999)
cat("\nMantel: Shape vs Geographic distance\n")
```

    Mantel: Shape vs Geographic distance

``` r
print(mantel_geo)
```

    Mantel statistic based on Pearson's product-moment correlation 

    Call:
    vegan::mantel(xdis = shape_dist, ydis = geo_dist, permutations = 999) 

    Mantel statistic r: 0.3039 
          Significance: 0.095 

    Upper quantiles of permutations (null model):
      90%   95% 97.5%   99% 
    0.285 0.491 0.536 0.619 
    Permutation: free
    Number of permutations: 999

``` r
# Mantel test: shape ~ group
mantel_group <- vegan::mantel(shape_dist, group_dist, permutations = 999)
cat("\nMantel: Shape vs Group similarity\n")
```

    Mantel: Shape vs Group similarity

``` r
print(mantel_group)
```

    Mantel statistic based on Pearson's product-moment correlation 

    Call:
    vegan::mantel(xdis = shape_dist, ydis = group_dist, permutations = 999) 

    Mantel statistic r: -0.07078 
          Significance: 0.794 

    Upper quantiles of permutations (null model):
      90%   95% 97.5%   99% 
    0.112 0.131 0.144 0.161 
    Permutation: free
    Number of permutations: 999

``` r
# Partial Mantel: shape ~ geographic | group
partial_geo <- vegan::mantel.partial(shape_dist, geo_dist, group_dist, permutations = 999)
cat("\nPartial Mantel: Shape vs Geographic | Group\n")
```

    Partial Mantel: Shape vs Geographic | Group

``` r
print(partial_geo)
```

    Partial Mantel statistic based on Pearson's product-moment correlation 

    Call:
    vegan::mantel.partial(xdis = shape_dist, ydis = geo_dist, zdis = group_dist,      permutations = 999) 

    Mantel statistic r: 0.2963 
          Significance: 0.093 

    Upper quantiles of permutations (null model):
      90%   95% 97.5%   99% 
    0.277 0.489 0.550 0.619 
    Permutation: free
    Number of permutations: 999

``` r
# Partial Mantel: shape ~ group | geographic
partial_group <- vegan::mantel.partial(shape_dist, group_dist, geo_dist, permutations = 999)
cat("\nPartial Mantel: Shape vs Group | Geographic\n")
```

    Partial Mantel: Shape vs Group | Geographic

``` r
print(partial_group)
```

    Partial Mantel statistic based on Pearson's product-moment correlation 

    Call:
    vegan::mantel.partial(xdis = shape_dist, ydis = group_dist, zdis = geo_dist,      permutations = 999) 

    Mantel statistic r: -0.002663 
          Significance: 0.548 

    Upper quantiles of permutations (null model):
      90%   95% 97.5%   99% 
    0.112 0.136 0.150 0.171 
    Permutation: free
    Number of permutations: 999

``` r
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
```

    ========== PART 2 COMPLETE ==========

# ============================================================

# SAVE SESSION INFO

# ============================================================

``` r
writeLines(capture.output(sessionInfo()), file.path(out_tab, "sessionInfo.txt"))

cat("\n========== ANALYSIS COMPLETE ==========\n")
```

    ========== ANALYSIS COMPLETE ==========

``` r
cat("Outputs saved to:", out_fig, "and", out_tab, "\n")
```

    Outputs saved to: output/figures and output/tables 

\##Results

\##You can find the figures in the file called output.

\#The PCA of armature outlines found that there is a lot of overlap
between culture groups based on metric measures of their toolkits. This
supports my hypothesis because it tells me that these toolkits are
connected and were likely derived from inspiration between cultural
groups. I need to refine my question to better fit what the PCA analysis
actually tells me.
