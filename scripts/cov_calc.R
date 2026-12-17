## Calculating Covariances from Phenotype Files
library(stringr)
library(readr)
library(stats)
library(dplyr)


args <- commandArgs(trailingOnly = TRUE)
folder <- args[1] #replicate label, ex. 24
rep <- args[2] #replicate number being calculated, this will be fed in as the array
gen <- args[3] #generation being compared
label_ind <- as.integer(args[4]) # label index. 1 is mito auto, 2 is mito auto X Y
#3 is mito auto Z W, 4 is mito auto X
head_skip <- as.integer(args[5])

label_list <- list(c("sex","auto", "mito", "mito_scaled", "pheno"), 
                   c("sex","auto", "mito", "mito_scaled", "x", "y", "pheno"),
                   c("sex","auto", "mito", "mito_scaled", "z", "w", "pheno"),
                   c("sex","auto", "mito", "mito_scaled", "x", "pheno"))

file_name <- paste("results/", folder, "/mito_auto_", folder, "_", rep,
                   "_pheno_", gen, ".csv", sep="")

print(head_skip)
if(head_skip==1){
  pheno_file <- read.csv(file_name, skip=1, header=F, col.names = label_list[[label_ind]])
} 
if(head_skip==2){
  pheno_file <- read.csv(file_name, header=F, col.names = label_list[[label_ind]])
}


cooperation_fn <- function(data, chroms){
  #chroms is going to be label_ind, which will tell which comparisons to include
  #data is the file, which will be pheno_file
  data_f <- filter(data, sex=="F")
  data_m <- filter(data, sex=="M")
  
  label_list <- list(c("sex","auto", "mito", "mito_scaled", "pheno"), 
                     c("sex","auto", "mito", "mito_scaled", "x", "y", "pheno"),
                     c("sex","auto", "mito", "mito_scaled", "z", "w", "pheno"),
                     c("sex","auto", "mito", "mito_scaled", "x", "pheno"))
  our_labels <- label_list[[chroms]]
  
  ## Variances of components in all sims
  f_var_a <- var(data_f$auto)
  f_var_m <- var(data_f$mito)
  f_var_pheno <- var(data_f$pheno)
  f_cov_a_m <- cov(data_f$auto, data_f$mito)
  
  m_var_a <- var(data_m$auto)
  m_var_m <- var(data_m$mito)
  m_var_pheno <- var(data_m$pheno)
  m_cov_a_m <- cov(data_m$auto, data_m$mito)
  
  #mito auto only
  if(chroms==1){
    check_f = f_var_a + f_var_m + 2*f_cov_a_m
    check_m = m_var_a + m_var_m + 2*m_cov_a_m
    
    sum_data <- data.frame(f_var_a = f_var_a, f_var_m=f_var_m, f_var_pheno=f_var_pheno, 
                           f_cov_a_m=f_cov_a_m, check_f=check_f, 
                           m_var_a = m_var_a, m_var_m=m_var_m, m_var_pheno=m_var_pheno, 
                           m_cov_a_m=m_cov_a_m, check_m=check_m)
    return(sum_data)
  }
  
  #if sex chroms are involved
  if(chroms==2){
    f_var_x = var(2*data_f$x)
    m_var_x = var(data_m$x)
    m_var_y = var(data_m$y)
    
    f_cov_a_x = cov(data_f$auto, 2*data_f$x)
    f_cov_m_x = cov(data_f$mito, 2*data_f$x)
    
    m_cov_a_x = cov(data_m$auto, data_m$x)
    m_cov_a_y = cov(data_m$auto, data_m$y)
    m_cov_m_x = cov(data_m$mito, data_m$x)
    m_cov_m_y  = cov(data_m$mito, data_m$y)
    m_cov_x_y  = cov(data_m$x, data_m$y)
    
    check_f = f_var_a + f_var_m + f_var_x + 2*sum(f_cov_a_m, f_cov_a_x, f_cov_m_x)
    check_m = m_var_a + m_var_m + m_var_x + m_var_y + 2*sum(m_cov_a_m, m_cov_a_x,
                                                            m_cov_a_y,
                                                            m_cov_m_x,
                                                            m_cov_m_y,
                                                            m_cov_x_y)
    
    sum_data <- data.frame(f_var_a = f_var_a, f_var_m=f_var_m, f_var_x= f_var_x, f_var_pheno=f_var_pheno, 
                           f_cov_a_m=f_cov_a_m, f_cov_a_x=f_cov_a_x, f_cov_m_x=f_cov_m_x, check_f=check_f, 
                           m_var_a = m_var_a, m_var_m=m_var_m, m_var_x=m_var_x, m_var_y=m_var_y, m_var_pheno=m_var_pheno, 
                           m_cov_a_m=m_cov_a_m, m_cov_a_x=m_cov_a_x,  m_cov_a_y=m_cov_a_y,
                           m_cov_m_x = m_cov_m_x,
                           m_cov_m_y = m_cov_m_y,
                           m_cov_x_y=m_cov_x_y, check_m=check_m)
    return(sum_data)
  }
  if(chroms==3){
    f_var_z = var(data_f$z)
    f_var_w = var(data_f$w)
    m_var_z = var(2*data_m$z)
    
    f_cov_a_z = cov(data_f$auto, data_f$z)
    f_cov_m_z = cov(data_f$mito, data_f$z)
    f_cov_a_w = cov(data_f$auto, data_f$w)
    f_cov_m_w = cov(data_f$mito, data_f$w)
    f_cov_z_w = cov(data_f$z, data_f$w)
    
    m_cov_a_z = cov(data_m$auto, 2*data_m$z)
    m_cov_m_z = cov(data_m$mito, 2*data_m$z)
    
    check_f = f_var_a + f_var_m + f_var_z +f_var_w + 2*sum(f_cov_a_m, f_cov_a_z, f_cov_m_z, 
                                                  f_cov_a_w, f_cov_m_w, f_cov_z_w)
    check_m = m_var_a + m_var_m + m_var_z + 2*sum(m_cov_a_m, m_cov_a_z,
                                                            m_cov_m_z)
    
    sum_data <- data.frame(f_var_a = f_var_a, f_var_m=f_var_m, f_var_z= f_var_z, f_var_w= f_var_w, f_var_pheno=f_var_pheno, 
                           f_cov_a_m=f_cov_a_m, f_cov_a_z=f_cov_a_z, f_cov_m_z=f_cov_m_z, 
                           f_cov_a_w=f_cov_a_w, f_cov_m_w=f_cov_m_w, f_cov_z_w=f_cov_z_w, check_f=check_f, 
                           m_var_a = m_var_a, m_var_m=m_var_m, m_var_z=m_var_z,  m_var_pheno=m_var_pheno, 
                           m_cov_a_m=m_cov_a_m, m_cov_a_z=m_cov_a_z,
                           m_cov_m_z = m_cov_m_z,
                           check_m=check_m)

    return(sum_data)
  }
  if(chroms==4){
    f_var_x = var(2*data_f$x)
    m_var_x = var(2*data_m$x)
    
    f_cov_a_x = cov(data_f$auto, 2*data_f$x)
    f_cov_m_x = cov(data_f$mito, 2*data_f$x)
    
    m_cov_a_x = cov(data_m$auto, 2*data_m$x)
    m_cov_m_x = cov(data_m$mito, 2*data_m$x)
    
    check_f = f_var_a + f_var_m + f_var_x + 2*sum(f_cov_a_m, f_cov_a_x, f_cov_m_x)
    check_m = m_var_a + m_var_m + m_var_x + 2*sum(m_cov_a_m, m_cov_a_x,
                                                            m_cov_m_x)
    
    sum_data <- data.frame(f_var_a = f_var_a, f_var_m=f_var_m, f_var_x= f_var_x, f_var_pheno=f_var_pheno, 
                           f_cov_a_m=f_cov_a_m, f_cov_a_x=f_cov_a_x, f_cov_m_x=f_cov_m_x, check_f=check_f, 
                           m_var_a = m_var_a, m_var_m=m_var_m, m_var_x=m_var_x, m_var_pheno=m_var_pheno, 
                           m_cov_a_m=m_cov_a_m, m_cov_a_x=m_cov_a_x,
                           m_cov_m_x = m_cov_m_x,
                           check_m=check_m)
    return(sum_data)
  }
}

covs_calc <- cooperation_fn(pheno_file, label_ind)

out_file <- paste("results/summaries/covs/cov_calc_",folder,"_",rep,"_",gen, ".csv", sep="")
write.table(covs_calc, out_file)