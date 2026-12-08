# Conformidade legal e proteção de dados

Este documento descreve a base legal, as medidas de minimização e as salvaguardas
adotadas na publicação dos dados do estudo **CAT e enfermagem em Campos dos
Goytacazes/RJ (2019–2024)**. Ele complementa `auditoria/proveniencia.md` e o
manifesto de integridade.

## 1. Base legal

- **Lei Geral de Proteção de Dados Pessoais (LGPD — Lei nº 13.709/2018):**
  - art. 7º, § 3º: o tratamento de dados públicos dispensados de consentimento
    deve observar os princípios e as garantias da LGPD;
  - art. 12: dados anonimizados não são considerados dados pessoais, ressalvadas
    as hipóteses de reversibilidade e as salvaguardas técnicas e administrativas;
  - art. 6º: finalidade, adequação, necessidade (minimização), transparência e
    segurança.
- **Resolução CNS nº 510/2016:** pesquisas com dados secundários públicos,
  sem identificação individual, dispensam apreciação por Comitê de Ética em
  Pesquisa.
- **Políticas das fontes:** os microdados de CAT são publicados pelo INSS para
  transparência e pesquisa; os dados do CNES/DATASUS são públicos, com restrições
  de uso que incluem a não reidentificação.

## 2. Dados utilizados e publicados

| Conjunto | Conteúdo | Identificadores diretos | Publicação |
|---|---|---|---|
| CAT/INSS — consolidado | 4.348 registros, 29 colunas | Não (sem nome, CPF, CNS, CNPJ ou endereço) | `dados/brutos/campos_cat.csv.gz` |
| CAT/INSS — analítico minimizado | 3.892 registros, 23 colunas, sem datas exatas | Não | `dados/processados/cat_campos_analitico_minimizado.csv.gz` |
| CNES/DATASUS — agregado | Contagens por ano, grupo e vínculo | Não (agregação prévia) | `dados/processados/denominador_cnes.csv` |
| CNES/DATASUS — brutos | Arquivos nacionais com nomes/CNS | Sim | **Não versionados** |

### 2.1 Microdados de CAT

- A base versionada é um **recorte filtrado** dos microdados abertos do INSS,
  mantendo apenas registros com município do empregador em Campos dos Goytacazes.
- Não há nome, CPF, CNS, CNPJ, endereço, telefone ou e-mail.
- Permanecem datas (acidente, nascimento, afastamento, emissão) e o município,
  que são **quase-identificadores** no sentido estatístico. A fonte é pública e
  esses campos são necessários para a reconstrução dos resultados.
- Para reduzir risco, o repositório disponibiliza também a versão **minimizada**
  (`cat_campos_analitico_minimizado.csv.gz`), sem datas exatas, com `ano`, `mes`
  e `idade` calculada.

### 2.2 Dados do CNES

- Os arquivos brutos do CNES contêm nome e CNS dos profissionais; por isso **não
  são versionados** e não são redistribuídos.
- O script `scripts/extrair_denominador_cnes.py` lê os arquivos localmente e
  grava apenas contagens agregadas por ano, grupo ocupacional e tipo de vínculo.
- A agregação elimina a possibilidade de identificação individual direta; células
  pequenas não são publicadas.

## 3. Princípios aplicados

- **Finalidade:** os dados são usados para descrever o perfil de CAT e estimar
  taxas de notificação por vínculo formal, exclusivamente para pesquisa em saúde
  do trabalhador.
- **Necessidade/minimização:** apenas as variáveis analíticas são publicadas; a
  versão minimizada remove datas exatas; o CNES é publicado somente agregado.
- **Transparência:** a proveniência, as transformações, os hashes e os scripts
  estão documentados e versionados.
- **Segurança:** não há credenciais, dados de acesso ou informações de contato no
  repositório; o acesso é público e somente leitura.
- **Não reidentificação:** é vedado tentar identificar trabalhadores, profissionais
  ou estabelecimentos a partir dos dados publicados.

## 4. Riscos residuais

1. **Células pequenas:** em município de porte médio, combinações de ocupação,
   sexo, idade e parte do corpo podem ser raras. A agregação e a ausência de
   identificadores diretos reduzem, mas não eliminam, o risco.
2. **Datas:** a base consolidada contém datas exatas; a versão minimizada é a
   alternativa recomendada para reuso.
3. **CNES:** a agregação por ano/grupo/vínculo impede a identificação individual,
   mas contagens muito baixas devem ser interpretadas com cautela.
4. **Vínculos:** a classificação `IND_VINCULACAO = 01` (empregado) é uma
   aproximação da cobertura da CAT; não há garantia de correspondência individual
   entre as duas fontes.

## 5. Licenciamento

- **Código:** MIT (ver `LICENSE`).
- **Dados derivados e documentação:** CC BY 4.0, com atribuição às fontes
  (INSS, DATASUS/MS e IBGE), respeitadas as políticas de dados abertos de cada
  instituição.
- **Microdados originais:** permanecem sob as condições das fontes oficiais; o
  repositório não relicencia os dados brutos de terceiros.

## 6. Ética em pesquisa

O estudo utiliza exclusivamente dados secundários públicos, sem identificação
individual e sem contato com participantes. Nos termos da Resolução CNS nº
510/2016, dispensa apreciação por Comitê de Ética em Pesquisa. Ainda assim, a
condução observa os princípios de beneficência, não maleficência, justiça e
transparência, e os resultados são apresentados de forma agregada.

## 7. Contato e solicitações

Para esclarecimentos sobre os dados ou solicitações de remoção/correção, abra uma
issue no repositório ou contate o autor correspondente indicado no manuscrito.
