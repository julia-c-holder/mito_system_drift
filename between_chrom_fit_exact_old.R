# Title     : between_chrom_fits.R
# Objective : calculate mean fitness of swaps for between population swaps through time
# Created by: juliaholder
# Created on: 10/28/26

library(stringr)
library(readr)
library(dplyr)

args <- commandArgs(trailingOnly = TRUE)

num_b <- args[1] #index (this is the burnin number used)
pop_one <- args[2] #first population
pop_two <- args[3] #second population
folder <- args[4]



name_1 <- paste("results/between/", folder, "/pop_", pop_one, "/mito_auto_", folder, "_", num_b, "_chrom.csv", sep="")
name_2 <- paste("results/between/", folder, "/pop_", pop_two, "/mito_auto_", folder, "_", num_b, "_chrom.csv", sep="")
print(name_1)
rep1 <- read.csv(name_1, skip=1, header=F)
print(head(rep1))

rep2 <- read.csv(name_2, skip=1, header=F)

swap_vals_fn <- function(repA, repM){
  # mean auto_f from rep A and mean mito f from rep M
  mean_f <- repA$V2 + repM$V3
  # mean auto_m from rep A and mean mito m from rep M
  mean_m <- repA$V5 + repM$V6
  var_f <- repA$V8 + repM$V9
  var_m <- repA$V11 + repM$V12

  return(data.frame(mean_f=mean_f, mean_m=mean_m, var_f=var_f, var_m=var_m))
}

exact_fit_calc <- function(vals){
  exact_fit <- sqrt(1/(1+vals[2]))*exp(-(vals[1]^2)/(2*(1+vals[2])))
  return(exact_fit)
}

fit_thru_time <- function(data){
  f_data_mat <- matrix(c(data$mean_f, data$var_f), ncol=2)
  m_data_mat <- matrix(c(data$mean_m, data$var_m), ncol=2)
  f_fits <- apply(f_data_mat, 1, function(PAIR) exact_fit_calc(PAIR))

  m_fits <- apply(m_data_mat, 1, function(PAIR) exact_fit_calc(PAIR))

  return(data.frame(fit_f = f_fits, fit_m=m_fits))
}

swapped_vals <- swap_vals_fn(rep1, rep2)
print(head(swapped_vals))
swapped_fits <- fit_thru_time(swapped_vals)
print(head(swapped_fits))

out_file <- paste("results/between/swapped/chrom_fits/rep", folder, "_burnin_", num_b, "_", pop_one,"a_", pop_two,"m_chrom_exact.csv", sep="")

write.table(swapped_fits, out_file, sep=",", col.names=T)


