library(GenomicSEM)

# set up files
files.path = list.files("./SPQ_sumstats/", full.names = TRUE)
files.name = gsub(".sumstats.gz", "", basename(files.path))

eur_w_ld_chr.path = "./eur_w_ld_chr/"

SPQ_10.ldsc = ldsc(
  traits = files.path,
  sample.prev = rep(NA, 10),     # continuous GWAS
  population.prev = rep(NA, 10), # continuous GWAS
  ld = eur_w_ld_chr.path,
  wld = eur_w_ld_chr.path,
  trait.names = files.name,
  stand = TRUE   # also outputs genetic correlation matrix — useful for checking
)

save(SPQ_10.ldsc, file = "./SPQ_10.ldsc.RData")
