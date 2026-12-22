library(MASS)

set.seed(123)  # For reproducibility

# Parameters
n_total <- 1000
n_mito <- 100
n_auto <- n_total - n_mito

eq_variance <- 0.042
  
target_prop1 <- eq_variance * n_mito / n_total
target_prop2 <- eq_variance * n_auto / n_total
n_trials <- 1000000  # You can increase this for better optimization

# Storage for best result
best_loss <- Inf
best_result <- NULL

# G matrix function
compute_G <- function(freqs, ef, em) {
  gv_f <- sum(2 * freqs * (1 - freqs) * ef^2)
  gv_m <- sum(2 * freqs * (1 - freqs) * em^2)
  gv_c <- sum(2 * freqs * (1 - freqs) * ef * em)
  matrix(c(gv_f, gv_c, gv_c, gv_m), nrow = 2, byrow = TRUE,
         dimnames = list(c("female", "male"), c("female", "male")))
}

# Loss function
calculate_loss <- function(freqs, ef, em) {
  # Compute G matrices
  G_total <- compute_G(freqs, ef, em)
  G_r1 <- compute_G(freqs[1:n_region1], ef[1:n_region1], em[1:n_region1])
  G_r2 <- compute_G(freqs[(n_region1 + 1):n_total], ef[(n_region1 + 1):n_total], em[(n_region1 + 1):n_total])
  
  # Target scaled Gs
  G_target_r1 <- target_prop1 * G_total
  G_target_r2 <- target_prop2 * G_total
  
  # Compute loss terms
  sex_variance_imbalance <- abs(G_total["female", "female"] - G_total["male", "male"]) /
    mean(c(G_total["female", "female"], G_total["male", "male"]))
  
  # Element-wise proportionality error
  g_diff_r1 <- sum(abs(G_r1 - G_target_r1) / abs(G_total))
  g_diff_r2 <- sum(abs(G_r2 - G_target_r2) / abs(G_total))
  
  # Total loss: balance sexes and scale regions
  total_loss <- sex_variance_imbalance + g_diff_r1 + g_diff_r2
  return(total_loss)
}

# Optimization loop
for (i in 1:n_trials) {
  # Draw frequencies and effects
  freqs <- runif(n_total, 0.1, 0.3)
  effects <- mvrnorm(n_total, mu = c(0, 0), Sigma = matrix(c(1, 0.9, 0.9, 1), 2))
  
  ef <- effects[, 1]  # female effects
  em <- effects[, 2]  # male effects
  
  loss <- calculate_loss(freqs, ef, em)
  
  if (loss < best_loss) {
    best_loss <- loss
    best_result <- list(freqs = freqs, effects_fem = ef, effects_mal = em, loss = loss)
  }
}

cat("Best loss:", best_result$loss, "\n")

# Optional: inspect genic variances
compute_gv <- function(freqs, effects) {
  return(2 * freqs * (1 - freqs) * effects^2)
}

gv_fem_total <- sum(compute_gv(best_result$freqs, best_result$effects_fem))
gv_mal_total <- sum(compute_gv(best_result$freqs, best_result$effects_mal))

gv_fem_r1 <- sum(compute_gv(best_result$freqs[1:n_region1], best_result$effects_fem[1:n_region1]))
gv_mal_r1 <- sum(compute_gv(best_result$freqs[1:n_region1], best_result$effects_mal[1:n_region1]))


gv_fem_r2 <- sum(compute_gv(best_result$freqs[1:n_region2], best_result$effects_fem[1:n_region2]))
gv_mal_r2 <- sum(compute_gv(best_result$freqs[1:n_region2], best_result$effects_mal[1:n_region2]))

cat("Total genic variance (females):", gv_fem_total, "\n")
cat("Total genic variance (males):", gv_mal_total, "\n")
cat("Region 1 genic variance (females):", gv_fem_r1, "\n")
cat("Region 1 genic variance (males):", gv_mal_r1, "\n")

cat("Region 2 genic variance (females):", gv_fem_r2, "\n")
cat("Region 2 genic variance (males):", gv_mal_r2, "\n")

compute_genic_cov <- function(freqs, eff1, eff2) {
  return(sum(2 * freqs * (1 - freqs) * eff1 * eff2))
}

# Compute genic variances again (if not already stored)
gv_fem_r2 <- sum(compute_gv(best_result$freqs[(n_region1 + 1):n_total],
                            best_result$effects_fem[(n_region1 + 1):n_total]))
gv_mal_r2 <- sum(compute_gv(best_result$freqs[(n_region1 + 1):n_total],
                            best_result$effects_mal[(n_region1 + 1):n_total]))

# Compute genic covariances
cov_total <- compute_genic_cov(best_result$freqs,
                               best_result$effects_fem,
                               best_result$effects_mal)

cov_r1 <- compute_genic_cov(best_result$freqs[1:n_region1],
                            best_result$effects_fem[1:n_region1],
                            best_result$effects_mal[1:n_region1])

cov_r2 <- compute_genic_cov(best_result$freqs[(n_region1 + 1):n_total],
                            best_result$effects_fem[(n_region1 + 1):n_total],
                            best_result$effects_mal[(n_region1 + 1):n_total])

# Compute covariance/variance ratio
corr_like_total <- cov_total / sqrt(gv_fem_total * gv_mal_total)
corr_like_r1 <- cov_r1 / sqrt(gv_fem_r1 * gv_mal_r1)
corr_like_r2 <- cov_r2 / sqrt(gv_fem_r2 * gv_mal_r2)

# Print results
cat("Whole-genome cov/var ratio:", corr_like_total, "\n")
cat("Region 1 cov/var ratio:", corr_like_r1, "\n")
cat("Region 2 cov/var ratio:", corr_like_r2, "\n")


# Function to compute G matrix (2x2: female var, male var, covar)
compute_G_matrix <- function(freqs, eff_fem, eff_mal) {
  gv_fem <- sum(2 * freqs * (1 - freqs) * eff_fem^2)
  gv_mal <- sum(2 * freqs * (1 - freqs) * eff_mal^2)
  gv_cov <- sum(2 * freqs * (1 - freqs) * eff_fem * eff_mal)
  G <- matrix(c(gv_fem, gv_cov,
                gv_cov, gv_mal), nrow = 2, byrow = TRUE)
  colnames(G) <- c("female", "male")
  rownames(G) <- c("female", "male")
  return(G)
}

# Compute G matrices
G_total <- compute_G_matrix(best_result$freqs,
                            best_result$effects_fem,
                            best_result$effects_mal)

G_r1 <- compute_G_matrix(best_result$freqs[1:n_region1],
                         best_result$effects_fem[1:n_region1],
                         best_result$effects_mal[1:n_region1])

G_r2 <- compute_G_matrix(best_result$freqs[(n_region1 + 1):n_total],
                         best_result$effects_fem[(n_region1 + 1):n_total],
                         best_result$effects_mal[(n_region1 + 1):n_total])

# Print G matrices
cat("\nWhole-genome G matrix:\n")
print(round(G_total, 4))

cat("\nRegion 1 G matrix:\n")
print(round(G_r1, 4))

cat("\nRegion 2 G matrix:\n")
print(round(G_r2, 4))


mutation_data <- data.frame(
  site = 1:n_total,
  region = c(rep(1, n_region1), rep(2, n_region2)),
  frequency = best_result$freqs,
  female_effect = best_result$effects_fem,
  male_effect = best_result$effects_mal
)


write.table(mutation_data, "/Users/juliaholder/Documents/grad_thoughts/mito_nuclear/mito_system_drift/mito_system_drift/scripts/sde_verify/optimized_mutation_data_attempt_2.csv",
            sep = ",", row.names = FALSE, col.names = FALSE)

