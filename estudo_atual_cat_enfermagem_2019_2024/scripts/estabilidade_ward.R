suppressPackageStartupMessages({library(dplyr); library(stringr); library(FactoMineR)})
set.seed(20240101)
base <- "dados/brutos/campos_cat.csv.gz"
d <- read.csv(gzfile(base), stringsAsFactors=FALSE, na.strings=c("","NA"))
d <- d %>% distinct(across(-arquivo), .keep_all=TRUE)
d$cid_cap <- case_when(
  str_detect(d$cid,"^A|^B")~"I", str_detect(d$cid,"^C|^D[0-4]")~"II", str_detect(d$cid,"^D[5-9]")~"III",
  str_detect(d$cid,"^E")~"IV", str_detect(d$cid,"^F")~"V", str_detect(d$cid,"^G")~"VI",
  str_detect(d$cid,"^H[0-5]")~"VII", str_detect(d$cid,"^H[6-9]")~"VIII", str_detect(d$cid,"^I")~"IX",
  str_detect(d$cid,"^J")~"X", str_detect(d$cid,"^K")~"XI", str_detect(d$cid,"^L")~"XII",
  str_detect(d$cid,"^M")~"XIII", str_detect(d$cid,"^N")~"XIV", str_detect(d$cid,"^O")~"XV",
  str_detect(d$cid,"^P")~"XVI", str_detect(d$cid,"^Q")~"XVII", str_detect(d$cid,"^R")~"XVIII",
  str_detect(d$cid,"^S|^T")~"XIX", str_detect(d$cid,"^V|^W|^X|^Y")~"XX", str_detect(d$cid,"^Z")~"XXI",
  TRUE~"Ign")
d$fam <- substr(d$cbo,1,4)
fam_tot <- d %>% filter(!is.na(fam), cid_cap!="Ign") %>% count(fam, sort=TRUE)
fam20 <- fam_tot %>% filter(n>=20)
cat("familias >=20:", nrow(fam20), "\n")
mat <- d %>% filter(fam %in% fam20$fam, cid_cap!="Ign") %>% count(fam, cid_cap) %>%
  tidyr::pivot_wider(names_from=cid_cap, values_from=n, values_fill=0)
m <- as.matrix(mat[,-1]); rownames(m) <- mat$fam
m <- m[, colSums(m)>=25, drop=FALSE]
cat("dimensoes:", dim(m), "\n")

sol <- function(mm) {
  ca <- CA(mm, graph=FALSE, ncp=4)
  co <- ca$row$coord[,1:3]
  hc <- hclust(dist(co), method="ward.D2")
  list(cl=cutree(hc,k=3), co=co, eig=ca$eig[1:2,2])
}
obs <- sol(m)
cat("clusters:", table(obs$cl), "| inercia CA 1-2:", round(sum(obs$eig),1), "%\n")

ari <- function(a,b){
  tab <- table(a,b); n <- sum(tab)
  c2 <- function(x) x*(x-1)/2
  sij <- sum(c2(tab)); ai <- sum(c2(rowSums(tab))); bj <- sum(c2(colSums(tab))); cn <- c2(n)
  num <- sij - ai*bj/cn
  den <- 0.5*(ai+bj) - ai*bj/cn
  num/den
}
B <- 500; aris <- numeric(B); ok <- logical(B)
lab_list <- vector("list", B); sep_bh <- logical(B); jac <- matrix(NA, B, 3)
for (b in 1:B) {
  bm <- t(apply(m, 1, function(x) as.vector(rmultinom(1, sum(x), x/sum(x)))))
  colnames(bm) <- colnames(m); rownames(bm) <- rownames(m)
  keep <- rowSums(bm)>0; bm <- bm[keep,,drop=FALSE]
  bm <- bm[, colSums(bm)>0, drop=FALSE]
  if (nrow(bm)<6 || ncol(bm)<3) next
  r <- tryCatch(sol(bm), error=function(e) NULL)
  if (is.null(r)) next
  com <- intersect(rownames(bm), names(obs$cl))
  if (length(com)<6) next
  aris[b] <- ari(obs$cl[com], r$cl[com]); ok[b] <- TRUE
  lab_list[[b]] <- r$cl
  banks <- intersect(names(obs$cl)[obs$cl==1], com)
  health <- intersect(names(obs$cl)[obs$cl==2], com)
  if (length(banks)>0 && length(health)>0) sep_bh[b] <- all(r$cl[banks] != r$cl[health])
  for (k in 1:3) {
    a <- intersect(names(obs$cl)[obs$cl==k], com)
    if (length(a)==0) next
    jac[b,k] <- max(sapply(unique(r$cl), function(g) {
      bset <- names(r$cl)[r$cl==g]
      length(intersect(a,bset))/length(union(a,bset))
    }))
  }
}
cat("bootstrap validos:", sum(ok), "| ARI mediana:", round(median(aris[ok]),3),
    "| p5:", round(quantile(aris[ok],.05),3), "| % ARI>0.8:", round(100*mean(aris[ok]>0.8),1), "\n")
# Jaccard por cluster
jc <- sapply(1:3, function(k) {
  a <- names(obs$cl)[obs$cl==k]
  # recompute bootstrap clusters not stored; approximate via ARI only
  NA
})
cat("Jaccard mediano por cluster:", round(apply(jac,2,median,na.rm=TRUE),3), "\n")
cat("Separacao bancarios x saude reproduzida em", round(100*mean(sep_bh[ok]),1), "% dos replicados\n")

# salva síntese
res <- data.frame(
  metrica = c("ARI_mediana","ARI_p5","perc_ARI_gt_0.8","Jaccard_bancarios","Jaccard_saude",
              "Jaccard_servicos","separacao_bancarios_saude"),
  valor = c(median(aris[ok]), quantile(aris[ok], .05), 100*mean(aris[ok] > 0.8),
            median(jac[,1], na.rm=TRUE), median(jac[,2], na.rm=TRUE), median(jac[,3], na.rm=TRUE),
            100*mean(sep_bh[ok]))
)
write.csv(res, "dados/processados/robustez_ward.csv", row.names = FALSE)
