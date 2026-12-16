## Collecting Covariances from Phenotype Files
library(stringr)
library(readr)
library(dplyr)

args <- commandArgs(trailingOnly = TRUE)

folder <- args[1] #replicate label, ex. 24
nreps <- args[2] #number of reps, ex. 1000
gen <- args[3] #generation being compared

file_list <- list()
for(i in 1:nreps){
  new_name <- paste("results/summaries/covs/cov_calc_", folder, "_", i,
                    "_", gen, ".csv", sep="")
  new_file <- read.csv(new_name, header=T, sep=" ")
  file_list[[i]] <- new_file
}

collected_covs <- do.call("rbind", file_list)

out_file <- paste("results/summaries/covs/cov_calc_",folder, "_",gen, ".csv", sep="")
write.table(collected_covs, out_file)
