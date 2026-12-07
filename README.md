# Saúde do Trabalhador em Campos dos Goytacazes/RJ — Estudos Epidemiológicos

Repositório de scripts, dados e registros de auditoria de dois estudos sobre
acidentes e agravos relacionados ao trabalho no município de Campos dos Goytacazes
(IBGE 3301009), Rio de Janeiro.

O acervo está organizado em dois diretórios independentes: um estudo anterior,
multifonte e com recorte de todas as ocupações, e um estudo atual, baseado em
microdados de CAT do INSS e voltado à comparação da enfermagem com os demais
grupos ocupacionais.

| Estudo | Diretório | Recorte | Fonte principal | Documentação |
|---|---|---|---|---|
| **Anterior — análise multifonte** | `estudo_anterior_multifonte_2015_2025/` | 2015–2025, todas as ocupações | SINAN, CAT/INSS, benefícios INSS, RAIS, CAGED, SmartLab, IPS e SIDRA/IBGE | [README do estudo](estudo_anterior_multifonte_2015_2025/README.md) |
| **Atual — CAT e enfermagem** | `estudo_atual_cat_enfermagem_2019_2024/` | 2019–2024, enfermagem em perspectiva comparada | Microdados abertos de CAT do INSS | [README do estudo](estudo_atual_cat_enfermagem_2019_2024/README.md) |

## Estrutura do repositório

```text
.
├── README.md
├── LICENSE
├── .gitattributes
├── .gitignore
├── .github/workflows/ci.yml
├── metadados/requirements.txt    # ponte de dependências para a CI histórica
├── tests/                        # ponte de CI para os dois estudos
├── estudo_anterior_multifonte_2015_2025/
│   ├── README.md                  # documentação original do estudo anterior
│   ├── banco de dados/            # bases brutas e glossários (CAT, CAGED, INSS, IBGE...)
│   ├── dados/                     # dados brutos, manifesto, processados e séries SINAN
│   ├── logs/                       # logs de execução, qualidade e auditoria
│   ├── metadados/                  # dependências e metadados
│   ├── referencias/                # insumos de classificação
│   ├── saidas/                     # tabelas e figuras produzidas
│   ├── scripts/                    # download, processamento e análise
│   └── tests/                      # testes de integridade dos dados reais
└── estudo_atual_cat_enfermagem_2019_2024/
    ├── README.md
    ├── ambiente/                   # dependências Python e pacotes R
    ├── scripts/                    # consolidação e análise
    ├── dados/
    │   ├── brutos/                 # base consolidada de CAT (CSV gzip)
    │   └── processados/            # tabelas analíticas
    └── auditoria/                  # log, auditoria de dados, dicionário e manifesto SHA-256
```

## Escopo do versionamento

O **estudo atual** versiona exclusivamente:

- scripts de consolidação e análise;
- dados brutos consolidados e tabelas processadas;
- registros de auditoria, dicionário de dados e manifesto de integridade.

Não são versionados manuscritos, arquivos `.docx`/`.pdf`, figuras, tabelas
editoriais, templates, normas ou qualquer outro elemento de composição textual.
Esses arquivos permanecem apenas no ambiente local de trabalho.

O **estudo anterior** é mantido integralmente como acervo histórico, com a
estrutura que possuía antes da reorganização, incluindo suas saídas e bases de
apoio. Sua documentação original foi preservada em
`estudo_anterior_multifonte_2015_2025/README.md`.

## Como obter o repositório

O estudo anterior usa **Git LFS** para os arquivos binários grandes (`.dbc`, `.7z`,
 ZIPs e parte dos CSVs do INSS). O estudo atual usa Git convencional.

```bash
git lfs install
git clone https://github.com/santosry/analise_epidemiologica_da_saude_do_trabalhador_campos.git
cd analise_epidemiologica_da_saude_do_trabalhador_campos
git lfs pull
```

## Estudo atual — CAT e enfermagem (2019–2024)

Estudo descritivo-analítico de base administrativa com microdados abertos de CAT
do INSS, filtrados pelo município do empregador (IBGE 3301009). Após harmonização
de layouts e deduplicação, foram analisadas **3.892 CAT** de 2019 a 2024.

### Resultados principais

| Indicador | Valor |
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

### Reprodução rápida

```bash
# 1. Verificar a integridade dos arquivos e os totais-chave
python3 estudo_atual_cat_enfermagem_2019_2024/auditoria/verificar_manifesto.py --check

# 2. Reexecutar a análise em diretório temporário
REPO=$(git rev-parse --show-toplevel)
TMP=$(mktemp -d)
cd "$TMP"
gzip -cd "$REPO/estudo_atual_cat_enfermagem_2019_2024/dados/brutos/campos_cat.csv.gz" \
  > campos_cat.csv
Rscript "$REPO/estudo_atual_cat_enfermagem_2019_2024/scripts/analise_cat_campos.R"
```

A reconstrução da base consolidada a partir dos CSVs brutos do INSS, os requisitos
de R/Python, o dicionário de dados e as definições das variáveis estão em:

- [README do estudo atual](estudo_atual_cat_enfermagem_2019_2024/README.md)
- [Dicionário de dados](estudo_atual_cat_enfermagem_2019_2024/auditoria/dicionario_de_dados.md)
- [Log de auditoria](estudo_atual_cat_enfermagem_2019_2024/auditoria/log_analises.txt)

### Fonte e tratamento

- **Fonte:** microdados abertos de Comunicação de Acidente de Trabalho (CAT) do INSS.
- **Recorte:** município do empregador, e não município de residência.
- **Período:** janeiro de 2019 a dezembro de 2024.
- **Harmonização:** layouts de 24, 25 ou 27 colunas; mapeamento por nome de
  cabeçalho e extração de CBO, CID-10 e CNAE por expressão regular.
- **Deduplicação:** snapshots mensais repetidos do INSS são comparados em todas as
  colunas, exceto o arquivo de origem.
- **Análises:** qui-quadrado, V de Cramér, Kruskal-Wallis, teste exato de Fisher,
  razões de prevalência por Poisson, modelos quasi-Poisson, análise de
  correspondência, ACM e agrupamento hierárquico.

## Estudo anterior — análise multifonte (2015–2025)

O estudo anterior triangula oito fontes independentes para descrever o perfil de
acidentes e agravos relacionados ao trabalho em todas as profissões do município:

| Fonte | Cobertura | Dimensão analisada |
|---|---|---|
| **SINAN** | Agravos de notificação compulsória — 2015 a 2025 | Doenças e agravos ocupacionais |
| **Benefícios INSS** | Auxílios-doença acidentários (B91) e previdenciários (B31) — 2015 a 2025 | Afastamentos e incapacidade laboral |
| **CAT/INSS** | Acidentes de trabalho comunicados — 2015 a 2025 | Incidência notificada de acidentes e doenças ocupacionais |
| **RAIS** | Vínculos formais de trabalho — 2018 a 2025 | Denominadores populacionais e perfil sociodemográfico |
| **CAGED** | Admissões e desligamentos — 2018 a 2025 | Dinâmica do mercado formal |
| **SmartLab** | Indicadores do Observatório de SST/MPT — 2000 a 2026 | Epidemiologia institucional e subnotificação |
| **IPS Brasil** | Evolução trianual — 2024 a 2026 | Indicadores sociais e territoriais |
| **SIDRA/IBGE** | Projeções populacionais, PIB e CEMPRE | Contexto socioeconômico e demográfico |

Totais de referência do estudo anterior:

| Indicador | Total | Período |
|---|---|---|
| CAT registradas no município | 7.904 | 2015–2025 |
| Benefícios acidentários (B91–B94) | 4.149 | 2015–2025 |
| Arquivos SINAN (9 agravos) | 100 `.dbc` | 2015–2025 |
| Indicadores SmartLab | 7.719 | 2000–2026 |

A reprodução completa, os scripts de download, o manifesto e os testes estão
descritos no [README do estudo anterior](estudo_anterior_multifonte_2015_2025/README.md).

## Proveniência das fontes

| Fonte | Origem |
|---|---|
| CAT/INSS | Portal de Dados Abertos do INSS |
| Benefícios INSS | Portal de Dados Abertos (dados.gov.br) |
| SINAN | FTP DATASUS — Agravos de Notificação Compulsória |
| RAIS | PDET/MTE — Relação Anual de Informações Sociais |
| CAGED | PDET/MTE e SmartLab/Novo CAGED |
| SmartLab | API datahub/MPT |
| IPS Brasil | ipsbrasil.org.br |
| SIDRA/IBGE | Censo 2022, PIB municipal e CEMPRE |

## Integridade e automação

- O estudo anterior possui testes em `estudo_anterior_multifonte_2015_2025/tests/`
  que usam exclusivamente os dados reais versionados e verificam totais,
  classificações e consistência das tabelas.
- O estudo atual possui manifesto SHA-256 e verificador de totais em
  `estudo_atual_cat_enfermagem_2019_2024/auditoria/verificar_manifesto.py`.
- A suíte `tests/` da raiz funciona como ponte: executa os testes do estudo
  anterior e a verificação do estudo atual. O workflow histórico
  `.github/workflows/ci.yml` continua executando `pytest tests` e, assim, cobre
  os dois estudos sem depender de caminhos antigos.

Para atualizar o manifesto do estudo atual após uma mudança intencional:

```bash
python3 estudo_atual_cat_enfermagem_2019_2024/auditoria/verificar_manifesto.py --write
```

## Limitações gerais

- **CAT é registro administrativo:** cobre vínculos formais celetistas e depende da
  emissão pelo empregador; trabalhadores informais, autônomos, desempregados e
  servidores estatutários são sub-representados ou excluídos.
- **Subnotificação seletiva:** agravos crônicos, exposições de baixa visibilidade e
  eventos sem afastamento tendem a ser menos notificados.
- **Fontes com coberturas distintas:** nenhuma fonte isolada descreve todo o
  fenômeno; a triangulação do estudo anterior existe para explicitar convergências
  e lacunas, não para eliminá-las.
- **Dados secundários:** os estudos não têm acesso a raça/cor, custo, dias de
  afastamento ou história ocupacional completa em todas as fontes.
- **p-valores descritivos:** quando a base é um conjunto de registros
  administrativos do período, e não uma amostra probabilística, os testes são
  interpretados como medidas descritivas de associação.

## Licença

O código é distribuído sob a licença MIT (`LICENSE`). Os dados permanecem sujeitos
às condições das fontes originais. O estudo atual não inclui nomes, CPF ou
endereços; o campo de CNPJ do layout de origem não é usado nas análises nem
exposto nas tabelas.
