# Dicionário de dados — estudo CAT Campos dos Goytacazes (2019–2024)

Este documento descreve a base consolidada e as tabelas derivadas do estudo atual.
Os nomes de variáveis e de arquivos foram mantidos iguais aos usados nos scripts,
para preservar a rastreabilidade entre código, dados e log de auditoria.

## 1. Base consolidada

**Arquivo:** `dados/brutos/campos_cat.csv.gz`  
**Formato:** CSV UTF-8 comprimido com gzip, separador vírgula, cabeçalho na primeira linha.  
**Linhas de dados:** 4.348  
**Colunas:** 29  
**Recorte:** registros cujo município do empregador (`Munic Empr`) começa por
`330100` — Campos dos Goytacazes/RJ.  
**Período:** CAT com data de acidente entre 2019 e 2024.

### 1.1 Colunas originais harmonizadas

| Coluna | Descrição | Observações |
|---|---|---|
| `agente` | Agente causador da lesão/agravo, conforme CAT | Texto livre; agrupado em `agente_grupo` no R |
| `data_acidente` | Data ou mês do acidente | Formatos `DD/MM/AAAA`, `AAAA/MM` e `AAAA-MM-DD` |
| `cbo` | Código CBO de 6 dígitos | Extraído do campo original por regex |
| `cbo_desc` | Descrição da ocupação CBO | Preenchida a partir dos layouts que trazem descrição |
| `cid` | Código CID-10 | Extraído do campo original por regex |
| `cid_desc` | Descrição do CID-10 | Preenchida a partir dos layouts que trazem descrição |
| `cnae` | Código CNAE da atividade do empregador | Extraído do campo original por regex |
| `cnae_desc` | Descrição da atividade CNAE | Preenchida a partir dos layouts que trazem descrição |
| `emitente` | Emitente da CAT | Ex.: empregador, sindicato, médico |
| `especie` | Espécie do benefício/registro | Conforme layout do INSS |
| `filiacao` | Vínculo do trabalhador | Ex.: empregado, contribuinte individual |
| `municipio` | Código IBGE do município do empregador | Filtrado para `330100` |
| `natureza` | Natureza da lesão | Texto livre; agrupada em `natureza_grupo` |
| `origem` | Origem do cadastramento | Ex.: Internet |
| `parte_corpo` | Parte do corpo atingida | Texto livre; agrupada em `parte_grupo` |
| `sexo` | Sexo do trabalhador | Masculino, Feminino ou Ignorado |
| `tipo_acidente` | Tipo de CAT | Típico, Trajeto ou Doença do trabalho |
| `uf_acidente` | UF de ocorrência do acidente | Pode divergir da UF do empregador |
| `uf_empregador` | UF do empregador | |
| `data_afastamento` | Data de afastamento | `0000/00` e valores inválidos são tratados como ausentes |
| `data_despacho` | Data de despacho da CAT | |
| `data_acidente2` | Campo de data alternativo em alguns layouts | Mantido para auditoria de harmonização |
| `data_nascimento` | Data de nascimento | Usada para calcular idade |
| `data_emissao` | Data de emissão da CAT | |
| `arquivo` | Nome do CSV bruto de origem | **Removido na deduplicação** (não entra na comparação) |
| `indicador` | Indicador de óbito | `Sim`/`Não`; origem em `Indica Obito` |
| `data_acidente3` | Campo de data alternativo em alguns layouts | Mantido para auditoria de harmonização |
| `cnpj` | CNPJ do empregador, quando disponível | Não é usado na análise e não é exposto em tabelas |
| `tipo_empregador` | Tipo de empregador | Conforme layout do INSS |

### 1.2 Variáveis derivadas no script R

| Variável | Definição |
|---|---|
| `ano`, `mes`, `ano_mes` | Extraídos de `data_acidente` |
| `idade` | `(data_acidente - data_nascimento) / 365,25`; válida entre 14 e 90 anos |
| `faixa_etaria` | 14–24, 25–34, 35–44, 45–54, 55–64, 65+ |
| `sexo` | Normalizado para Masculino, Feminino ou Ignorado |
| `obito` | 1 para `indicador` iniciado por “Sim”; 0 para “Não”; ausente caso contrário |
| `afastamento` | `TRUE` quando `data_afastamento` é válida |
| `tipo_acidente` | Trajeto, Doença do trabalho, Típico ou Ignorado |
| `cbo_familia` | Primeiros 4 dígitos do CBO |
| `cbo_grupo` | Primeiro dígito do CBO (grande grupo) |
| `grande_grupo` | Rótulo do grande grupo CBO (1 a 9) |
| `grupo_ocup` | Enfermagem, Outros da saúde, Administrativo/comércio, Demais ocupações ou Não informado |
| `cid_cap` | Capítulo da CID-10 (I a XXI) |
| `parte_grupo` | Dedos, Mão/punho, Membro superior, Membro inferior, Tronco, Cabeça/face, Múltiplas, Outras ou Ignorado |
| `agente_grupo` | Motocicleta, Veículo (exceto moto), Agente biológico, Agente químico, Máquinas/equipamentos, Piso/escada, Ferramenta/objeto, Esforço/ergonomia, Físico, Outros ou Ignorado |
| `natureza_grupo` | Fratura, Corte/laceração, Distensão/entorse, Luxação, Contusão, Lesão imediata, Escoriação, Lesões múltiplas, Queimadura, Outras ou Ignorado |
| `cnae_div` | Primeiros 2 dígitos do CNAE |
| `cnae_secao` | Seção CNAE (A a S), conforme divisão de 2 dígitos |
| `cbo_rotulo` | Rótulo legível para as famílias CBO mais frequentes |

### 1.3 Definição de `grupo_ocup`

| Grupo | Famílias CBO incluídas |
|---|---|
| **Enfermagem** | 2235 (enfermeiros) e 3222 (técnicos/auxiliares de enfermagem) |
| **Outros da saúde** | 2231, 2232, 2233, 2234, 2236, 2237, 2238, 2251, 2252, 2253, 3242, 3221, 3223, 3224, 3225, 3251, 3252, 3253, 5151, 5152, 5153 |
| **Administrativo/comércio** | 4110, 4121, 4131, 4132, 4141, 4151, 4161, 4211, 4221, 4222, 4223 |
| **Demais ocupações** | Todas as demais famílias com CBO válido |
| **Não informado** | CBO ausente |

A comparação principal do estudo usa apenas **Enfermagem**, **Outros da saúde** e
**Demais ocupações** — 3.242 CAT.

## 2. Tabelas processadas

Os arquivos estão em `dados/processados/`. Todos usam vírgula como separador,
codificação UTF-8 e cabeçalho. Percentuais são arredondados como no script R.

### 2.1 Séries e volume

| Arquivo | Grão | Conteúdo |
|---|---|---|
| `tab_ano.csv` | ano | Número de CAT, percentual do período e CAT da enfermagem |
| `tab_serie_mensal.csv` | mês | Número mensal de CAT, média móvel de 3 meses, média anual e marcador COVID-19 |

### 2.2 Perfil geral

| Arquivo | Grão | Conteúdo |
|---|---|---|
| `tab_sexo.csv` | sexo | N e percentual |
| `tab_faixa.csv` | faixa etária | N e percentual |
| `tab_tipo.csv` | tipo de acidente | N e percentual |
| `tab_cid_cap.csv` | capítulo CID-10 | N e percentual |
| `tab_cid_codigos.csv` | código CID-10 | N e percentual |
| `tab_natureza.csv` | natureza agrupada | N e percentual |
| `tab_parte.csv` | parte do corpo agrupada | N e percentual |
| `tab_agente.csv` | agente agrupado | N e percentual |
| `tab_cnae_secao.csv` | seção CNAE | N e percentual |
| `tab_cnae_divisoes.csv` | divisão CNAE (2 dígitos) | N e percentual |
| `tab_grande_grupo.csv` | grande grupo CBO | N e percentual |
| `tab_cbo_familias.csv` | família CBO (4 dígitos) | N, percentual e rótulo |

### 2.3 Comparação entre grupos ocupacionais

| Arquivo | Grão | Conteúdo |
|---|---|---|
| `perfil_sexo_por_grupo.csv` | sexo × grupo | N e percentual por grupo |
| `perfil_faixa_etaria_por_grupo.csv` | faixa etária × grupo | N e percentual por grupo |
| `perfil_tipo_acidente_por_grupo.csv` | tipo de acidente × grupo | N e percentual por grupo |
| `perfil_cid_cap_por_grupo.csv` | capítulo CID-10 × grupo | N e percentual por grupo |
| `perfil_parte_grupo_por_grupo.csv` | parte do corpo × grupo | N e percentual por grupo |
| `perfil_agente_grupo_por_grupo.csv` | agente × grupo | N e percentual por grupo |
| `perfil_natureza_grupo_por_grupo.csv` | natureza × grupo | N e percentual por grupo |
| `perfil_cnae_secao_por_grupo.csv` | seção CNAE × grupo | N e percentual por grupo |
| `testes_qui_quadrado.csv` | variável testada | Qui-quadrado, gl, p e V de Cramér |
| `tab_gravidade_grupo.csv` | grupo | N, % trajeto, % óbito, óbitos e % afastamento |
| `tab_letalidade.csv` | grupo | N, óbitos, letalidade por 100 CAT e IC95% |
| `rp_trajeto.csv` | termo do modelo | Razão de prevalência de trajeto, erro-padrão, p e IC95% |

### 2.4 Enfermagem

| Arquivo | Grão | Conteúdo |
|---|---|---|
| `tab_sub_enfermagem.csv` | subcategoria da enfermagem | N, idade, % feminino, % trauma, % biológico e % trajeto |
| `enf_cid.csv` | código CID-10 | Frequência na enfermagem |
| `enf_parte.csv` | parte do corpo | Frequência na enfermagem |
| `enf_agente.csv` | agente causador | Frequência na enfermagem |
| `tab_biologico.csv` | grupo ocupacional | Matriz de exposição biológica (FALSE/TRUE) |
| `tab_perfil_top10.csv` | família CBO | Perfil das 10 famílias mais frequentes |

### 2.5 Análises multivariadas e setoriais

| Arquivo | Grão | Conteúdo |
|---|---|---|
| `acm_autovalores.csv` | dimensão | Autovalores e variância explicada da ACM |
| `acm_contribuicoes.csv` | categoria | Contribuição das categorias nos eixos 1 a 5 |
| `clusters_ocupacoes.csv` | família CBO | Cluster hierárquico, família e total |
| `perfil_clusters.csv` | cluster | Perfil médio por capítulo da CID-10 |
| `tab_setor.csv` | seção CNAE | N, idade média, % feminino, % trajeto, % osteomuscular, % trauma, óbitos e percentual |

## 3. Regras de qualidade e valores ausentes

- **Deduplicação:** todas as colunas, exceto `arquivo`, são comparadas. Registros
  idênticos oriundos de snapshots diferentes são mantidos uma única vez.
- **Datas:** datas inválidas ou anteriores a 1900 são tratadas como ausentes.
- **Idade:** valores menores que 14 ou maiores que 90 anos são tratados como ausentes.
- **Sexo:** qualquer valor que não comece por “Masc” ou “Fem” é classificado como
  “Ignorado”.
- **Óbito:** só é classificado quando o indicador começa por “Sim” ou “Não”;
  demais valores permanecem ausentes.
- **Percentuais:** calculados sobre registros não ausentes na variável analisada,
  salvo indicação contrária no log.
- **Exposição biológica:** o numerador direto é 221 na enfermagem (29,9% de 740
  registros com informação). Se os 14 registros sem informação forem tratados como
  não expostos, a proporção é 221/754 = 29,3%.

## 4. Rastreabilidade

- `auditoria/log_analises.txt` registra a execução completa: versão do R, totais,
  tabelas impressas, modelos e resultados dos testes.
- `auditoria/manifesto_sha256.csv` registra tamanho e SHA-256 de cada arquivo
  versionado.
- `auditoria/verificar_manifesto.py` valida os hashes e os totais-chave.
