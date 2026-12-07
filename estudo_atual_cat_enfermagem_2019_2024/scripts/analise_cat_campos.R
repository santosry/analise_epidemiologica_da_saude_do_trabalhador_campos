###############################################################################
# Perfil dos acidentes e doenças do trabalho notificados por CAT em
# Campos dos Goytacazes/RJ (2019-2024): a enfermagem em perspectiva comparada
#
# Fonte: microdados abertos de CAT do INSS (dadosabertos.inss.gov.br)
# Base consolidada: campos_cat.csv (gerada por filtrar_campos.py)
# Saídas: out/*.csv (tabelas), fig/*.png (figuras), out/log_analises.txt
###############################################################################

suppressPackageStartupMessages({
  library(dplyr); library(tidyr); library(stringr); library(lubridate)
  library(ggplot2); library(scales); library(forcats); library(purrr)
  library(FactoMineR); library(factoextra); library(patchwork)
})

set.seed(2024)
dir.create("out", showWarnings = FALSE)
dir.create("fig", showWarnings = FALSE)
log_con <- file("out/log_analises.txt", open = "wt")
sink(log_con, split = TRUE)

# renderiza figuras via PDF (o dispositivo PNG deste ambiente não desenha as fontes)
salvar <- function(arquivo, grafico, w, h, res = 300) {
  pdf_tmp <- sub("\\.png$", ".pdf", arquivo)
  ggsave(pdf_tmp, grafico, width = w, height = h, device = cairo_pdf)
  system2("pdftoppm", c("-png", "-r", as.character(res), "-singlefile", pdf_tmp,
                        sub("\\.png$", "", arquivo)), stdout = FALSE, stderr = FALSE)
  if (file.exists(pdf_tmp)) file.remove(pdf_tmp)
}

tema <- theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(),
        plot.title = element_text(face = "bold", size = 12),
        plot.subtitle = element_text(size = 10, colour = "grey30"),
        legend.position = "bottom")

cat("=====================================================================\n")
cat("ANÁLISES - CAT CAMPOS DOS GOYTACAZES 2019-2024\n")
cat("Data de execução:", format(Sys.time()), "\n")
cat("R:", R.version.string, "\n")
cat("=====================================================================\n\n")

###############################################################################
# 1. LEITURA E LIMPEZA
###############################################################################
dados <- read.csv("campos_cat.csv", stringsAsFactors = FALSE, encoding = "UTF-8",
                  na.strings = c("", "NA"))

# conserta mojibake residual (ex.: "TÃ­pico" -> "Típico") e apara espaços
corrige <- function(x) {
  x <- str_trim(x)
  idx <- !is.na(x) & str_detect(x, "Ã")
  x[idx] <- iconv(x[idx], from = "UTF-8", to = "latin1")
  x[idx] <- iconv(x[idx], from = "latin1", to = "UTF-8")
  str_squish(x)
}
dados[] <- lapply(dados, function(x) if (is.character(x)) corrige(x) else x)

cat("Registros brutos:", nrow(dados), "\n")

# deduplicação: o INSS republica o mesmo CAT em snapshots mensais sucessivos
antes <- nrow(dados)
dados <- dados %>% distinct(across(-arquivo), .keep_all = TRUE)
cat("Registros após deduplicação:", nrow(dados),
    " (removidos", antes - nrow(dados), "duplicados)\n\n")

# datas em dois formatos: DD/MM/AAAA e AAAA/MM
parse_data <- function(x) {
  d1 <- dmy(x, quiet = TRUE)
  d2 <- ym(x, quiet = TRUE)
  d3 <- ymd(x, quiet = TRUE)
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

###############################################################################
# 2. VARIÁVEIS DERIVADAS
###############################################################################
dados <- dados %>%
  mutate(
    ano = year(data_acidente),
    mes = month(data_acidente),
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
    afastamento = !is.na(data_afastamento),
    tipo_acidente = case_when(str_detect(tipo_acidente, "^Traj") ~ "Trajeto",
                              str_detect(tipo_acidente, "^Doen") ~ "Doença do trabalho",
                              str_detect(tipo_acidente, "^T") ~ "Típico",
                              TRUE ~ "Ignorado"),
    cbo_familia = substr(cbo, 1, 4),
    cbo_grupo   = substr(cbo, 1, 1),
    # grupos ocupacionais de interesse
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
    grande_grupo = factor(case_when(
      cbo_grupo == "1" ~ "1 Dirigentes",
      cbo_grupo == "2" ~ "2 Profissionais nível superior",
      cbo_grupo == "3" ~ "3 Técnicos nível médio",
      cbo_grupo == "4" ~ "4 Serviços administrativos",
      cbo_grupo == "5" ~ "5 Serviços/vendedores",
      cbo_grupo == "6" ~ "6 Agropecuários",
      cbo_grupo %in% c("7","8") ~ "7-8 Produção industrial",
      cbo_grupo == "9" ~ "9 Manutenção",
      TRUE ~ "Não informado")),
    # capítulos da CID-10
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
    # grupos de parte do corpo
    parte_grupo = case_when(
      str_detect(parte_corpo, "Dedo") ~ "Dedos",
      str_detect(parte_corpo, "^Mao|^Mão|Punho") ~ "Mão/punho",
      str_detect(parte_corpo, "Ombro|Braco|Braço|Cotovelo") ~ "Membro superior",
      str_detect(parte_corpo, "Joelho|Perna|Perna|Tornozelo|Pe |Pé") ~ "Membro inferior",
      str_detect(parte_corpo, "Coluna|Costas|Torax|Tórax|Dorso") ~ "Tronco",
      str_detect(parte_corpo, "Cabeca|Cabeça|Olho|Face") ~ "Cabeça/face",
      str_detect(parte_corpo, "Multipl|Múltipl|Membros Super|Membros Infer|Corpo") ~ "Múltiplas",
      is.na(parte_corpo) ~ "Ignorado",
      TRUE ~ "Outras"),
    # grupos de agente causador
    agente_grupo = case_when(
      str_detect(agente, "Motocicl|Motocic") ~ "Motocicleta",
      str_detect(agente, "Veiculo|Veículo|Caminh|Carro|Automov|Bicicleta") ~ "Veículo (exceto moto)",
      str_detect(agente, "Infeccios|Biológico|Biologico|Material Biol") ~ "Agente biológico",
      str_detect(agente, "Quimic|Quím") ~ "Agente químico",
      str_detect(agente, "Maquina|Máquina|Equipamento") ~ "Máquinas/equipamentos",
      str_detect(agente, "Chao|Chão|Piso|Escada|Superficie|Superfície") ~ "Piso/escada",
      str_detect(agente, "Ferramenta|Objeto|Material") ~ "Ferramenta/objeto",
      str_detect(agente, "Esforco|Esforço|Sobrecarga|Ergonom") ~ "Esforço/ergonomia",
      str_detect(agente, "Calor|Frio|Radiac|Radiac|Ruido|Ruído") ~ "Físico",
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
    # seção CNAE (divisão de 2 dígitos)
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

# rótulos das famílias ocupacionais mais frequentes
rotulos_cbo <- c(
  "2235" = "Enfermeiros", "3222" = "Técnicos/aux. de enfermagem",
  "3242" = "Técnicos em patologia clínica", "2236" = "Fisioterapeutas",
  "5211" = "Vendedores do comércio varejista", "4110" = "Auxiliares administrativos",
  "5142" = "Limpeza/manutenção de edifícios", "5143" = "Faxineiros/aux. de limpeza",
  "5134" = "Garçons, copeiros e barmen", "5132" = "Cozinheiros",
  "4211" = "Operadores de caixa", "4141" = "Almoxarifes e armazenistas",
  "4221" = "Recepcionistas", "5191" = "Motoboys/ciclistas",
  "7825" = "Motoristas de caminhão", "7832" = "Ajudantes de motorista",
  "7152" = "Pedreiros", "7170" = "Serventes de obras", "7243" = "Soldadores",
  "8281" = "Oleiros (cerâmica)", "8485" = "Açougueiros e magarefes",
  "7842" = "Alimentadores de linha", "1417" = "Gerentes de banco/produção",
  "4132" = "Caixas de banco", "5111" = "Trabalhadores de hotelaria",
  "5135" = "Auxiliares de cozinha", "4223" = "Telefonistas",
  "7233" = "Pintores", "7151" = "Operadores de máquinas de obra",
  "5152" = "Aux. de laboratório/agentes de saúde", "5173" = "Vigilantes",
  "5174" = "Porteiros", "8483" = "Padeiros", "7823" = "Motoristas de veículo leve"
)
dados <- dados %>%
  mutate(cbo_rotulo = ifelse(cbo_familia %in% names(rotulos_cbo),
                             rotulos_cbo[cbo_familia],
                             paste0("Família ", cbo_familia)))

saveRDS(dados, "out/cat_campos_analitico.rds")

cat("Período:", min(dados$ano, na.rm = TRUE), "-", max(dados$ano, na.rm = TRUE), "\n")
cat("Registros com data válida:", sum(!is.na(dados$ano)), "\n")
cat("Registros com idade válida:", sum(!is.na(dados$idade)), "\n")
cat("Registros com CBO:", sum(!is.na(dados$cbo)), "\n")
cat("Registros com CID:", sum(!is.na(dados$cid)), "\n")
cat("Registros com CNAE:", sum(!is.na(dados$cnae)), "\n")
cat("Registros com óbito informado:", sum(!is.na(dados$obito)), "\n\n")

###############################################################################
# 3. SÉRIE TEMPORAL
###############################################################################
tab_ano <- dados %>% filter(!is.na(ano)) %>%
  count(ano, name = "n") %>%
  mutate(prop = round(100 * n / sum(n), 1),
         enfermagem = dados %>% filter(!is.na(ano)) %>% count(ano, grupo_ocup) %>%
           filter(grupo_ocup == "Enfermagem") %>% pull(n))
write.csv(tab_ano, "out/tab_ano.csv", row.names = FALSE)
cat("== Tabela 1. Volume anual de CAT ==\n"); print(tab_ano)

serie_mes <- dados %>% filter(!is.na(ano_mes)) %>%
  count(ano_mes, name = "n") %>%
  complete(ano_mes = seq(min(ano_mes), max(ano_mes), by = "month"), fill = list(n = 0)) %>%
  mutate(mm3 = zoo::rollmean(n, 3, fill = NA, align = "center"),
         anual = mean(n) * 12,
         covid = ifelse(ano_mes >= as.Date("2020-03-01") & ano_mes <= as.Date("2020-12-01"),
                        "Período COVID-19", "Fora"))
write.csv(serie_mes, "out/tab_serie_mensal.csv", row.names = FALSE)

g1 <- ggplot(serie_mes, aes(ano_mes, n)) +
  annotate("rect", xmin = as.Date("2022-01-01"), xmax = as.Date("2022-05-31"),
           ymin = -Inf, ymax = Inf, fill = "grey85", alpha = .6) +
  annotate("rect", xmin = as.Date("2024-09-01"), xmax = as.Date("2024-12-31"),
           ymin = -Inf, ymax = Inf, fill = "grey85", alpha = .6) +
  geom_line(colour = "grey60", linewidth = .4) +
  geom_point(aes(colour = covid), size = 1.6) +
  geom_line(aes(y = mm3), colour = "#1f4e79", linewidth = 1) +
  scale_colour_manual(values = c("Fora" = "#2e75b6", "Período COVID-19" = "#c00000"), name = NULL) +
  scale_x_date(date_breaks = "6 months", date_labels = "%m/%Y") +
  labs(title = "CAT com município do empregador em Campos dos Goytacazes",
       subtitle = "Série mensal, 2019-2024 (linha azul: média móvel de 3 meses; áreas cinza: cobertura incompleta dos arquivos)",
       x = NULL, y = "Nº de CAT") +
  tema + theme(axis.text.x = element_text(angle = 45, hjust = 1))
salvar("fig/fig1_serie_mensal.png", g1, 9, 4.2)

# modelo de Poisson para a série mensal (tendência + efeito COVID)
serie_mes$t <- as.numeric(serie_mes$ano_mes - min(serie_mes$ano_mes)) / 30.44
serie_mes$pos_covid <- as.numeric(serie_mes$ano_mes >= as.Date("2020-03-01"))
m_pois <- glm(n ~ t + pos_covid, family = quasipoisson, data = serie_mes)
cat("\n== Modelo quasi-Poisson - série mensal (tendência e COVID) ==\n")
print(summary(m_pois)$coefficients)
cat("IRR tendência mensal:", round(exp(coef(m_pois)["t"]), 4),
    "| IRR pós-COVID:", round(exp(coef(m_pois)["pos_covid"]), 4), "\n")
cat("Dispersão (quasi-Poisson):", round(summary(m_pois)$deviance /
    summary(m_pois)$df.residual, 2), "\n")
cat("IC95% tendência:", round(exp(confint(m_pois)["t", ]), 4),
    "| IC95% pós-COVID:", round(exp(confint(m_pois)["pos_covid", ]), 4), "\n\n")
capture.output(summary(m_pois), file = "out/modelo_poisson_serie.txt")

###############################################################################
# 4. PERFIL GERAL
###############################################################################
perfil <- function(var, titulo, arquivo) {
  t <- dados %>% filter(!is.na(.data[[var]])) %>%
    count(.data[[var]], name = "n") %>% mutate(prop = round(100 * n / sum(n), 1)) %>%
    arrange(desc(n))
  names(t)[1] <- var
  write.csv(t, arquivo, row.names = FALSE)
  cat("\n==", titulo, "==\n"); print(head(t, 15))
  invisible(t)
}
cat("\n#####################################################################\n")
cat("# 4. PERFIL GERAL DA POPULAÇÃO DE CAT\n")
cat("#####################################################################\n")
perfil("sexo", "Sexo", "out/tab_sexo.csv")
perfil("faixa_etaria", "Faixa etária", "out/tab_faixa.csv")
cat("\nIdade: média", round(mean(dados$idade, na.rm = TRUE), 1),
    "| mediana", round(median(dados$idade, na.rm = TRUE), 1),
    "| DP", round(sd(dados$idade, na.rm = TRUE), 1), "\n")
perfil("tipo_acidente", "Tipo de acidente", "out/tab_tipo.csv")
perfil("cid_cap", "Capítulo CID-10", "out/tab_cid_cap.csv")
perfil("natureza_grupo", "Natureza da lesão", "out/tab_natureza.csv")
perfil("parte_grupo", "Parte do corpo", "out/tab_parte.csv")
perfil("agente_grupo", "Agente causador", "out/tab_agente.csv")
perfil("cnae_secao", "Seção CNAE", "out/tab_cnae_secao.csv")
perfil("grande_grupo", "Grande grupo CBO", "out/tab_grande_grupo.csv")

# CID-10 códigos mais frequentes
tab_cid <- dados %>% filter(!is.na(cid)) %>% count(cid, name = "n") %>%
  mutate(prop = round(100 * n / sum(n), 2)) %>% arrange(desc(n))
write.csv(tab_cid, "out/tab_cid_codigos.csv", row.names = FALSE)
cat("\n== 15 CID-10 mais frequentes ==\n"); print(head(tab_cid, 15))

# ocupações mais frequentes
tab_cbo <- dados %>% filter(!is.na(cbo_familia)) %>%
  count(cbo_familia, cbo_rotulo, name = "n") %>%
  mutate(prop = round(100 * n / sum(n), 1)) %>% arrange(desc(n))
write.csv(tab_cbo, "out/tab_cbo_familias.csv", row.names = FALSE)
cat("\n== 20 famílias ocupacionais mais frequentes ==\n"); print(head(tab_cbo, 20))

tab_cnae <- dados %>% filter(!is.na(cnae)) %>%
  count(cnae, name = "n") %>% mutate(prop = round(100 * n / sum(n), 1)) %>%
  arrange(desc(n))
write.csv(tab_cnae, "out/tab_cnae_divisoes.csv", row.names = FALSE)
cat("\n== 12 divisões CNAE mais frequentes ==\n"); print(head(tab_cnae, 12))

###############################################################################
# 5. ENFERMAGEM VERSUS DEMAIS GRUPOS
###############################################################################
cat("\n#####################################################################\n")
cat("# 5. COMPARAÇÃO ENTRE GRUPOS OCUPACIONAIS\n")
cat("#####################################################################\n")

d_comp <- dados %>% filter(grupo_ocup %in% c("Enfermagem", "Outros da saúde", "Demais ocupações")) %>%
  mutate(grupo_ocup = droplevels(grupo_ocup))
cat("N na comparação:", nrow(d_comp), "\n")
print(table(d_comp$grupo_ocup))

# tabela de perfil por grupo
resumo_grupo <- function(var) {
  d_comp %>% filter(!is.na(.data[[var]])) %>% count(grupo_ocup, .data[[var]]) %>%
    group_by(grupo_ocup) %>% mutate(prop = round(100 * n / sum(n), 1)) %>% ungroup() %>%
    pivot_wider(names_from = grupo_ocup, values_from = c(n, prop), values_fill = 0)
}
for (v in c("sexo", "faixa_etaria", "tipo_acidente", "cid_cap", "parte_grupo",
            "agente_grupo", "natureza_grupo", "cnae_secao")) {
  write.csv(resumo_grupo(v), paste0("out/perfil_", v, "_por_grupo.csv"), row.names = FALSE)
}

# idade por grupo
cat("\n== Idade por grupo ocupacional ==\n")
print(d_comp %>% group_by(grupo_ocup) %>%
        summarise(n = n(), media = round(mean(idade, na.rm = TRUE), 1),
                  mediana = round(median(idade, na.rm = TRUE), 1),
                  dp = round(sd(idade, na.rm = TRUE), 1),
                  p25 = round(quantile(idade, .25, na.rm = TRUE), 1),
                  p75 = round(quantile(idade, .75, na.rm = TRUE), 1)))
cat("\nKruskal-Wallis idade ~ grupo:\n")
print(kruskal.test(idade ~ grupo_ocup, data = d_comp))

# testes de independência
teste <- function(var) {
  tb <- table(d_comp$grupo_ocup, d_comp[[var]])
  tb <- tb[rowSums(tb) > 0, colSums(tb) > 0]
  ct <- suppressWarnings(chisq.test(tb))
  vc <- sqrt(ct$statistic / (sum(tb) * (min(dim(tb)) - 1)))
  data.frame(variavel = var, qui2 = round(as.numeric(ct$statistic), 1),
             gl = as.numeric(ct$parameter), p = signif(ct$p.value, 3),
             V_cramer = round(as.numeric(vc), 3))
}
testes <- bind_rows(lapply(c("sexo", "faixa_etaria", "tipo_acidente", "cid_cap",
                             "parte_grupo", "agente_grupo", "natureza_grupo"), teste))
write.csv(testes, "out/testes_qui_quadrado.csv", row.names = FALSE)
cat("\n== Testes de independência (grupo ocupacional x variáveis) ==\n"); print(testes)

# gravidade: proporção de trajeto, óbito e afastamento
cat("\n== Indicadores de gravidade por grupo ==\n")
grav <- d_comp %>% group_by(grupo_ocup) %>%
  summarise(n = n(),
            trajeto = round(100 * mean(tipo_acidente == "Trajeto"), 1),
            obito = round(100 * mean(obito == 1, na.rm = TRUE), 2),
            obitos_n = sum(obito == 1, na.rm = TRUE),
            afast = round(100 * mean(afastamento, na.rm = TRUE), 1))
print(grav); write.csv(grav, "out/tab_gravidade_grupo.csv", row.names = FALSE)

# óbito: teste exato (poucos eventos)
tb_ob <- table(d_comp$grupo_ocup, d_comp$obito)
cat("\nÓbitos por grupo:\n"); print(tb_ob)
cat("Teste exato de Fisher (óbito ~ grupo):\n")
print(fisher.test(tb_ob, simulate.p.value = TRUE, B = 1e5))

# trajeto ~ grupo (qui-quadrado)
cat("\nProporção de acidentes de trajeto por grupo:\n")
print(prop.table(table(d_comp$grupo_ocup, d_comp$tipo_acidente), 1) * 100)
print(chisq.test(table(d_comp$grupo_ocup, d_comp$tipo_acidente)))

# razão de prevalência (log-binomial aproximada por Poisson robusto)
d_comp$trajeto_bin <- as.numeric(d_comp$tipo_acidente == "Trajeto")
m_rp <- glm(trajeto_bin ~ grupo_ocup, family = poisson, data = d_comp)
rp <- broom::tidy(m_rp, exponentiate = TRUE, conf.int = TRUE)
cat("\nRazão de prevalência de acidente de trajeto (Poisson):\n"); print(rp)
write.csv(rp, "out/rp_trajeto.csv", row.names = FALSE)

###############################################################################
# 6. FIGURAS COMPARATIVAS
###############################################################################
# 6.1 CID por grupo
d_cid <- d_comp %>% filter(!is.na(cid_cap), cid_cap != "Ignorado") %>% count(grupo_ocup, cid_cap) %>%
  group_by(grupo_ocup) %>% mutate(prop = 100 * n / sum(n)) %>% ungroup()
top_cid <- d_cid %>% group_by(cid_cap) %>% summarise(tot = sum(n)) %>%
  arrange(desc(tot)) %>% slice(1:8) %>% pull(cid_cap)
g2 <- d_cid %>% filter(cid_cap %in% top_cid) %>%
  mutate(cid_cap = fct_reorder(cid_cap, prop, sum)) %>%
  ggplot(aes(prop, cid_cap, fill = grupo_ocup)) +
  geom_col(position = position_dodge(width = .8), width = .7) +
  scale_fill_manual(values = c("#1f4e79", "#2e9e6b", "#d98c00"), name = NULL) +
  labs(title = "Distribuição dos capítulos da CID-10 por grupo ocupacional",
       subtitle = "Percentual dentro de cada grupo (8 capítulos mais frequentes)",
       x = "% das CAT do grupo", y = NULL) + tema
salvar("fig/fig2_cid_por_grupo.png", g2, 9, 4.6)

# 6.2 parte do corpo por grupo
d_parte <- d_comp %>% filter(!is.na(parte_grupo)) %>% count(grupo_ocup, parte_grupo) %>%
  group_by(grupo_ocup) %>% mutate(prop = 100 * n / sum(n)) %>% ungroup()
g3 <- ggplot(d_parte, aes(prop, fct_reorder(parte_grupo, prop), fill = grupo_ocup)) +
  geom_col(position = position_dodge(width = .8), width = .7) +
  scale_fill_manual(values = c("#1f4e79", "#2e9e6b", "#d98c00"), name = NULL) +
  labs(title = "Parte do corpo atingida por grupo ocupacional",
       x = "% das CAT do grupo", y = NULL) + tema
salvar("fig/fig3_parte_corpo.png", g3, 9, 4.6)

# 6.3 agente causador por grupo
d_ag <- d_comp %>% filter(!is.na(agente_grupo)) %>% count(grupo_ocup, agente_grupo) %>%
  group_by(grupo_ocup) %>% mutate(prop = 100 * n / sum(n)) %>% ungroup()
g4 <- ggplot(d_ag, aes(prop, fct_reorder(agente_grupo, prop), fill = grupo_ocup)) +
  geom_col(position = position_dodge(width = .8), width = .7) +
  scale_fill_manual(values = c("#1f4e79", "#2e9e6b", "#d98c00"), name = NULL) +
  labs(title = "Agente causador por grupo ocupacional",
       x = "% das CAT do grupo", y = NULL) + tema
salvar("fig/fig4_agente.png", g4, 9, 4.6)

# 6.4 pirâmide etária enfermagem vs demais
d_id <- d_comp %>% filter(!is.na(faixa_etaria))
g5a <- ggplot(d_id, aes(idade, colour = grupo_ocup)) +
  geom_density(linewidth = .8, fill = NA) +
  scale_fill_manual(values = c("#1f4e79", "#2e9e6b", "#d98c00"), name = NULL) +
  scale_colour_manual(values = c("#1f4e79", "#2e9e6b", "#d98c00"), name = NULL) +
  labs(title = "A. Distribuição da idade", x = "Idade (anos)", y = "Densidade") + tema

d_fem <- d_comp %>% filter(sexo != "Ignorado", !is.na(faixa_etaria)) %>%
  group_by(grupo_ocup, faixa_etaria) %>%
  summarise(prop_fem = 100 * mean(sexo == "Feminino"), n = n(), .groups = "drop") %>%
  filter(n >= 10)
g5b <- ggplot(d_fem, aes(faixa_etaria, prop_fem, colour = grupo_ocup, group = grupo_ocup)) +
  geom_line(linewidth = .8) + geom_point(aes(size = n), show.legend = FALSE) +
  scale_size_continuous(range = c(1.2, 3.5)) +
  scale_colour_manual(values = c("#1f4e79", "#2e9e6b", "#d98c00"), name = NULL) +
  labs(title = "B. Proporção de mulheres por faixa etária", x = NULL, y = "% de mulheres") + tema
g5 <- g5a / g5b + plot_layout(guides = "collect") & theme(legend.position = "bottom")
salvar("fig/fig5_idade_sexo.png", g5, 9, 7)

###############################################################################
# 7. TOP OCUPAÇÕES: PERFIL COMPARATIVO
###############################################################################
top10 <- dados %>% filter(!is.na(cbo_familia)) %>% count(cbo_familia, cbo_rotulo, name = "n") %>%
  arrange(desc(n)) %>% slice(1:10)
cat("\n== Top 10 famílias ocupacionais ==\n"); print(top10)

d_top <- dados %>% filter(cbo_familia %in% top10$cbo_familia) %>%
  mutate(fam = factor(cbo_rotulo, levels = rev(top10$cbo_rotulo)))

# perfil por ocupação: idade, sexo, trajeto, CID trauma, óbito
perfil_top <- d_top %>% group_by(fam) %>%
  summarise(n = n(),
            idade_media = round(mean(idade, na.rm = TRUE), 1),
            fem = round(100 * mean(sexo == "Feminino"), 1),
            trajeto = round(100 * mean(tipo_acidente == "Trajeto"), 1),
            trauma = round(100 * mean(cid_cap == "XIX. Lesões/traumas", na.rm = TRUE), 1),
            osteo = round(100 * mean(cid_cap == "XIII. Osteomusculares", na.rm = TRUE), 1),
            biol = round(100 * mean(cid_cap == "XXI. Fatores de risco/contato", na.rm = TRUE), 1),
            obitos = sum(obito == 1, na.rm = TRUE))
print(perfil_top); write.csv(perfil_top, "out/tab_perfil_top10.csv", row.names = FALSE)

# heatmap CID x ocupação
hm <- d_top %>% filter(!is.na(cid_cap), cid_cap != "Ignorado") %>% count(fam, cid_cap) %>%
  group_by(fam) %>% mutate(prop = 100 * n / sum(n)) %>% ungroup() %>%
  filter(cid_cap %in% setdiff(top_cid, c("XIX. Lesões/traumas", "Ignorado")))
g6 <- ggplot(hm, aes(cid_cap, fam, fill = prop)) +
  geom_tile(colour = "white") +
  geom_text(aes(label = ifelse(prop >= 3, round(prop), "")), size = 3) +
  scale_fill_gradient(low = "#f7fbff", high = "#08306b", name = "%") +
  labs(title = "Capítulos da CID-10 por família ocupacional (10 mais frequentes)",
       subtitle = "% dentro de cada ocupação (excluídos o capítulo XIX, predominante em todas, e os ignorados)",
       x = NULL, y = NULL) +
  tema + theme(axis.text.x = element_text(angle = 40, hjust = 1))
salvar("fig/fig6_heatmap_cid_ocupacao.png", g6, 10, 5)

# 7.1 enfermagem: CIDs e agentes específicos
enf <- dados %>% filter(grupo_ocup == "Enfermagem")
cat("\n== Enfermagem: n =", nrow(enf), "==\n")
cat("CIDs mais frequentes:\n"); print(head(enf %>% count(cid, name = "n") %>% arrange(desc(n)), 10))
cat("\nParte do corpo:\n"); print(head(enf %>% count(parte_corpo, name = "n") %>% arrange(desc(n)), 8))
cat("\nAgentes:\n"); print(head(enf %>% count(agente, name = "n") %>% arrange(desc(n)), 8))
cat("\nNatureza:\n"); print(head(enf %>% count(natureza, name = "n") %>% arrange(desc(n)), 8))
cat("\nSexo:\n"); print(table(enf$sexo))
cat("\nIdade: média", round(mean(enf$idade, na.rm = TRUE), 1),
    "mediana", round(median(enf$idade, na.rm = TRUE), 1), "\n")
cat("\nCAT por ano:\n"); print(table(enf$ano))
sub_enf <- dados %>% filter(cbo_familia %in% c("3222","2235")) %>%
  mutate(sub = case_when(cbo == "322205" ~ "Técnico de enfermagem",
                         cbo == "322230" ~ "Auxiliar de enfermagem",
                         cbo == "223505" ~ "Enfermeiro",
                         cbo == "223530" ~ "Enfermeiro do trabalho",
                         TRUE ~ "Outros (enfermagem)")) %>%
  group_by(sub) %>% summarise(n = n(),
                              idade = round(mean(idade, na.rm = TRUE), 1),
                              fem = round(100 * mean(sexo == "Feminino"), 1),
                              trauma = round(100 * mean(cid_cap == "XIX. Lesões/traumas", na.rm = TRUE), 1),
                              biol = round(100 * mean(cid_cap == "XXI. Fatores de risco/contato", na.rm = TRUE), 1),
                              trajeto = round(100 * mean(tipo_acidente == "Trajeto"), 1))
cat("\n== Subocupações da enfermagem ==\n"); print(sub_enf)
write.csv(sub_enf, "out/tab_sub_enfermagem.csv", row.names = FALSE)

write.csv(enf %>% count(cid, name = "n") %>% arrange(desc(n)), "out/enf_cid.csv", row.names = FALSE)
write.csv(enf %>% count(parte_corpo, name = "n") %>% arrange(desc(n)), "out/enf_parte.csv", row.names = FALSE)
write.csv(enf %>% count(agente, name = "n") %>% arrange(desc(n)), "out/enf_agente.csv", row.names = FALSE)

# 7.2 exposição a material biológico (CID Z20.9 / Z20.8 e afins)
dados <- dados %>% mutate(bio = str_detect(cid, "^Z2[0-9]") |
                            str_detect(agente, "Infeccios|Material Biol"))
cat("\n== Exposição a material biológico ==\n")
print(table(dados$grupo_ocup, dados$bio))
print(round(100 * prop.table(table(dados$grupo_ocup, dados$bio), 1), 1))
print(chisq.test(table(dados$grupo_ocup, dados$bio)))
write.csv(as.data.frame.matrix(table(dados$grupo_ocup, dados$bio)), "out/tab_biologico.csv")

###############################################################################
# 8. ANÁLISE DE CORRESPONDÊNCIA MÚLTIPLA (ACM)
###############################################################################
cat("\n#####################################################################\n")
cat("# 8. ACM - perfil das ocupações mais frequentes\n")
cat("#####################################################################\n")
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
cat("N na ACM:", nrow(d_acm), "\n")

mca <- MCA(d_acm[, c("ocupacao", "sexo", "faixa_etaria", "cid_cap", "parte_grupo", "agente_grupo")],
           graph = FALSE, ncp = 5)
print(round(mca$eig[1:5, ], 1))
write.csv(round(mca$eig, 2), "out/acm_autovalores.csv")

g7 <- fviz_mca_var(mca, repel = TRUE, ggtheme = tema,
                   col.var = "contrib", gradient.cols = c("#1f4e79", "#d98c00", "#c00000"),
                   title = "ACM: ocupação, sexo, idade, CID, parte do corpo e agente",
                   labelsize = 3) +
  theme(legend.position = "right")
salvar("fig/fig7_acm.png", g7, 9, 6.5)

# contribuições das categorias
contrib <- as.data.frame(mca$var$contrib)
names(contrib) <- c("eixo1", "eixo2", "eixo3", "eixo4", "eixo5")
write.csv(round(contrib, 1), "out/acm_contribuicoes.csv")
cat("\nCategorias com maior contribuição no eixo 1:\n")
print(head(contrib[order(-contrib$eixo1), "eixo1", drop = FALSE], 10))
cat("\nCategorias com maior contribuição no eixo 2:\n")
print(head(contrib[order(-contrib$eixo2), "eixo2", drop = FALSE], 10))

###############################################################################
# 9. AGRUPAMENTO DAS OCUPAÇÕES POR PERFIL DE CID (chi-quadrado + Ward)
###############################################################################
cat("\n#####################################################################\n")
cat("# 9. AGRUPAMENTO DE OCUPAÇÕES POR PERFIL DE LESÃO\n")
cat("#####################################################################\n")
fam20 <- dados %>% filter(!is.na(cbo_familia), !is.na(cid_cap), cid_cap != "Ignorado") %>%
  count(cbo_familia, cbo_rotulo, cid_cap) %>%
  group_by(cbo_familia, cbo_rotulo) %>% mutate(prop = n / sum(n)) %>% ungroup() %>%
  ungroup()
fam20_tot <- fam20 %>% group_by(cbo_familia) %>% summarise(tot = sum(n)) %>%
  filter(tot >= 20) %>% arrange(desc(tot))
cat("Famílias com >= 20 CAT:", nrow(fam20_tot), "\n")

mat <- fam20 %>% filter(cbo_familia %in% fam20_tot$cbo_familia) %>%
  select(cbo_familia, cbo_rotulo, cid_cap, n) %>%
  pivot_wider(names_from = cid_cap, values_from = n, values_fill = 0)
rot_fam <- setNames(mat$cbo_rotulo, mat$cbo_familia)
mat_m <- as.matrix(mat[, -(1:2)]); rownames(mat_m) <- mat$cbo_rotulo
mat_m <- mat_m[, colSums(mat_m) >= 25]   # capítulos com pelo menos 25 CAT
cat("Capítulos mantidos na CA:", colnames(mat_m), "\n")
# perfil percentual de cada família
perfil_linha <- mat_m / rowSums(mat_m)

# Análise de correspondência (CA) ocupação x capítulo CID-10
ca_res <- CA(mat_m, graph = FALSE, ncp = 4)
print(round(ca_res$eig, 1))
g8 <- fviz_ca_biplot(ca_res, repel = TRUE, ggtheme = tema,
                     col.row = "#1f4e79", col.col = "#c00000",
                     title = "Análise de correspondência: ocupações e capítulos da CID-10",
                     labelsize = 3, xlim = c(-0.55, 3.1), ylim = c(-0.85, 1.45)) +
  theme(legend.position = "none") +
  labs(subtitle = "Dimensão 1 (54,5%): perfil osteomuscular dos bancários x demais; Dimensão 2 (33,6%): exposição biológica")
salvar("fig/fig8_ca_ocupacao_cid.png", g8, 9.5, 6.5)

# agrupamento hierárquico (Ward) sobre as coordenadas da CA
co <- ca_res$row$coord[, 1:3]
rownames(co) <- rownames(mat_m)
hc <- hclust(dist(co), method = "ward.D2")
cat("\nDendrograma (ordem):\n"); print(hc$labels[hc$order])
cairo_pdf("fig/fig9_dendrograma.pdf", width = 9, height = 5.2)
plot(hc, main = "Agrupamento das ocupações pelo perfil de capítulos da CID-10\n(Ward sobre as coordenadas da análise de correspondência)",
     xlab = "", sub = "", cex = .75, ylab = "Distância", ylim = c(0, 3.2))
rect.hclust(hc, k = 3, border = c("#1f4e79", "#2e9e6b", "#d98c00"))
dev.off()
system2("pdftoppm", c("-png", "-r", "300", "-singlefile", "fig/fig9_dendrograma.pdf",
                      "fig/fig9_dendrograma"), stdout = FALSE, stderr = FALSE)
file.remove("fig/fig9_dendrograma.pdf")

# três perfis, definidos pelo corte do dendrograma (k = 3)
grupos_cl <- cutree(hc, k = 3)
res_cl <- data.frame(rotulo = rownames(mat_m), cluster = grupos_cl) %>%
  left_join(data.frame(rotulo = mat$cbo_rotulo, familia = mat$cbo_familia), by = "rotulo") %>%
  left_join(fam20_tot, by = c("familia" = "cbo_familia"))
write.csv(res_cl, "out/clusters_ocupacoes.csv", row.names = FALSE)
cat("\nComposição dos clusters:\n"); print(res_cl %>% arrange(cluster, desc(tot)))

# perfil médio de cada cluster (capítulos da CID-10, %)
perfil_cl <- as.data.frame.matrix(perfil_linha) %>%
  mutate(cluster = grupos_cl) %>% group_by(cluster) %>% summarise(across(everything(), mean))
write.csv(round(perfil_cl * 100, 1), "out/perfil_clusters.csv", row.names = FALSE)
cat("\nPerfil médio dos clusters (% dos capítulos da CID-10):\n"); print(round(perfil_cl * 100, 1))

###############################################################################
# 10. MODELO DE POISSON: contagens por ocupação e ano
###############################################################################
cat("\n#####################################################################\n")
cat("# 10. MODELOS\n")
cat("#####################################################################\n")
d_mod <- dados %>% filter(!is.na(ano), ano %in% 2019:2024,
                          grupo_ocup %in% c("Enfermagem", "Outros da saúde",
                                            "Administrativo/comércio", "Demais ocupações"))
tab_mod <- d_mod %>% count(ano, grupo_ocup, name = "n")
tab_mod$ano_num <- as.numeric(as.character(tab_mod$ano))
m_tend <- glm(n ~ grupo_ocup + ano_num, family = quasipoisson, data = tab_mod)
m_tend_int <- glm(n ~ grupo_ocup * ano_num, family = quasipoisson, data = tab_mod)
m_pois3 <- glm(n ~ grupo_ocup + factor(ano), family = quasipoisson, data = tab_mod)
cat("Modelo quasi-Poisson com tendência linear e interação grupo x ano (teste F):\n")
print(anova(m_tend, m_tend_int, test = "F"))
cat("\nTaxa de variação anual por grupo (modelo com interação):\n")
print(round(exp(coef(m_tend_int)[grep("ano_num", names(coef(m_tend_int)))]), 3))
cat("\nIRR por grupo e por ano (modelo aditivo com ano categórico):\n")
print(round(exp(cbind(IRR = coef(m_pois3), confint(m_pois3))), 3))
cat("Dispersão:", round(deviance(m_pois3) / df.residual(m_pois3), 2), "\n")
capture.output(print(summary(m_pois3)), file = "out/modelo_poisson_grupos.txt")

# mortalidade proporcional por grupo (IC95% Wilson)
prop_ci <- function(x, n) {
  if (n == 0) return(c(NA, NA, NA))
  p <- x / n; z <- 1.96
  den <- 1 + z^2 / n
  c(p, (p + z^2/(2*n) - z*sqrt(p*(1-p)/n + z^2/(4*n^2)))/den,
    (p + z^2/(2*n) + z*sqrt(p*(1-p)/n + z^2/(4*n^2)))/den)
}
mort <- d_comp %>% filter(!is.na(obito)) %>% group_by(grupo_ocup) %>%
  summarise(n = n(), obitos = sum(obito == 1),
            letal = 100 * obitos / n,
            li = 100 * prop_ci(obitos, n)[2], ls = 100 * prop_ci(obitos, n)[3])
cat("\nLetalidade proporcional (óbitos por 100 CAT):\n"); print(mort)
write.csv(mort, "out/tab_letalidade.csv", row.names = FALSE)

###############################################################################
# 11. ANÁLISE POR SEÇÃO CNAE (setor econômico)
###############################################################################
cat("\n#####################################################################\n")
cat("# 11. SETOR ECONÔMICO (CNAE)\n")
cat("#####################################################################\n")
setor <- dados %>% filter(!is.na(cnae_secao)) %>% group_by(cnae_secao) %>%
  summarise(n = n(),
            idade = round(mean(idade, na.rm = TRUE), 1),
            fem = round(100 * mean(sexo == "Feminino"), 1),
            trajeto = round(100 * mean(tipo_acidente == "Trajeto"), 1),
            osteo = round(100 * mean(cid_cap == "XIII. Osteomusculares", na.rm = TRUE), 1),
            trauma = round(100 * mean(cid_cap == "XIX. Lesões/traumas", na.rm = TRUE), 1),
            obitos = sum(obito == 1, na.rm = TRUE)) %>%
  arrange(desc(n)) %>% mutate(prop = round(100 * n / sum(n), 1))
print(setor); write.csv(setor, "out/tab_setor.csv", row.names = FALSE)

# saúde (CNAE 86) x demais
dados <- dados %>% mutate(setor_saude = cnae_secao == "Q Saúde e serviços sociais")
cat("\nCAT no setor saúde (CNAE Q):", sum(dados$setor_saude, na.rm = TRUE),
    "de", sum(!is.na(dados$setor_saude)), "\n")
print(table(dados$grupo_ocup, dados$setor_saude))
print(round(100 * prop.table(table(dados$grupo_ocup, dados$setor_saude), 1), 1))

###############################################################################
# 12. SÍNTESE
###############################################################################
cat("\n#####################################################################\n")
cat("# 12. SÍNTESE\n")
cat("#####################################################################\n")
cat("Total de CAT analisadas:", nrow(dados), "\n")
cat("Enfermagem:", sum(dados$grupo_ocup == "Enfermagem"), "(",
    round(100 * mean(dados$grupo_ocup == "Enfermagem"), 1), "%)\n")
cat("Técnicos/aux. de enfermagem (3222):", sum(dados$cbo_familia == "3222", na.rm = TRUE), "\n")
cat("Enfermeiros (2235):", sum(dados$cbo_familia == "2235", na.rm = TRUE), "\n")
cat("CAT do setor saúde (CNAE 86-88):", sum(dados$setor_saude, na.rm = TRUE), "\n")
cat("Óbitos informados:", sum(dados$obito == 1, na.rm = TRUE), "\n")
cat("Acidentes de trajeto:", sum(dados$tipo_acidente == "Trajeto"), "\n")
cat("Exposição biológica:", sum(dados$bio, na.rm = TRUE), "\n")

sink()
close(log_con)
cat("Análises concluídas. Saídas em out/ e fig/\n")
