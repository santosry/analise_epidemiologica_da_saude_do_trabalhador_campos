# Proveniência e reprodutibilidade

Este documento registra a origem, as transformações e a cadeia de verificação dos
dados do estudo **CAT e enfermagem em Campos dos Goytacazes/RJ (2019–2024)**.
O objetivo é permitir que qualquer pesquisador reconstrua a base e os resultados a
partir das fontes oficiais, sem depender de arquivos intermediários não documentados.

## 1. Escopo

- **Unidade de análise:** notificação de CAT com município do empregador igual a
  Campos dos Goytacazes (IBGE 3301009).
- **Período:** janeiro de 2019 a dezembro de 2024.
- **Numerador:** microdados abertos de CAT do Instituto Nacional do Seguro Social
  (INSS), arquivos mensais/trimestrais de 2019 a 2024.
- **Denominador:** profissionais de saúde registrados no Cadastro Nacional de
  Estabelecimentos de Saúde (CNES/DATASUS), competência de dezembro de 2019 a 2024.
- **Recorte territorial:** município do estabelecimento empregador, e não o de
  residência do trabalhador.

## 2. Fontes primárias

### 2.1 CAT/INSS

| Item | Registro |
|---|---|
| Portal | https://dadosabertos.inss.gov.br/ |
| Arquivos | 43 arquivos mensais/trimestrais (2019–2024), ~2 GB |
| Layouts | 24, 25 ou 27 colunas; código e descrição ora juntos, ora separados; datas em formatos distintos |
| Data de acesso | 7 de dezembro de 2026 |
| Consolidação | `scripts/filtrar_campos.py` (identificação de colunas pelo cabeçalho, extração de CBO/CID/CNAE por expressão regular, filtro `Munic Empr` = 330100) |
| Base consolidada | `dados/brutos/campos_cat.csv.gz` — 4.348 linhas, 29 colunas |
| SHA-256 da base consolidada | `961cb9ca9859c8ad5e4baa497f0f12d8f00cd725f7a809bfcc9f80ac7771f812` |
| Após deduplicação | 3.892 CAT (456 duplicatas, 10,5%) |

A deduplicação compara todas as colunas de conteúdo, exceto o nome do arquivo, e
elimina republicações do mesmo registro em snapshots cumulativos. A chave é
conservadora: pode manter duas notificações legítimas do mesmo trabalhador em
datas próximas, mas não exclui registros por semelhança parcial.

### 2.2 CNES/DATASUS

| Competência | Arquivo | Tamanho | SHA-256 |
|---|---|---|---|
| 2019-12 | `BASE_DE_DADOS_CNES_201912.ZIP` | 397 MB | `6e2d8fc60b633eb6f041edd9dd67b684b76d3d4db3f4cbc975944da97b86f09e` |
| 2020-12 | `BASE_DE_DADOS_CNES_202012.ZIP` | 426 MB | `c3da0608019c9a349bf00f884904020511dcb2fe380c96b02be4f11c89832089` |
| 2021-12 | `BASE_DE_DADOS_CNES_202112.ZIP` | 478 MB | `4bd87bdd601deed09e0af43be1bc233641b92d18d6d31ad66c60d77545bfaa8b` |
| 2022-12 | `BASE_DE_DADOS_CNES_202212.ZIP` | 509 MB | `da33e231accaf2348c74804e551fdcdf73520a9f618844c33402e503e3bc60d3` |
| 2023-12 | `BASE_DE_DADOS_CNES_202312.ZIP` | 550 MB | `b7933bb5af98e594d3b39652d28c1129b03844c2715594138cb264cc8d51bd42` |
| 2024-12 | `BASE_DE_DADOS_CNES_202412.ZIP` | 596 MB | `6490fe149865f9094f4420285f91d02088614b633a7860e37cc816b7b4c87a01` |

- **Portal:** ftp://ftp.datasus.gov.br/cnes/
- **Tabelas utilizadas:** `tbEstabelecimento` (identificação dos estabelecimentos
  com `CO_MUNICIPIO_GESTOR = 330100`) e `tbCargaHorariaSus` (vínculos, CBO,
  carga horária e `IND_VINCULACAO`).
- **Data de acesso:** 7 de dezembro de 2026.
- **Agregação:** os arquivos brutos contêm nomes e CNS dos profissionais e **não
  são versionados**. Apenas contagens agregadas por ano, grupo ocupacional e tipo
  de vínculo são publicadas (`dados/processados/denominador_cnes.csv`).

### 2.3 IBGE

- Código do município: 3301009 (Campos dos Goytacazes/RJ).
- População residente: 483.540 habitantes (Censo Demográfico 2022), usada apenas
  para contextualização, não como denominador das taxas.

## 3. Transformações

1. **Harmonização:** leitura por nome de coluna; extração de códigos CBO, CID-10 e
   CNAE; correção de codificação; conversão de datas (DD/MM/AAAA, AAAA/MM e
   AAAA-MM-DD).
2. **Deduplicação:** `distinct` sobre todas as colunas exceto `arquivo`.
3. **Idade:** diferença entre data do acidente e nascimento, validada entre 14 e
   90 anos; valores fora do intervalo tornam-se ausentes.
4. **Grupos ocupacionais:** enfermagem (CBO 2235 e 3222), outros profissionais da
   saúde (lista de famílias CBO), administrativo/comércio e demais ocupações.
5. **Exposição biológica:** CID Z20–Z29 ou agente infeccioso/material biológico;
   quatro definições alternativas documentadas em `auditoria/robustez.md`.
6. **Denominador CNES:** vínculos com `IND_VINCULACAO` iniciado por `01`
   (empregado), por ano e grupo; taxas por 1.000 vínculos.

## 4. Software e versões

- **Python 3.14** (pandas ≥ 2.0, numpy, scipy) para consolidação, denominador e
  taxas.
- **R 4.6.1** para as análises estatísticas; pacotes em `ambiente/pacotes_R.txt`
  (dplyr, tidyr, stringr, lubridate, FactoMineR, factoextra, sandwich, lmtest,
  boot, forcats, zoo, MASS, patchwork).
- Sementes: `20240101` (robustez) e `20240101` (estabilidade do agrupamento).

## 5. Como reproduzir

```bash
# 1. Base de CAT (requer os 43 arquivos brutos do INSS em dados/brutos/inss/)
python scripts/filtrar_campos.py

# 2. Análises principais
Rscript scripts/analise_cat_campos.R

# 3. Robustez (exposição, ausentes, RP robusta, ACM, mortalidade, tendência)
Rscript scripts/analises_robustez.R
Rscript scripts/estabilidade_ward.R

# 4. Denominador CNES (requer os 6 ZIPs em dados/brutos/cnes/)
python scripts/extrair_denominador_cnes.py
python scripts/calcular_taxas_cnes.py

# 5. Verificação de integridade
python auditoria/verificar_manifesto.py --check
```

Os caminhos são relativos à raiz de `estudo_atual_cat_enfermagem_2019_2024/`.

## 6. Integridade

- `auditoria/manifesto_sha256.csv` contém tamanho e SHA-256 de todos os arquivos
  versionados.
- `auditoria/verificar_manifesto.py --check` recalcula e compara os hashes.
- `auditoria/log_analises.txt` e `auditoria/log_robustez.txt` registram as
  execuções, versões e resultados intermediários.

## 7. Limites da proveniência

- Os arquivos brutos do INSS não são versionados por tamanho; a reconstrução
  depende do portal oficial e do script de consolidação.
- Os ZIPs do CNES não são versionados; a reconstrução depende do FTP do DATASUS
  e dos hashes acima.
- A cobertura dos arquivos do INSS é incompleta em alguns meses (ver
  `auditoria/auditoria_dados.md`); a proveniência documenta a lacuna, não a corrige.
