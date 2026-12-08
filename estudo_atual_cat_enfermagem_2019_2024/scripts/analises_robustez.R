###############################################################################
# Análises de robustez do estudo CAT x enfermagem (Campos dos Goytacazes, 2019-2024)
# Executar a partir da raiz de estudo_atual_cat_enfermagem_2019_2024/:
#   Rscript scripts/analises_robustez.R
# Entrada: dados/brutos/campos_cat.csv.gz
# Saídas: dados/processados/robustez_*.csv e auditoria/log_robustez.txt
# 1) definição de exposição biológica
# 2) dados ausentes / denominadores
# 3) razão de prevalência com variância robusta e ajuste
# 4) estabilidade da ACM (permutação + bootstrap)
# 5) mortalidade proporcional e limites
# 6) tendência temporal e cobertura
###############################################################################
suppressPackageStartupMessages({
  library(dplyr); library(tidyr); library(stringr); library(lubridate)
  library(FactoMineR); library(sandwich); library(lmtest); library(boot); library(forcats)
  library(zoo); library(MASS)
})
set.seed(20240101)
options(width = 160)
base_dir <- "dados/brutos"
out_dir  <- "dados/processados"
aud_dir  <- "auditoria"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(aud_dir, showWarnings = FALSE)
sink(file.path(aud_dir, "log_robustez.txt"), split = TRUE)

## ---------------------------------------------------------------------------
## 0. Base analítica (mesma rotina do script original)
## ---------------------------------------------------------------------------
dados <- read.csv(gzfile(file.path(base_dir, "campos_cat.csv.gz")),
                  stringsAsFactors = FALSE, encoding = "UTF-8",
                  na.strings = c("", "NA"))
corrige <- function(x) {
  x <- str_trim(x)
  idx <- !is.na(x) & str_detect(x, "Ã")
  x[idx] <- iconv(x[idx], from = "UTF-8", to = "latin1")
  x[idx] <- iconv(x[idx], from = "latin1", to = "UTF-8")
  str_squish(x)
}
dados[] <- lapply(dados, function(x) if (is.character(x)) corrige(x) else x)
cat("Registros brutos:", nrow(dados), "\n")
dados <- dados %>% distinct(across(-arquivo), .keep_all = TRUE)
cat("Após deduplicação:", nrow(dados), "\n\n")

parse_data <- function(x) {
  d1 <- dmy(x, quiet = TRUE); d2 <- ym(x, quiet = TRUE); d3 <- ymd(x, quiet = TRUE)
  out <- coalesce(d1, as_date(d2), d3)
  out[!is.na(out) & year(out) < 1900] <- NA
  out
}
dados <- dados %>%
  mutate(across(c(data_acidente, data_afastamento, data_emissao), parse_data),
         data_nascimento = parse_data(data_nascimento),
         data_nascimento = if_else(data_nascimento < as.Date("1930-01-01") |
                                     data_nascimento > as.Date("2010-12-31"),
                                   NA_Date_, data_nascimento))

dados <- dados %>%
  mutate(
    ano = year(data_acidente), mes = month(data_acidente),
    ano_mes = floor_date(data_acidente, "month"),
    idade = as.numeric((data_acidente - data_nascimento) / 365.25),
    idade = ifelse(idade < 14 | idade > 90, NA, idade),
    faixa_etaria = cut(idade, breaks = c(13, 24, 34, 44, 54, 64, 91),
                       labels = c("14-24", "25-34", "35-44", "45-54", "55-64", "65+"),
                       right = TRUE),
    sexo = case_when(str_detect(sexo, "^Masc") ~ "Masculino",
                     str_detect(sexo, "^Fem")  ~ "Feminino",
                     TRUE ~ "Ignorado"),
    obito = case_when(str_detect(indicador, "^Sim") ~ 1,
                      str_detect(indicador, "^N")   ~ 0,
                      TRUE ~ NA_real_),
    tipo_acidente = case_when(str_detect(tipo_acidente, "^Traj") ~ "Trajeto",
                              str_detect(tipo_acidente, "^Doen") ~ "Doença do trabalho",
                              str_detect(tipo_acidente, "^T") ~ "Típico",
                              TRUE ~ "Ignorado"),
    cbo_familia = substr(cbo, 1, 4), cbo_grupo = substr(cbo, 1, 1),
    grupo_ocup = case_when(
      cbo_familia %in% c("2235", "3222") ~ "Enfermagem",
      cbo_familia %in% c("2231","2232","2233","2234","2236","2237","2238",
                         "2251","2252","2253","3242","3221","3223","3224",
                         "3225","3251","3252","3253","5151","5152","5153") ~ "Outros da saúde",
      cbo_familia %in% c("4110","4121","4131","4132","4141","4151","4161",
                         "4211","4221","4222","4223") ~ "Administrativo/comércio",
      is.na(cbo) ~ "Não informado",
      TRUE ~ "Demais ocupações"),
    grupo_ocup = factor(grupo_ocup, levels = c("Enfermagem", "Outros da saúde",
                                               "Administrativo/comércio",
                                               "Demais ocupações", "Não informado")),
    cid_cap = case_when(
      str_detect(cid, "^A|^B") ~ "I. Infecciosas",
      str_detect(cid, "^C|^D[0-4]") ~ "II. Neoplasias",
      str_detect(cid, "^D[5-9]") ~ "III. Sangue",
      str_detect(cid, "^E") ~ "IV. Endócrinas",
      str_detect(cid, "^F") ~ "V. Mentais",
      str_detect(cid, "^G") ~ "VI. Nervosas",
      str_detect(cid, "^H[0-5]") ~ "VII. Olho",
      str_detect(cid, "^H[6-9]") ~ "VIII. Ouvido",
      str_detect(cid, "^I") ~ "IX. Circulatórias",
      str_detect(cid, "^J") ~ "X. Respiratórias",
      str_detect(cid, "^K") ~ "XI. Digestivas",
      str_detect(cid, "^L") ~ "XII. Pele",
      str_detect(cid, "^M") ~ "XIII. Osteomusculares",
      str_detect(cid, "^N") ~ "XIV. Geniturinárias",
      str_detect(cid, "^O") ~ "XV. Gravidez/parto",
      str_detect(cid, "^P") ~ "XVI. Perinatais",
      str_detect(cid, "^Q") ~ "XVII. Malformações",
      str_detect(cid, "^R") ~ "XVIII. Sintomas/sinais",
      str_detect(cid, "^S|^T") ~ "XIX. Lesões/traumas",
      str_detect(cid, "^V|^W|^X|^Y") ~ "XX. Causas externas",
      str_detect(cid, "^Z") ~ "XXI. Fatores de risco/contato",
      TRUE ~ "Ignorado"),
    parte_grupo = case_when(
      str_detect(parte_corpo, "Dedo") ~ "Dedos",
      str_detect(parte_corpo, "^Mao|^Mão|Punho") ~ "Mão/punho",
      str_detect(parte_corpo, "Ombro|Braco|Braço|Cotovelo") ~ "Membro superior",
      str_detect(parte_corpo, "Joelho|Perna|Tornozelo|Pe |Pé") ~ "Membro inferior",
      str_detect(parte_corpo, "Coluna|Costas|Torax|Tórax|Dorso") ~ "Tronco",
      str_detect(parte_corpo, "Cabeca|Cabeça|Olho|Face") ~ "Cabeça/face",
      str_detect(parte_corpo, "Multipl|Múltipl|Membros Super|Membros Infer|Corpo") ~ "Múltiplas",
      is.na(parte_corpo) ~ "Ignorado",
      TRUE ~ "Outras"),
    agente_grupo = case_when(
      str_detect(agente, "Motocicl|Motocic") ~ "Motocicleta",
      str_detect(agente, "Veiculo|Veículo|Caminh|Carro|Automov|Bicicleta") ~ "Veículo (exceto moto)",
      str_detect(agente, "Infeccios|Biológico|Biologico|Material Biol") ~ "Agente biológico",
      str_detect(agente, "Quimic|Quím") ~ "Agente químico",
      str_detect(agente, "Maquina|Máquina|Equipamento") ~ "Máquinas/equipamentos",
      str_detect(agente, "Chao|Chão|Piso|Escada|Superficie|Superfície") ~ "Piso/escada",
      str_detect(agente, "Ferramenta|Objeto|Material") ~ "Ferramenta/objeto",
      str_detect(agente, "Esforco|Esforço|Sobrecarga|Ergonom") ~ "Esforço/ergonomia",
      str_detect(agente, "Calor|Frio|Radiac|Ruido|Ruído") ~ "Físico",
      is.na(agente) ~ "Ignorado",
      TRUE ~ "Outros"),
    natureza_grupo = case_when(
      str_detect(natureza, "Fratura") ~ "Fratura",
      str_detect(natureza, "Corte|Lacer|Ferida|Punctur") ~ "Corte/laceração",
      str_detect(natureza, "Distensao|Distensão|Torcao|Torção|Entorse") ~ "Distensão/entorse",
      str_detect(natureza, "Luxacao|Luxação") ~ "Luxação",
      str_detect(natureza, "Contus|Esmag") ~ "Contusão",
      str_detect(natureza, "Lesao Imediata|Lesão Imediata") ~ "Lesão imediata",
      str_detect(natureza, "Escoriac|Escoriaç|Abras") ~ "Escoriação",
      str_detect(natureza, "Multipl|Múltipl") ~ "Lesões múltiplas",
      str_detect(natureza, "Queimadura") ~ "Queimadura",
      is.na(natureza) ~ "Ignorado",
      TRUE ~ "Outras"),
    cnae_div = substr(cnae, 1, 2),
    cnae_secao = case_when(
      cnae_div %in% c("01","02","03") ~ "A Agropecuária",
      cnae_div %in% c("05","06","07","08","09") ~ "B Extrativismo",
      as.integer(cnae_div) >= 10 & as.integer(cnae_div) <= 33 ~ "C Indústria",
      cnae_div == "35" ~ "D Energia",
      cnae_div %in% c("36","37","38","39") ~ "E Água/saneamento",
      cnae_div %in% c("41","42","43") ~ "F Construção",
      cnae_div %in% c("45","46","47") ~ "G Comércio",
      cnae_div %in% c("49","50","51","52","53") ~ "H Transporte",
      cnae_div %in% c("55","56") ~ "I Alimentação/hospedagem",
      cnae_div %in% c("58","59","60","61","62","63") ~ "J Informação",
      cnae_div %in% c("64","65","66") ~ "K Financeiro",
      cnae_div == "68" ~ "L Imobiliário",
      as.integer(cnae_div) >= 69 & as.integer(cnae_div) <= 75 ~ "M Profissionais/científicas",
      cnae_div %in% c("77","78","79","80","81","82") ~ "N Administrativas/serviços",
      cnae_div == "84" ~ "O Administração pública",
      cnae_div == "85" ~ "P Educação",
      cnae_div %in% c("86","87","88") ~ "Q Saúde e serviços sociais",
      cnae_div %in% c("90","91","92","93") ~ "R Artes/esporte",
      cnae_div %in% c("94","95","96") ~ "S Outras atividades",
      is.na(cnae_div) ~ "Ignorado",
      TRUE ~ "Outras")
  )

cat("N analítico:", nrow(dados), "| CBO:", sum(!is.na(dados$cbo)),
    "| CID:", sum(!is.na(dados$cid)), "| CNAE:", sum(!is.na(dados$cnae)),
    "| óbito informado:", sum(!is.na(dados$obito)), "\n\n")

prop_ci <- function(x, n) {
  if (n == 0) return(c(NA, NA, NA))
  p <- x / n; z <- 1.96; den <- 1 + z^2 / n
  c(p,
    (p + z^2/(2*n) - z*sqrt(p*(1-p)/n + z^2/(4*n^2)))/den,
    (p + z^2/(2*n) + z*sqrt(p*(1-p)/n + z^2/(4*n^2)))/den)
}

## ===========================================================================
## 1. DEFINIÇÃO DE EXPOSIÇÃO A MATERIAL BIOLÓGICO
## ===========================================================================
cat("\n\n##############################################################\n")
cat("# 1. EXPOSIÇÃO A MATERIAL BIOLÓGICO: DEFINIÇÕES E CONCORDÂNCIA\n")
cat("##############################################################\n")

cat("\nCódigos CID no intervalo Z20-Z29:\n")
print(dados %>% filter(str_detect(cid, "^Z2[0-9]")) %>%
        count(cid, cid_desc, name = "n", sort = TRUE))

cat("\nValores do campo agente classificados como biológicos (regex original):\n")
print(dados %>% filter(str_detect(agente, "Infeccios|Material Biol")) %>%
        count(agente, name = "n", sort = TRUE) %>% head(15))

dados <- dados %>%
  mutate(
    cid_z2      = !is.na(cid) & str_detect(cid, "^Z2[0-9]"),
    cid_z20     = !is.na(cid) & str_detect(cid, "^Z20"),
    cid_z2089   = !is.na(cid) & str_detect(cid, "^Z20[89]"),
    ag_inf      = !is.na(agente) & str_detect(agente, "Infeccios|Material Biol"),
    E1_amplo    = cid_z2 | ag_inf,             # definição do manuscrito
    E2_z20      = cid_z20 | ag_inf,            # apenas Z20 (exposição)
    E3_especifico = cid_z2089 | ag_inf,        # Z20.8/Z20.9
    E4_ambos    = cid_z2 & ag_inf,             # CID e agente
    E5_agente   = ag_inf                       # apenas agente
  )

comp <- dados %>% filter(grupo_ocup %in% c("Enfermagem", "Outros da saúde", "Demais ocupações")) %>%
  mutate(grupo_ocup = droplevels(grupo_ocup))

res_exp <- bind_rows(lapply(c("E1_amplo","E2_z20","E3_especifico","E4_ambos","E5_agente"), function(v) {
  comp %>% group_by(grupo_ocup) %>%
    summarise(definicao = v, n = n(), eventos = sum(.data[[v]], na.rm = TRUE),
              prev = 100 * mean(.data[[v]], na.rm = TRUE), .groups = "drop") %>%
    rowwise() %>%
    mutate(li = 100 * prop_ci(eventos, n)[2], ls = 100 * prop_ci(eventos, n)[3]) %>%
    ungroup()
}))
cat("\nPrevalência de exposição biológica segundo definição e grupo (% [IC95%]):\n")
print(as.data.frame(res_exp %>% mutate(across(c(prev, li, ls), ~round(.x, 1)))), row.names = FALSE)
write.csv(res_exp, file.path(out_dir, "robustez_exposicao.csv"), row.names = FALSE)

tb <- table(dados$cid_z2, dados$ag_inf)
cat("\nConcordância CID Z20-Z29 x agente infeccioso (todos os registros):\n"); print(tb)
po <- sum(diag(tb))/sum(tb); pe <- sum(rowSums(tb)*colSums(tb))/sum(tb)^2
kap <- (po - pe)/(1 - pe)
cat("Kappa:", round(kap, 3), "| concordancia observada:", round(100*po,1), "%
")
phi_val <- (tb[2,2]*tb[1,1] - tb[1,2]*tb[2,1]) / sqrt(prod(rowSums(tb)) * prod(colSums(tb)))
cat("Phi:", round(phi_val, 3), "
")
cat("Registros CID sem agente:", sum(dados$cid_z2 & !dados$ag_inf),
    "| agente sem CID:", sum(!dados$cid_z2 & dados$ag_inf),
    "| ambos:", sum(dados$cid_z2 & dados$ag_inf), "\n")

cat("\nEnfermagem: CID ausente e efeito nos denominadores\n")
enf <- dados %>% filter(grupo_ocup == "Enfermagem")
cat("n =", nrow(enf), "| CID ausente =", sum(is.na(enf$cid)),
    "| com informação =", sum(!is.na(enf$cid)), "\n")
cat("Exposição (E1) entre com informação:", round(100*mean(enf$E1_amplo[!is.na(enf$cid)]),1),
    "% | tratando ausentes como não expostos:", round(100*mean(enf$E1_amplo),1), "%\n")
cat("Limites extremos (todos os ausentes expostos):",
    round(100*(sum(enf$E1_amplo)+sum(is.na(enf$cid)))/nrow(enf),1), "%\n")

## ===========================================================================
## 2. DADOS AUSENTES E DENOMINADORES
## ===========================================================================
cat("\n\n##############################################################\n")
cat("# 2. DADOS AUSENTES E DENOMINADORES\n")
cat("##############################################################\n")

cat("\nAusência (%) por variável e grupo:\n")
aus <- comp %>% group_by(grupo_ocup) %>%
  summarise(n = n(),
            obito = round(100*mean(is.na(obito)),1),
            cid = round(100*mean(is.na(cid)),1),
            cbo = round(100*mean(is.na(cbo)),1),
            parte = round(100*mean(is.na(parte_corpo)),1),
            idade = round(100*mean(is.na(idade)),1), .groups="drop")
print(as.data.frame(aus), row.names = FALSE)
write.csv(aus, file.path(out_dir, "robustez_ausencia.csv"), row.names = FALSE)

cat("\nParte do corpo: valores ausentes =", sum(is.na(dados$parte_corpo)),
    "| categorias 'Ignorado' =", sum(dados$parte_grupo == "Ignorado"), "\n")

cat("\nMortalidade proporcional: análise de sensibilidade aos ausentes\n")
mort <- comp %>% group_by(grupo_ocup) %>%
  summarise(n = n(), info = sum(!is.na(obito)), obitos = sum(obito == 1, na.rm = TRUE),
            ausentes = sum(is.na(obito)),
            p_obs = 100*obitos/info,
            li = 100*prop_ci(obitos, info)[2], ls = 100*prop_ci(obitos, info)[3],
            p_min = 100*obitos/n, p_max = 100*(obitos+ausentes)/n,
            esp_mar = obitos + ausentes*(obitos/info), .groups = "drop") %>%
  mutate(p_esp = 100*esp_mar/n)
print(as.data.frame(mort %>% mutate(across(where(is.numeric), ~round(.x,2)))), row.names = FALSE)
write.csv(mort, file.path(out_dir, "robustez_mortalidade.csv"), row.names = FALSE)

cat("\nTeste exato de Fisher em três cenários (óbito x grupo):\n")
cen <- list(
  "observado (ausentes excluídos)" = comp %>% filter(!is.na(obito)),
  "ausentes = não óbito"           = comp %>% mutate(obito = replace_na(obito, 0)),
  "ausentes = óbito"               = comp %>% mutate(obito = replace_na(obito, 1))
)
for (nm in names(cen)) {
  tb <- table(cen[[nm]]$grupo_ocup, cen[[nm]]$obito)
  ft <- fisher.test(tb, simulate.p.value = TRUE, B = 1e5)
  cat(sprintf("%-34s p = %.4f\n", nm, ft$p.value))
}

## ===========================================================================
## 3. RAZÃO DE PREVALÊNCIA: VARIÂNCIA ROBUSTA E AJUSTE
## ===========================================================================
cat("\n\n##############################################################\n")
cat("# 3. RAZÃO DE PREVALÊNCIA (POISSON MODIFICADO, VARIÂNCIA ROBUSTA)\n")
cat("##############################################################\n")

comp <- comp %>% mutate(
  trajeto = as.numeric(tipo_acidente == "Trajeto"),
  dedos   = as.numeric(parte_grupo == "Dedos"),
  seculo  = case_when(
    cnae_secao == "Q Saúde e serviços sociais" ~ "Saúde",
    cnae_secao == "G Comércio" ~ "Comércio",
    cnae_secao == "C Indústria" ~ "Indústria",
    cnae_secao == "I Alimentação/hospedagem" ~ "Alimentação",
    cnae_secao == "K Financeiro" ~ "Financeiro",
    TRUE ~ "Outros setores"),
  seculo = factor(seculo),
  grupo_ocup = relevel(grupo_ocup, ref = "Enfermagem"))

modelos <- function(out, dados_mod, rotulo) {
  forms <- list(
    "bruto" = as.formula(paste(out, "~ grupo_ocup")),
    "ajustado sexo/idade/ano" = as.formula(paste(out, "~ grupo_ocup + sexo + faixa_etaria + factor(ano)")),
    "ajustado + setor" = as.formula(paste(out, "~ grupo_ocup + sexo + faixa_etaria + factor(ano) + seculo"))
  )
  for (nm in names(forms)) {
    m <- glm(forms[[nm]], family = poisson, data = dados_mod)
    V <- vcovHC(m, type = "HC1")
    ct <- coeftest(m, vcov. = V)
    rr <- exp(cbind(RP = ct[,1], li = ct[,1] - 1.96*ct[,2], ls = ct[,1] + 1.96*ct[,2]))
    idx <- grep("grupo_ocup", rownames(rr))
    cat("\n--", rotulo, "|", out, "|", nm, "| n =", nrow(dados_mod), "\n")
    print(round(rr[idx, , drop = FALSE], 3))
  }
}

for (y in c("trajeto", "dedos")) modelos(y, comp, "comparação do manuscrito (sem adm./comércio)")

# sensibilidade: incluir administrativo/comércio em 'demais ocupações'
comp_full <- dados %>%
  filter(grupo_ocup %in% c("Enfermagem", "Outros da saúde", "Demais ocupações", "Administrativo/comércio")) %>%
  mutate(grupo_ocup = case_when(grupo_ocup == "Administrativo/comércio" ~ "Demais ocupações",
                                TRUE ~ as.character(grupo_ocup)),
         grupo_ocup = factor(grupo_ocup, levels = c("Enfermagem", "Outros da saúde", "Demais ocupações")),
         trajeto = as.numeric(tipo_acidente == "Trajeto"),
         dedos = as.numeric(parte_grupo == "Dedos"),
         seculo = case_when(
           cnae_secao == "Q Saúde e serviços sociais" ~ "Saúde",
           cnae_secao == "G Comércio" ~ "Comércio",
           cnae_secao == "C Indústria" ~ "Indústria",
           cnae_secao == "I Alimentação/hospedagem" ~ "Alimentação",
           cnae_secao == "K Financeiro" ~ "Financeiro",
           TRUE ~ "Outros setores"),
         seculo = factor(seculo)) %>%
  filter(!is.na(seculo))
modelos("trajeto", comp_full, "sensibilidade: adm./comércio incluído em demais")

# exposição biológica (evita célula zero de adm./comércio): E1 e E2
for (y in c("E1_amplo", "E2_z20")) {
  comp[[y]] <- as.numeric(comp[[y]])
  # sem ajuste por setor: colinearidade estrutural (97,5% da enfermagem na seção Q)
  m1 <- glm(as.formula(paste(y, "~ grupo_ocup")), family = poisson, data = comp)
  m2 <- glm(as.formula(paste(y, "~ grupo_ocup + sexo + faixa_etaria + factor(ano)")),
            family = poisson, data = comp)
  for (mm in list(list(m1,"bruto"), list(m2,"ajustado sexo/idade/ano"))) {
    m <- mm[[1]]; ct <- coeftest(m, vcov. = vcovHC(m, type = "HC1"))
    rr <- exp(cbind(RP = ct[,1], li = ct[,1]-1.96*ct[,2], ls = ct[,1]+1.96*ct[,2]))
    idx <- grep("grupo_ocup", rownames(rr))
    cat("
-- exposição biológica |", y, "|", mm[[2]], "| n =", nrow(comp), "
")
    print(round(rr[idx, , drop = FALSE], 3))
  }
}

## ===========================================================================
## 4. ESTABILIDADE DA ACM
## ===========================================================================
cat("\n\n##############################################################\n")
cat("# 4. ACM: INÉRCIA, TESTE DE PERMUTAÇÃO E BOOTSTRAP\n")
cat("##############################################################\n")

rotulos_cbo <- c(
  "2235"="Enfermeiros", "3222"="Técnicos/aux. de enfermagem",
  "3242"="Técnicos em patologia clínica", "2236"="Fisioterapeutas",
  "5211"="Vendedores do comércio varejista", "4110"="Auxiliares administrativos",
  "5142"="Limpeza/manutenção de edifícios", "5143"="Faxineiros/aux. de limpeza",
  "5134"="Garçons, copeiros e barmen", "5132"="Cozinheiros",
  "4211"="Operadores de caixa", "4141"="Almoxarifes e armazenistas",
  "4221"="Recepcionistas", "5191"="Motoboys/ciclistas",
  "7825"="Motoristas de caminhão", "7832"="Ajudantes de motorista",
  "7152"="Pedreiros", "7170"="Serventes de obras", "7243"="Soldadores",
  "8281"="Oleiros (cerâmica)", "8485"="Açougueiros e magarefes",
  "7842"="Alimentadores de linha", "1417"="Gerentes de banco/produção",
  "4132"="Caixas de banco", "5111"="Trabalhadores de hotelaria",
  "5135"="Auxiliares de cozinha", "4223"="Telefonistas",
  "7233"="Pintores", "7151"="Operadores de máquinas de obra",
  "5152"="Aux. de laboratório/agentes de saúde", "5173"="Vigilantes",
  "5174"="Porteiros", "8483"="Padeiros", "7823"="Motoristas de veículo leve")
dados <- dados %>% mutate(cbo_rotulo = ifelse(cbo_familia %in% names(rotulos_cbo),
                                              rotulos_cbo[cbo_familia],
                                              paste0("Família ", cbo_familia)))
top10 <- dados %>% filter(!is.na(cbo_familia)) %>% count(cbo_familia, cbo_rotulo, name = "n") %>%
  arrange(desc(n)) %>% slice(1:10)
d_acm <- dados %>%
  filter(cbo_familia %in% top10$cbo_familia, !is.na(cid_cap), !is.na(parte_grupo),
         !is.na(agente_grupo), !is.na(sexo), !is.na(faixa_etaria), sexo != "Ignorado",
         cid_cap != "Ignorado", parte_grupo != "Ignorado", agente_grupo != "Ignorado") %>%
  mutate(cid_cap = fct_lump(cid_cap, n = 5), parte_grupo = fct_lump(parte_grupo, n = 5),
         agente_grupo = fct_lump(agente_grupo, n = 5),
         sexo = factor(sexo), faixa_etaria = factor(faixa_etaria),
         ocupacao = factor(cbo_rotulo)) %>%
  mutate(cid_cap = fct_recode(cid_cap, `Outros CID` = "Other"),
         parte_grupo = fct_recode(parte_grupo, `Outras partes` = "Other"),
         agente_grupo = fct_recode(agente_grupo, `Outros agentes` = "Outros"))
vars_acm <- c("ocupacao","sexo","faixa_etaria","cid_cap","parte_grupo","agente_grupo")
cat("N na ACM:", nrow(d_acm), "\n")
mca <- MCA(d_acm[, vars_acm], graph = FALSE, ncp = 5)
obs_inercia <- sum(mca$eig[1:2, 2])
cat("Inércia eixos 1-2:", round(obs_inercia, 1), "%\n")
print(round(mca$eig, 2))

# teste de permutação: permutar cada variável independentemente
B_perm <- 499
inercias <- numeric(B_perm)
for (b in 1:B_perm) {
  d_perm <- d_acm
  for (v in vars_acm) d_perm[[v]] <- sample(d_perm[[v]])
  m <- MCA(d_perm[, vars_acm], graph = FALSE, ncp = 2)
  inercias[b] <- sum(m$eig[1:2, 2])
}
p_perm <- (1 + sum(inercias >= obs_inercia)) / (B_perm + 1)
cat("Permutação: média", round(mean(inercias),1), "| p95", round(quantile(inercias,.95),1),
    "| p empírico =", round(p_perm, 3), "\n")
write.csv(data.frame(obs = obs_inercia, perm = inercias),
          file.path(out_dir, "robustez_acm_permutacao.csv"), row.names = FALSE)

# bootstrap das coordenadas das categorias
coord_obs <- mca$var$coord[, 1:2]
rv_coef <- function(A, B) {
  A <- scale(A, center = TRUE, scale = FALSE); B <- scale(B, center = TRUE, scale = FALSE)
  sum(crossprod(A, B)^2) / sqrt(sum(crossprod(A, A)^2) * sum(crossprod(B, B)^2))
}
B_boot <- 499
rvs <- numeric(B_boot); sinal_e1 <- logical(B_boot); sinal_e2 <- logical(B_boot)
r1v <- numeric(B_boot); r2v <- numeric(B_boot)
cat_e1 <- grep("^Enfermeiros", rownames(coord_obs), value = TRUE)[1]
cat_e2 <- grep("^T.cnicos", rownames(coord_obs), value = TRUE)[1]
for (b in 1:B_boot) {
  idx <- sample(nrow(d_acm), replace = TRUE)
  m <- tryCatch(MCA(d_acm[idx, vars_acm], graph = FALSE, ncp = 2), error = function(e) NULL)
  if (is.null(m)) { rvs[b] <- NA; next }
  co <- m$var$coord[, 1:2, drop = FALSE]
  com <- intersect(rownames(coord_obs), rownames(co))
  rvs[b] <- rv_coef(coord_obs[com, , drop = FALSE], co[com, , drop = FALSE])
  sinal_e1[b] <- sign(co[cat_e1, 1]) == sign(coord_obs[cat_e1, 1])
  sinal_e2[b] <- sign(co[cat_e2, 2]) == sign(coord_obs[cat_e2, 2])
  r1v[b] <- abs(cor(coord_obs[com, 1], co[com, 1]))
  r2v[b] <- abs(cor(coord_obs[com, 2], co[com, 2]))
}
cat("Bootstrap (", B_boot, "): RV mediana =", round(median(rvs, na.rm=TRUE),3),
    "| p5 =", round(quantile(rvs,.05,na.rm=TRUE),3),
    "| % RV>0,8 =", round(100*mean(rvs>0.8,na.rm=TRUE),1), "\n")
cat("Correlacao absoluta por eixo: eixo1 mediana =", round(median(r1v,na.rm=TRUE),3),
    "| eixo2 mediana =", round(median(r2v,na.rm=TRUE),3),
    "| % >0,8: eixo1 =", round(100*mean(r1v>0.8,na.rm=TRUE),1),
    "| eixo2 =", round(100*mean(r2v>0.8,na.rm=TRUE),1), "\n")
write.csv(data.frame(rv = rvs, r1 = r1v, r2 = r2v, sinal_e1 = sinal_e1, sinal_e2 = sinal_e2),
          file.path(out_dir, "robustez_acm_bootstrap.csv"), row.names = FALSE)

## ===========================================================================
## 5. MORTALIDADE PROPORCIONAL: DENOMINADORES E LIMITES
## ===========================================================================
cat("\n\n##############################################################\n")
cat("# 5. MORTALIDADE PROPORCIONAL REGISTRADA (não letalidade da exposição)\n")
cat("##############################################################\n")
print(as.data.frame(mort %>% mutate(across(where(is.numeric), ~round(.x,2)))), row.names = FALSE)
cat("\nÓbitos totais:", sum(dados$obito == 1, na.rm = TRUE),
    "| registros com informação:", sum(!is.na(dados$obito)), "\n")
cat("Se a mortalidade observada nas demais ocupações (0,68%) se aplicasse à enfermagem,\n")
cat("seriam esperados", round(0.0068 * 504, 1), "óbitos entre os 504 registros com informação.\n")
cat("Limite superior exato (0/504, IC95% Wilson):", round(100*prop_ci(0,504)[3], 2), "%\n")

## ===========================================================================
## 6. SÉRIE TEMPORAL: COBERTURA E TENDÊNCIA
## ===========================================================================
cat("\n\n##############################################################\n")
cat("# 6. SÉRIE MENSAL, COBERTURA E TENDÊNCIA\n")
cat("##############################################################\n")

serie <- dados %>% filter(!is.na(ano_mes)) %>% count(ano_mes, name = "n") %>%
  complete(ano_mes = seq(min(ano_mes), max(ano_mes), by = "month"), fill = list(n = 0)) %>%
  mutate(t = as.numeric(ano_mes - min(ano_mes))/30.44,
         pos_covid = as.numeric(ano_mes >= as.Date("2020-03-01")),
         pos_covid_t = t * pos_covid)
# lacunas documentadas no manuscrito
lacunas_doc <- c(seq(as.Date("2022-01-01"), as.Date("2022-05-01"), by = "month"),
                 as.Date("2023-06-01"),
                 seq(as.Date("2024-09-01"), as.Date("2024-12-01"), by = "month"))
serie <- serie %>% mutate(gap_doc = as.numeric(ano_mes %in% lacunas_doc))
# regra objetiva: contagem < 50% da mediana móvel centrada de 7 meses
serie <- serie %>% mutate(med7 = zoo::rollmedian(n, 7, fill = NA, align = "center"),
                          gap_low = as.numeric(!is.na(med7) & n < 0.5 * med7))
cat("Meses com contagem < 50% da mediana móvel (7 meses):\n")
print(as.data.frame(serie[serie$gap_low == 1, c("ano_mes","n","med7")]))
cat("\nLacunas documentadas:", format(min(lacunas_doc), "%Y-%m"), "a",
    format(max(lacunas_doc), "%Y-%m"), "| n meses =", sum(serie$gap_doc), "\n")

ajusta <- function(d, form, rotulo) {
  m <- glm(form, family = quasipoisson, data = d)
  V <- NeweyWest(m, lag = 6, prewhite = FALSE, adjust = TRUE)
  ct <- coeftest(m, vcov. = V)
  b <- ct["t", 1]; se <- ct["t", 2]
  cat(sprintf("%-46s IRR/mês = %.4f [%.4f; %.4f] p = %.3f | dispersão = %.1f | n = %d\n",
              rotulo, exp(b), exp(b - 1.96*se), exp(b + 1.96*se), ct["t", 4],
              summary(m)$deviance/summary(m)$df.residual, nrow(d)))
  invisible(ct)
}
cat("\nModelos quasi-Poisson com erro-padrão HAC (Newey-West, lag 6):\n")
ajusta(serie, n ~ t + pos_covid, "A. todos os meses (especificação original)")
ajusta(serie, n ~ t + pos_covid + gap_doc, "B. todos + indicador de lacuna documentada")
ajusta(serie %>% filter(gap_doc == 0), n ~ t + pos_covid, "C. excluindo lacunas documentadas")
ajusta(serie, n ~ t + pos_covid + gap_low, "D. todos + indicador de lacuna empírica")
ajusta(serie %>% filter(gap_low == 0), n ~ t + pos_covid, "E. excluindo lacunas empíricas")

# modelo segmentado: nível e inclinação
m_seg <- glm(n ~ t + pos_covid + pos_covid_t, family = quasipoisson, data = serie)
V_seg <- NeweyWest(m_seg, lag = 6, prewhite = FALSE, adjust = TRUE)
ct_seg <- coeftest(m_seg, vcov. = V_seg)
cat("\nModelo segmentado (mudança de nível e de inclinação em 2020-03):\n"); print(round(ct_seg, 4))
b1 <- ct_seg["t", 1]; b2 <- ct_seg["pos_covid_t", 1]
V <- V_seg[c("t","pos_covid_t"), c("t","pos_covid_t")]
se_pos <- sqrt(V[1,1] + V[2,2] + 2*V[1,2])
cat("Inclinação pós-2020: IRR/mês =", round(exp(b1 + b2), 4),
    "[", round(exp(b1 + b2 - 1.96*se_pos), 4), ";", round(exp(b1 + b2 + 1.96*se_pos), 4), "]\n")

# autocorrelação dos resíduos
res <- residuals(m_seg, type = "pearson")
cat("ACF(1) dos resíduos:", round(acf(res, plot = FALSE)$acf[2], 3),
    "| Ljung-Box p =", round(Box.test(res, lag = 12, type = "Ljung-Box")$p.value, 3), "\n")

# --- tabela de sensibilidade da tendência (reprodutível) ---
ajusta_tab <- function(d, form, rotulo) {
  m <- glm(form, family = quasipoisson, data = d)
  ct <- coeftest(m, vcov. = NeweyWest(m, lag = 6, prewhite = FALSE, adjust = TRUE))
  data.frame(modelo = rotulo, irr = exp(ct["t",1]),
             li = exp(ct["t",1] - 1.96*ct["t",2]),
             ls = exp(ct["t",1] + 1.96*ct["t",2]),
             p = ct["t",4], n = nrow(d))
}
tr <- rbind(
  ajusta_tab(serie, n ~ t + pos_covid, "A. todos os meses"),
  ajusta_tab(serie, n ~ t + pos_covid + gap_doc, "B. todos + lacuna documentada"),
  ajusta_tab(serie[serie$gap_doc == 0, ], n ~ t + pos_covid, "C. sem lacunas documentadas"),
  ajusta_tab(serie, n ~ t + pos_covid + gap_low, "D. todos + lacuna empírica"),
  ajusta_tab(serie[serie$gap_low == 0, ], n ~ t + pos_covid, "E. sem lacunas empíricas")
)
tr <- rbind(tr, data.frame(modelo = "F. inclinação pós-2020 (segmentado)",
                           irr = exp(b1 + b2), li = exp(b1 + b2 - 1.96*se_pos),
                           ls = exp(b1 + b2 + 1.96*se_pos), p = NA, n = nrow(serie)))
write.csv(tr, file.path(out_dir, "robustez_tendencia.csv"), row.names = FALSE)


sink()
cat("Log gravado em", file.path(aud_dir, "log_robustez.txt"), "\n")
