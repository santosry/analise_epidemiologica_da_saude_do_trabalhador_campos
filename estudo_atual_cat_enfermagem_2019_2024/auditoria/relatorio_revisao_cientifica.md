# Relatório de revisão científica e editorial

**Versão:** 3.5 (7 dez. 2026)

**Histórico:** v1.0 — revisão editorial inicial; v2.0 — análises de robustez; v3.0 — denominador CNES, transparência, repositório e atualização de autoria; v3.1 — regra editorial de parágrafos (máximo de 6 linhas, sem dois pontos) e ajustes de tabelas; v3.2 — restauração dos dois pontos nos rótulos dos resumos, mantida a regra no corpo; v3.3 — remoção de travessões e pontos e vírgulas do corpo e inclusão do Manus na declaração de IA; v3.4 — ajuste da finalidade atribuída ao DeepSeek; v3.5 — inclusão do ORCID da autora correspondente.

**Manuscrito:** `artigo_recien_campos_goytacazes.docx` (versão de 7 dez. 2026)

**Título:** Acidentes e doenças relacionadas ao trabalho notificados por CAT em Campos dos Goytacazes/RJ (2019–2024): o perfil da enfermagem em perspectiva comparada

**Autoria:** Larissa de Souza do Nascimento (autora correspondente); Ryan de Paulo Santos; Jamily Braz da Silva; Romulo da Silva Viana.

**Financiamento:** projeto de Iniciação Científica financiado pelo IFFluminense, por meio da Pró-Reitoria de Pesquisa, Pós-Graduação e Inovação (PROPPIE).

**Data de envio:** 18/12/2026.

**Paginação:** 20 páginas (LibreOffice), dentro do limite de 15–20 páginas da Revista Recien.

**Referências:** 26, em Vancouver, numeradas na ordem de citação.

**Ilustrações:** 5 tabelas nativas e 4 figuras JPEG 300 dpi.

**Resumos:** 141 palavras (português), 144 (inglês) e 144 (espanhol), dentro do limite de 140–150.

**Descritores:** 4 termos DeCS em cada idioma.

**Dados e código:** repositório público, commit `f12ec29` (dados e código); este relatório é versionado no mesmo repositório. Manifesto SHA-256 com 75 arquivos verificados.

**Arquivos de trabalho:** dados, scripts, auditoria e proveniência em `dados_e_fontes/`; a raiz contém apenas a versão atual do manuscrito.

## 1. Escopo da revisão

O manuscrito passou por três rodadas:

1. **Revisão editorial e científica** — reescrita de parágrafos, precisão conceitual, coerência e adequação ao padrão de periódico internacional.
2. **Análises de robustez** — seis frentes de sensibilidade solicitadas na revisão (exposição biológica, dados ausentes, razões de prevalência, estabilidade multivariada, mortalidade e tendência temporal).
3. **Denominador e transparência** — inclusão de taxas por vínculo empregado (CNES/DATASUS), seção de disponibilidade de dados, proveniência, conformidade com a LGPD e publicação no repositório.

## 2. Correções científicas e metodológicas

1. **Título ajustado à fonte.** O título explicita “notificados por CAT”, evitando a leitura de que o estudo abrange todos os acidentes e doenças do município.
2. **Hipótese explicitada.** A seção 2 declara a hipótese de maior exposição biológica, mais lesões em dedos/mãos e menos acidentes de trajeto na enfermagem.
3. **Objeto reinterpretado.** O texto trata a CAT como registro de eventos reconhecidos e notificados, não como medida direta de incidência; as diferenças ocupacionais são lidas como produto da exposição e da estrutura de notificação.
4. **Exposição biológica refinada.** Foram listados os únicos códigos Z20–Z29 observados (Z20.0, Z20.8 e Z20.9), todos de contato/exposição; compararam-se quatro definições (CID ou agente, apenas CID, apenas agente, ambos) e a concordância entre fontes (κ = 0,40).
5. **Dados ausentes tratados.** Óbito ausente em 33,2% da enfermagem; estimaram-se limites extremos (0–33,2%), expectativa sob ausência aleatória (3,4 óbitos) e testes de Fisher em cenários extremos.
6. **Razões de prevalência com variância robusta.** Modelo de Poisson modificado (HC1), bruto e ajustado por sexo, faixa etária, ano e setor; a inclusão de administrativo/comércio foi testada como sensibilidade.
7. **Estabilidade multivariada testada.** ACM com permutação (499 réplicas; p = 0,002) e bootstrap (499; RV mediano = 0,90); agrupamento de Ward com bootstrap (500; ARI mediano = 0,36), resultando na leitura dos três perfis como descrição exploratória.
8. **Mortalidade renomeada.** “Letalidade” foi substituída por “mortalidade proporcional registrada”; a letalidade tardia da exposição biológica foi explicitada como hipótese não testável com CAT.
9. **Tendência temporal sem inferência indevida.** A estimativa original (0,78%/mês; IC95% 1,001–1,015; p = 0,033) foi reavaliada com erro-padrão HAC (0,78%; IC95% 0,995–1,021; p = 0,242) e com sensibilidade à cobertura; o texto afirma que a série não mede incidência.
10. **Denominador incorporado.** Taxas por 1.000 vínculos empregados em estabelecimentos de saúde (CNES, dezembro de 2019–2024), com filtro de vínculo `01` (empregado) e IC95% exato; a limitação de cobertura do CNES foi declarada.
11. **Análises especulativas moderadas.** Foram removidas ou reformuladas afirmações sem suporte sobre proximidade casa–trabalho, cultura de notificação bancária e causalidade entre resíduos perfurocortantes e acidentes de coletores.
12. **Média anual e série temporal.** Média de 649 CAT/ano (3.892 ÷ 6 = 648,7); a descrição das descontinuidades foi alinhada aos meses efetivamente incompletos.

## 3. Correções de linguagem e estilo

- Removidas metáforas e construções ensaísticas (“retrato”, “nicho”, “cena do perfurocortante”, “à luz de”, “materialização de processos de trabalho”).
- Reduzidas redundâncias, frases genéricas, adjetivos e repetições; variadas as aberturas de parágrafos.
- Corrigidos problemas de coesão introduzidos por compressões: repetição de “majoritariamente”, “—;”, “os perfis são descrição” → “constituem descrição”, “faltam raça/cor” → “faltam dados sobre raça/cor”.
- Parágrafos reestruturados para no máximo 6 linhas e sem travessões, dois pontos ou pontos e vírgulas no corpo. Permanecem dois pontos em rótulos dos resumos, legendas e notas (Fonte, Nota), capa, título, referências e URLs; descritores e forma de citação usam ponto e vírgula como separadores padronizados.
- Mantidos os resultados, a metodologia e a contribuição original, com linguagem científica direta.
- Todo o texto corrido, títulos, resumos e referências estão em Times New Roman 12; tabelas em Times New Roman 9, com larguras de coluna ajustadas.

## 4. Auditoria de dados

| Verificação | Resultado |
|---|---|
| Registros brutos / após deduplicação | 4.348 / 3.892 |
| Duplicatas removidas | 456 (10,5%) |
| Média anual | 649 CAT |
| Enfermagem | 754 (19,4%) |
| Mulheres na enfermagem | 86,3% |
| Idade média da enfermagem | 37,7 anos |
| Capítulo XXI na enfermagem vs demais | 24,7% vs 1,8% |
| Exposição biológica na enfermagem vs demais | 29,9% (221/740) vs 1,4% |
| Exposição com ausentes como não expostos | 29,3% (221/754); limite oposto 31,2% |
| Concordância CID × agente | κ = 0,40; 139 só CID; 67 só agente |
| Lesões em dedos na enfermagem vs demais | 49,1% vs 19,3% |
| Trajeto na enfermagem vs demais | 14,9% vs 26,6% |
| RP de trajeto (demais vs enfermagem), bruta | 1,79 (IC95% 1,49–2,15) |
| RP de trajeto ajustada (sexo, idade, ano) | 1,87 (IC95% 1,53–2,28) |
| RP de trajeto ajustada + setor | 1,93 (IC95% 1,48–2,51) |
| Óbitos na enfermagem | 0/504 (0%; 0–0,76) |
| Óbitos: cenário extremo | 0–33,2%; Fisher p = 0,53 |
| ACM: inércia e permutação | 12,8% vs 7,8% (p = 0,002); RV = 0,90 |
| Ward: Jaccard / ARI | 1,00 (bancários), 0,83 (serviços), 0,18 (saúde); ARI 0,36 |
| Tendência mensal com HAC | 0,78% (0,995–1,021; p = 0,242) |
| Taxa CNES 2023 (enfermagem vs outros) | 32,9 vs 8,5 por 1.000 vínculos; RR 3,88 (2,64–5,71) |
| Referências | 26, todas citadas e na ordem 1–26 |

### 4.1 Denominador CNES

- **Fonte:** CNES/DATASUS, competência de dezembro de 2019–2024 (6 arquivos anuais; 397–596 MB cada).
- **Recorte:** estabelecimentos com `CO_MUNICIPIO_GESTOR = 330100`; 1.124 (2019) a 1.424 (2024) estabelecimentos.
- **Vínculos:** 11.719 (2019) a 14.217 (2024); na enfermagem, 3.881 a 4.462 vínculos empregados.
- **Taxas na enfermagem:** 34,8 (2019), 29,6 (2020), 43,0 (2021), 19,4 (2022), 32,9 (2023) e 28,2 (2024) por 1.000 vínculos.
- **Taxas nos outros profissionais:** 6,6; 5,1; 7,3; 2,3; 8,5 e 7,6.
- **Razões de taxas:** 3,74 (2024) a 8,33 (2022), sempre acima da unidade.
- **Ressalvas:** o CNES cobre estabelecimentos de saúde, conta vínculos (não jornada integral) e o filtro de vínculo é uma aproximação da cobertura da CAT; as taxas são de notificação, não de incidência.

## 5. Auditoria de referências

- DOIs verificados por Crossref e resolução em doi.org:
  - Mendes R, Dias EC (1991): `10.1590/S0034-89101991000500003`
  - Minayo-Gomez C, Thedim-Costa SMF (1997): `10.1590/S0102-311X1997000600003`
  - Cordeiro R et al. (2005): `10.1590/S0034-89102005000200017`
  - Marziale MHP, Rodrigues CH (2002): `10.1590/S0104-11692002000400015`
- As demais referências são livros, legislação, relatórios institucionais ou convenções, sem DOI; títulos, anos, edições e páginas foram conferidos.
- As 26 referências estão citadas no texto e a lista segue a ordem de primeira citação.
- As fontes de dados (INSS e CNES/DATASUS) são descritas na seção 5.5 e no repositório, não como referências bibliográficas.

## 6. Integridade, declarações e transparência

- **Autoria:** quatro autores; Larissa de Souza do Nascimento é a autora correspondente (larissasn24@hotmail.com, ORCID 0009-0004-6399-365X). Jamily Braz da Silva consta com e-mail e ORCID.
- **Declaração de IA (5.1):** uso do DeepSeek-V4-Flash para identificação de inconsistências e elaboração dos scripts, e do Manus para organização de ideias e ajustes finos; responsabilidade integral dos autores, no plural.
- **Conflito de interesses (5.2):** declaração de ausência, no plural.
- **CRediT (5.3):** consta apenas Romulo da Silva Viana; as contribuições dos demais autores precisam ser incluídas.
- **Financiamento (5.4):** projeto de Iniciação Científica do IFFluminense/PROPPIE.
- **Disponibilidade de dados (5.5):** fontes públicas (INSS e CNES/DATASUS), repositório com scripts, dados derivados, dicionário, logs, hashes e licenças; microdados brutos do CNES não versionados.
- **Conformidade:** LGPD (Lei 13.709/2018), minimização, ausência de identificadores diretos na base de CAT publicada e agregação prévia do CNES; dispensa de CEP conforme Resolução CNS 510/2016.
- **Repositório:** https://github.com/santosry/analise_epidemiologica_da_saude_do_trabalhador_campos (commit `f12ec29`), com 74 arquivos verificados pelo manifesto SHA-256.

## 7. Validações concluídas

1. **Tabela 3:** linha “Outros (enfermagem)” validada (n = 9; idade média 34,8; mulheres 77,8%; trauma 55,6%; capítulo XXI 11,1%; trajeto 22,2%).
2. **Exposição biológica:** 221/740 = 29,9%; 221/754 = 29,3%; limite oposto 31,2%; quatro definições testadas.
3. **Razões de prevalência:** IC95% com variância robusta; ajustes por sexo, idade, ano e setor; sensibilidade incluindo administrativo/comércio.
4. **Mortalidade:** 0/504; limites extremos e expectativa sob ausência aleatória documentados.
5. **ACM e Ward:** permutação, bootstrap, RV, Jaccard e ARI documentados.
6. **Tendência:** erro-padrão HAC e sensibilidade à cobertura; conclusão sem inferência de incidência.
7. **Denominador CNES:** taxas por 1.000 vínculos empregados, IC95% exato e RR de Katz.
8. **Referências:** DOIs dos quatro artigos verificados; demais referências conferidas.
9. **Resumos:** 141/144/144 palavras, dentro do limite.
10. **Forma de citação:** incluída na primeira página, conforme o template da Recien (Nascimento LS; Santos RP; Silva JB; Viana RS).
11. **Autoria e correspondência:** Larissa de Souza do Nascimento (larissasn24@hotmail.com, ORCID 0009-0004-6399-365X), Ryan de Paulo Santos, Jamily Braz da Silva (ORCID 0009-0007-1270-0548) e Romulo da Silva Viana (ORCID 0000-0001-7830-7246).
12. **Regra editorial:** todos os parágrafos do corpo foram reestruturados para até 6 linhas e não há travessões, dois pontos ou pontos e vírgulas no corpo. Os rótulos dos resumos, as legendas e as notas mantêm dois pontos, e os descritores mantêm ponto e vírgula, conforme o template.
13. **Declaração de IA:** DeepSeek-V4-Flash e Manus incluídos, com finalidades discriminadas.

## 8. Pendências que exigem validação humana

1. **CRediT:** incluir as contribuições de Larissa, Ryan e Jamily; a seção atual lista apenas Romulo.
2. **Forma de citação:** confirmar as iniciais (Nascimento LS; Silva JB) e a ordem dos autores.
3. **Paginação final:** conferir as 20 páginas no Microsoft Word, pois o LibreOffice pode variar a quebra de páginas.
4. **Política editorial sobre IA:** confirmar se a revista aceita a declaração como seção 5.1 ou se a prefere na carta de submissão.
5. **PDF de submissão:** gerar a versão final após a inclusão do CRediT.
