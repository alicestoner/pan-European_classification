options(repos = c(CRAN = "https://cloud.r-project.org/"))
library(Momocs)
outlines <- readRDS("1511NAC_Dataset/1511NAC_Dataset/outlines/outlines_AR_centered_w_metric_measures.RDS")
outline_groups_all <- c("Brom", "Ahr", "Swid", "Feder", "Ham", "Hav", "EpiAhr", "SwidAhr")
out_sub <- filter(outlines, TaxUnit %in% outline_groups_all)
out_sub <- coo_center(out_sub)
out_sub <- coo_scale(out_sub)
efa <- efourier(out_sub, nb.h = 99, norm = FALSE)
n_harm <- 99
n_coeffs_per_harm <- 4
harm_power <- numeric(n_harm)
for (h in 1:n_harm) {
  idx <- ((h-1)*n_coeffs_per_harm + 1):(h*n_coeffs_per_harm)
  harm_power[h] <- mean(rowSums(efa$coe[, idx]^2))
}
cum_power <- cumsum(harm_power) / sum(harm_power)
nharm_999 <- which(cum_power >= 0.999)[1]
print(nharm_999)
print(cum_power[1:20])