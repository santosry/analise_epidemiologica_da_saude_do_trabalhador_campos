# Estudo atual — CAT e enfermagem em Campos dos Goytacazes/RJ (2019–2024)

Este diretório reúne os scripts, os dados analíticos e os registros de auditoria do
estudo descritivo-analítico sobre acidentes e doenças relacionadas ao trabalho
notificados por Comunicação de Acidente de Trabalho (CAT) em Campos dos Goytacazes/RJ,
com comparação entre a enfermagem e os demais grupos ocupacionais.

- **Fonte:** microdados abertos de CAT do Instituto Nacional do Seguro Social (INSS).
- **Recorte territorial:** município do empregador — código IBGE 3301009.
- **Período:** janeiro de 2019 a dezembro de 2024.
- **Unidade de análise:** notificação de CAT.
- **Universo após harmonização e deduplicação:** 3.892 CAT.
- **Comparação principal:** 3.242 CAT — enfermagem (754), outros da saúde (146)
  e demais ocupações (2.342).

> **Escopo de versionamento.** Este repositório mantém apenas scripts, dados e
> registros de auditoria. Manuscritos, arquivos `.docx`/`.pdf`, figuras, tabelas
> editoriais, templates e demais elementos de composição textual não são versionados.

## Estrutura

```text
estudo_atual_cat_enfermagem_2019_2024/
├── README.md
├── ambiente/
│   ├── pacotes_R.txt                  # pacotes usados na análise
│   └── requirements.txt               # dependência Python
├── scripts/
│   ├── filtrar_campos.py              # consolida os brutos do INSS e filtra Campos
│   └── analise_cat_campos.R           # limpeza, deduplicação, análises e tabelas
├── dados/
│   ├── brutos/
│   │   └── campos_cat.csv.gz          # base consolidada do recorte (4.348 linhas)
│   └── processados/                   # 37 tabelas analíticas em CSV
└── auditoria/
    ├── log_analises.txt               # log completo da execução em R 4.3.3
    ├── auditoria_dados.md             # checagens de totais, completude e regras
    ├── dicionario_de_dados.md
    ├── manifesto_sha256.csv           # hashes de todos os arquivos versionados
    └── verificar_manifesto.py         # gera/verifica o manifesto e os totais-chave
```

## Fonte e construção da base

Os arquivos originais do INSS são publicados em layouts distintos ao longo do
período (24, 25 ou 27 colunas), com campos ora combinando código e descrição, ora
separados, e com datas em formatos diferentes. O script `filtrar_campos.py`:

1. percorre recursivamente os CSVs brutos;
2. identifica as colunas pelo nome do cabeçalho, e não pela posição;
3. extrai códigos de CBO, CID-10 e CNAE por expressão regular;
4. mantém apenas registros cujo `Munic Empr` começa por `330100` (Campos dos Goytacazes);
5. grava uma base consolidada em CSV gzip.

A base consolidada versionada em `dados/brutos/campos_cat.csv.gz` tem **4.348
registros** e **29 colunas**. Os CSVs brutos do INSS (43 arquivos, aproximadamente
2 GB) não são versionados por tamanho; eles podem ser obtidos no portal de dados
abertos do INSS.

O script `analise_cat_campos.R` faz a limpeza final, a deduplicação e todas as
análises. A deduplicação remove registros repetidos entre snapshots mensais do
INSS comparando todas as colunas, exceto o nome do arquivo de origem:

```r
dados <- dados %>% distinct(across(-arquivo), .keep_all = TRUE)
```

Resultado: **4.348 → 3.892 CAT**, com **456 duplicatas removidas (10,5%)**.

## Análises realizadas

O script R produz:

- volume anual e série mensal de CAT;
- perfil geral por sexo, faixa etária, tipo de acidente, capítulo da CID-10,
  natureza da lesão, parte do corpo, agente causador, seção CNAE e grande grupo CBO;
- comparação entre enfermagem, outros da saúde e demais ocupações;
- testes de qui-quadrado, V de Cramér, Kruskal-Wallis e teste exato de Fisher;
- razões de prevalência para acidente de trajeto (modelo de Poisson);
- modelos quasi-Poisson de tendência e de efeito do período COVID-19;
- análise de correspondência (CA), análise de correspondência múltipla (ACM) e
  agrupamento hierárquico de ocupações;
- indicadores de gravidade, letalidade proporcional e perfil por setor econômico.

As tabelas resultantes estão em `dados/processados/`. O log integral da execução
está em `auditoria/log_analises.txt`.

## Reprodução

### Requisitos

- **R 4.3.3** (versão registrada no log de auditoria).
- Pacotes R: `dplyr`, `tidyr`, `stringr`, `lubridate`, `ggplot2`, `scales`,
  `forcats`, `purrr`, `FactoMineR`, `factoextra`, `patchwork`, `zoo` e `broom`.
  A lista está em `ambiente/pacotes_R.txt`.
- **Python 3** com `pandas` para reconstruir a base consolidada.
- `pdftoppm` (poppler-utils) apenas para gerar as figuras em PNG; as tabelas CSV
  são produzidas independentemente.

### 1. Reconstruir a base consolidada (opcional)

Use esta etapa somente se você baixou os CSVs brutos do INSS. O diretório `--raw`
é percorrido recursivamente.

```bash
python3 scripts/filtrar_campos.py \
  --raw /caminho/para/cat_inss \
  --out dados/brutos/campos_cat.csv.gz
```

Se você não baixar os brutos, use a base consolidada já versionada e pule esta etapa.

### 2. Executar a análise

O script R foi preservado como foi executado: ele lê `campos_cat.csv` no diretório
de trabalho e grava as saídas em `out/` e `fig/`. Para não misturar artefatos com os
dados versionados, execute-o em um diretório temporário:

```bash
REPO=$(git rev-parse --show-toplevel)
TMP=$(mktemp -d)
cd "$TMP"

gzip -cd "$REPO/estudo_atual_cat_enfermagem_2019_2024/dados/brutos/campos_cat.csv.gz" \
  > campos_cat.csv

Rscript "$REPO/estudo_atual_cat_enfermagem_2019_2024/scripts/analise_cat_campos.R"

ls -1 out
```

As tabelas serão recriadas em `$TMP/out`. Para atualizar os arquivos versionados:

```bash
cp "$TMP/out/"*.csv "$REPO/estudo_atual_cat_enfermagem_2019_2024/dados/processados/"
```

O `log_analises.txt` conterá a data e a versão do R da nova execução. Substitua o
log versionado apenas quando a atualização for intencional e documentada.

### 3. Verificar integridade

```bash
python3 auditoria/verificar_manifesto.py --check
```

O verificador confere os hashes SHA-256, o número de linhas e colunas da base
consolidada e o total de CAT da tabela anual. Para regenerar o manifesto após uma
mudança intencional:

```bash
python3 auditoria/verificar_manifesto.py --write
```

## Principais totais auditados

| Verificação | Resultado |
|---|---|
| Registros brutos consolidados | 4.348 |
| Registros após deduplicação | 3.892 |
| Duplicatas removidas | 456 (10,5%) |
| Média anual de CAT | 649 |
| Enfermagem | 754 (19,4%) |
| Mulheres na enfermagem | 86,3% |
| Idade média na enfermagem | 37,7 anos |
| Capítulo XXI da CID-10: enfermagem vs demais | 24,7% vs 1,8% |
| Exposição biológica direta: enfermagem vs demais | 29,9% (221/740) vs 1,4% |
| Lesões em dedos: enfermagem vs demais | 49,1% vs 19,3% |
| Acidentes de trajeto: enfermagem vs demais | 14,9% vs 26,6% |
| Razão de prevalência de trajeto (demais vs enfermagem) | 1,79 (IC95% 1,47–2,20) |
| Óbitos na enfermagem | 0/504 |
| CAT do setor saúde (CNAE Q) | 1.237 (31,8%) |

## Definições e limitações

- **Município do empregador, não de residência.** O recorte descreve o mercado de
  trabalho formal sediado em Campos dos Goytacazes; residentes que trabalham em
  municípios vizinhos não entram, e trabalhadores de passagem podem entrar.
- **CAT é registro administrativo.** Trabalhadores informais, autônomos e
  desempregados têm menor probabilidade de aparecer; a subnotificação é estrutural
  e seletiva.
- **Vínculos celetistas.** Servidores estatutários são estruturalmente excluídos.
- **Variáveis ausentes.** Os microdados de CAT não trazem raça/cor, custo nem dias
  de afastamento.
- **Exposição biológica.** O indicador direto usa agente/natureza compatíveis com
  material biológico. A nota de sensibilidade do estudo trata os 14 registros sem
  informação como não expostos: 221/754 = 29,3%.
- **p-valores descritivos.** Como o material é um conjunto de registros
  administrativos do período, e não uma amostra probabilística, os testes são
  apresentados como medidas descritivas de associação.

## Dados e privacidade

Os dados derivam de microdados públicos e agregados do INSS. O repositório não
inclui nomes, CPF ou endereços. O campo de CNPJ existe no layout de origem, não é
usado nas análises e não é exposto nas tabelas. A base consolidada mantém apenas
as variáveis necessárias à análise ocupacional e epidemiológica.

## Licença

O código é distribuído sob a licença MIT do repositório. Os dados permanecem
sujeitos às condições da fonte original (dados abertos do INSS).
