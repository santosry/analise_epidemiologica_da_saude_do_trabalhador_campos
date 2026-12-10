# Relatório de auditoria das alterações do manuscrito

**Ao grupo de pesquisa**

**Manuscrito:** `artigo_recien_campos_goytacazes.docx`

**Versão analisada:** 7 de dezembro de 2026

**Relatório atualizado em:** 10 de dezembro de 2026

Este relatório registra as alterações feitas no manuscrito e a justificativa de cada uma. O documento foi organizado para conferência do grupo de pesquisa. Os números correspondem ao arquivo atual e às análises registradas no repositório.

## 1. Identificação do manuscrito

| Item | Conteúdo |
|---|---|
| Título | Acidentes e doenças relacionadas ao trabalho notificados por CAT em Campos dos Goytacazes/RJ (2019 a 2024): o perfil da enfermagem em perspectiva comparada |
| Autoria | Larissa de Souza do Nascimento (autora correspondente), Ryan de Paulo Santos, Jamily Braz da Silva e Romulo da Silva Viana |
| Financiamento | Projeto de Iniciação Científica do IFFluminense, por meio da Pró-Reitoria de Pesquisa, Pós-Graduação e Inovação (PROPPIE) |
| Data de envio | 18/12/2026 |
| Extensão | 20 páginas no LibreOffice, dentro do limite de 15 a 20 páginas da Recien |
| Referências | 26, em Vancouver, numeradas na ordem de citação |
| Ilustrações | 5 tabelas nativas e 4 figuras JPEG em 300 dpi |
| Resumos | 141 palavras em português, 144 em inglês e 144 em espanhol, dentro do limite de 140 a 150 |
| Descritores | 4 termos DeCS em cada idioma |
| Repositório | https://github.com/santosry/analise_epidemiologica_da_saude_do_trabalhador_campos |

## 2. Frentes de revisão

A revisão foi feita em três frentes. A primeira tratou do texto, dos conceitos e do padrão da Recien. A segunda testou a estabilidade dos resultados. A terceira incorporou denominador, transparência e publicação dos dados.

| Frente | Alterações |
|---|---|
| Revisão editorial e científica | Reescrita de parágrafos, ajuste de precisão conceitual, correção de coerência e adequação ao padrão de periódico internacional |
| Análises de robustez | Seis frentes de sensibilidade: exposição biológica, dados ausentes, razões de prevalência, estabilidade multivariada, mortalidade e tendência temporal |
| Denominador e transparência | Taxas por vínculo empregado (CNES/DATASUS), seção de disponibilidade de dados, proveniência, conformidade com a LGPD e publicação no repositório |

## 3. Alterações no argumento e no escopo

1. **Título.** O título passou a explicitar "notificados por CAT". A mudança impede a leitura de que o estudo abrange todos os acidentes e doenças do município.
2. **Hipótese.** A seção 2 passou a declarar a hipótese de maior exposição biológica, mais lesões em dedos e mãos e menos acidentes de trajeto na enfermagem. A hipótese foi colocada antes dos resultados para deixar claro o que o estudo testa.
3. **Objeto.** A CAT passou a ser tratada como registro de eventos reconhecidos e notificados, não como medida direta de incidência. As diferenças ocupacionais passaram a ser lidas como resultado da exposição e da estrutura de notificação.
4. **Afirmações sem suporte.** Foram removidas ou reformuladas as passagens sobre proximidade entre casa e trabalho, cultura de notificação bancária e causalidade entre resíduos perfurocortantes e acidentes de coletores. Essas afirmações não têm base nos dados do recorte.

## 4. Alterações metodológicas

1. **Exposição biológica.** Foram listados os únicos códigos Z20 a Z29 observados: Z20.0, Z20.8 e Z20.9, todos de contato ou exposição. Foram comparadas quatro definições: CID ou agente, apenas CID, apenas agente e ambos. A concordância entre fontes foi medida (κ = 0,40), com 139 casos só com CID e 67 só com agente. A comparação mostra que o achado não depende de uma única definição.
2. **Dados ausentes de óbito.** O óbito estava ausente em 33,2% da enfermagem. Foram estimados os limites extremos (0 a 33,2%), a expectativa de 3,4 óbitos sob ausência aleatória e testes de Fisher nos cenários extremos. O procedimento mede o efeito do dado ausente sobre a conclusão.
3. **Razões de prevalência (RP).** Foi usado modelo de Poisson modificado com variância robusta HC1, bruto e ajustado por sexo, faixa etária, ano e setor. A inclusão de administrativo e comércio foi testada como sensibilidade. O ajuste controla confundimento; a variância robusta corrige a inferência diante de superdispersão.
4. **Estabilidade multivariada.** A análise de correspondência múltipla (ACM) foi testada com permutação (499 réplicas; p = 0,002) e bootstrap (499 réplicas; coeficiente RV mediano = 0,90). O agrupamento de Ward foi testado com bootstrap (500 réplicas), com índice de Rand ajustado (ARI) mediano de 0,36. Os três perfis passaram a ser tratados como resultado exploratório, porque a solução não é estável o suficiente para leitura confirmatória.
5. **Mortalidade.** "Letalidade" foi substituída por "mortalidade proporcional registrada". A letalidade tardia da exposição biológica foi declarada como hipótese não testável com CAT. A mudança corrige o uso do termo e limita a conclusão ao que o registro permite.
6. **Tendência temporal.** A estimativa original (0,78% ao mês; IC95% do RR 1,001 a 1,015; p = 0,033) foi reavaliada com erro-padrão HAC, que considera heterocedasticidade e autocorrelação. A nova estimativa foi 0,78% (IC95% do RR 0,995 a 1,021; p = 0,242), com sensibilidade à cobertura. O texto passou a afirmar que a série não mede incidência. A significância estatística não se manteve com o erro-padrão HAC.
7. **Denominador.** Foram incluídas taxas por 1.000 vínculos empregados em estabelecimentos de saúde (CNES, dezembro de 2019 a 2024), com filtro de vínculo 01 e IC95% exato. A limitação de cobertura do CNES foi declarada. As taxas aproximam a CAT de um denominador de trabalhadores empregados em estabelecimentos de saúde.
8. **Média anual e série.** A média passou a ser calculada como 3.892 dividido por 6, igual a 648,7, arredondada para 649 CAT por ano. A descrição das descontinuidades passou a considerar apenas os meses com registro incompleto. A correção elimina a diferença entre o cálculo e o texto.

## 5. Resultados que passaram a sustentar o texto

A tabela reúne os valores usados no manuscrito após as alterações.

| Item | Valor no manuscrito | Uso |
|---|---|---|
| Base inicial e analítica | 4.348 registros brutos; 456 duplicatas removidas (10,5%); 3.892 registros analisados | Correção do denominador do estudo |
| Média anual | 649 CAT (3.892 dividido por 6 = 648,7) | Arredondamento declarado |
| Enfermagem | 754 registros (19,4%) | Definição do grupo de interesse |
| Mulheres na enfermagem | 86,3% | Perfil demográfico |
| Idade média da enfermagem | 37,7 anos | Perfil demográfico |
| Capítulo XXI da CID | 24,7% na enfermagem e 1,8% nos demais | Contraste ocupacional |
| Exposição biológica | 29,9% (221/740) na enfermagem e 1,4% nos demais | Achado principal |
| Exposição com ausentes como não expostos | 29,3% (221/754); limite oposto de 31,2% | Teste de dado ausente |
| Concordância entre CID e agente | κ = 0,40; 139 casos só com CID; 67 só com agente | Limite da classificação |
| Lesões em dedos e mãos | 49,1% na enfermagem e 19,3% nos demais | Achado principal |
| Acidentes de trajeto | 14,9% na enfermagem e 26,6% nos demais | Achado principal |
| RP de trajeto, bruta | 1,79 (IC95% 1,49 a 2,15) | Medida de associação |
| RP de trajeto, ajustada por sexo, idade e ano | 1,87 (IC95% 1,53 a 2,28) | Controle de confundimento |
| RP de trajeto, ajustada e com setor | 1,93 (IC95% 1,48 a 2,51) | Sensibilidade |
| Óbitos na enfermagem | 0/504 (0%; IC95% 0 a 0,76) | Mortalidade proporcional |
| Óbitos no cenário extremo | 0 a 33,2%; Fisher p = 0,53 | Teste de dado ausente |
| ACM | Inércia de 12,8% contra 7,8% (p = 0,002); RV = 0,90 | Estabilidade |
| Ward | Jaccard de 1,00 (bancários), 0,83 (serviços) e 0,18 (saúde); ARI = 0,36 | Estabilidade |
| Tendência mensal com HAC | 0,78% ao mês (IC95% do RR 0,995 a 1,021; p = 0,242) | Retirada da significância |
| Taxa CNES em 2023 | 32,9 na enfermagem e 8,5 nos outros, por 1.000 vínculos; RR 3,88 (2,64 a 5,71) | Denominador |
| Referências | 26, todas citadas, na ordem 1 a 26 | Conferência |

### 5.1 Denominador CNES incluído

Foi incluída uma taxa por vínculo empregado para responder à ausência de denominador populacional. A fonte foi o CNES/DATASUS, na competência de dezembro de 2019 a 2024, com seis arquivos anuais de 397 a 596 MB. O recorte usou estabelecimentos com `CO_MUNICIPIO_GESTOR = 330100`. O total variou de 1.124 (2019) a 1.424 (2024). Os vínculos variaram de 11.719 (2019) a 14.217 (2024); na enfermagem, de 3.881 a 4.462 vínculos empregados.

As taxas na enfermagem foram 34,8 (2019), 29,6 (2020), 43,0 (2021), 19,4 (2022), 32,9 (2023) e 28,2 (2024) por 1.000 vínculos. Nos outros profissionais, 6,6; 5,1; 7,3; 2,3; 8,5 e 7,6. As razões de taxas (RR) ficaram entre 3,74 (2024) e 8,33 (2022).

Foram registradas quatro ressalvas. O CNES cobre estabelecimentos de saúde. Conta vínculos, não jornada integral. O filtro de vínculo 01 é uma aproximação da cobertura da CAT. As taxas medem notificação, não incidência.

## 6. Linguagem, estilo e formatação

- **Metáforas e construções ensaísticas.** Foram removidas "retrato", "nicho", "cena do perfurocortante", "à luz de" e "materialização de processos de trabalho".
- **Redundância.** Foram reduzidas repetições, frases genéricas, adjetivos e aberturas iguais de parágrafo.
- **Coesão.** Foram corrigidos problemas criados pelas compressões, como a repetição de "majoritariamente", o uso combinado de travessão e ponto e vírgula e as construções "os perfis são descrição" e "faltam raça/cor". As formas passaram a "os perfis constituem descrição" e "faltam dados sobre raça/cor".
- **Parágrafos.** Todo o corpo foi reestruturado para no máximo 6 linhas, sem travessões, dois pontos ou pontos e vírgulas.
- **Exceções.** Os dois pontos permanecem nos rótulos dos resumos, nas legendas e notas (Fonte e Nota), na capa, no título, nas referências e nas URLs. O ponto e vírgula permanece nos descritores e na forma de citação, como separador padronizado.
- **Formatação.** O texto corrido, os títulos, os resumos e as referências estão em Times New Roman 12. As tabelas estão em Times New Roman 9, com larguras de coluna ajustadas.
- **Conteúdo.** Resultados, metodologia e contribuição original foram mantidos.

## 7. Transparência, dados e declarações

| Item | Situação no manuscrito |
|---|---|
| Autoria | Quatro autores. Larissa de Souza do Nascimento é a autora correspondente (larissasn24@hotmail.com, ORCID 0009-0004-6399-365X). Jamily Braz da Silva consta com e-mail e ORCID 0009-0007-1270-0548. Romulo da Silva Viana consta com ORCID 0000-0001-7830-7246. |
| Declaração de IA (5.1) | Uso do DeepSeek-V4-Flash para identificação de inconsistências e elaboração dos scripts, e do Manus para organização de ideias e ajustes finos. A responsabilidade integral permaneceu com os autores. |
| Conflito de interesses (5.2) | Declaração de ausência de conflito, redigida no plural. |
| CRediT (5.3) | Consta apenas Romulo da Silva Viana. As contribuições dos demais autores precisam ser incluídas. |
| Financiamento (5.4) | Projeto de Iniciação Científica do IFFluminense/PROPPIE. |
| Disponibilidade de dados (5.5) | Fontes públicas (INSS e CNES/DATASUS). O repositório contém scripts, dados derivados, dicionário, logs, hashes e licenças. Os microdados brutos do CNES não estão versionados. |
| Conformidade | LGPD (Lei 13.709/2018), minimização, ausência de identificadores diretos na base de CAT publicada e agregação prévia do CNES. Dispensa de CEP conforme Resolução CNS 510/2016. |
| Repositório | https://github.com/santosry/analise_epidemiologica_da_saude_do_trabalhador_campos, com manifesto SHA-256 dos arquivos. |

## 8. Referências

Quatro DOIs foram verificados por Crossref e por resolução em doi.org.

- Mendes R, Dias EC (1991): `10.1590/S0034-89101991000500003`
- Minayo-Gomez C, Thedim-Costa SMF (1997): `10.1590/S0102-311X1997000600003`
- Cordeiro R et al. (2005): `10.1590/S0034-89102005000200017`
- Marziale MHP, Rodrigues CH (2002): `10.1590/S0104-11692002000400015`

Os demais itens são livros, legislação, relatórios institucionais ou convenções, sem DOI. Títulos, anos, edições e páginas foram conferidos. As 26 referências estão citadas no texto e a lista segue a ordem de primeira citação. As fontes de dados (INSS e CNES/DATASUS) estão descritas na seção 5.5 e no repositório, não como referências bibliográficas.

## 9. Itens conferidos antes do envio

1. Tabela 3, linha "Outros (enfermagem)": n = 9; idade média 34,8; mulheres 77,8%; trauma 55,6%; capítulo XXI 11,1%; trajeto 22,2%.
2. Resumos com 141, 144 e 144 palavras.
3. Forma de citação na primeira página: Nascimento LS; Santos RP; Silva JB; Viana RS.
4. DOIs dos quatro artigos verificados; demais referências conferidas.
5. Regra editorial aplicada ao corpo: no máximo 6 linhas, sem travessões, dois pontos ou pontos e vírgulas.
6. Declaração de IA com as duas ferramentas e as finalidades discriminadas.

## 10. Pendências que exigem decisão do grupo

1. **CRediT.** Incluir as contribuições de Larissa, Ryan e Jamily. A seção atual lista apenas Romulo.
2. **Forma de citação.** Confirmar as iniciais (Nascimento LS; Silva JB) e a ordem dos autores.
3. **Paginação.** Conferir as 20 páginas no Microsoft Word, porque o LibreOffice pode alterar as quebras de página.
4. **Política editorial sobre IA.** Confirmar se a revista aceita a declaração como seção 5.1 ou se a prefere na carta de submissão.
5. **PDF de submissão.** Gerar a versão final após a inclusão do CRediT.
6. **Integridade do manifesto.** Executar `verificar_manifesto.py --check` após a atualização do repositório e conferir a contagem de arquivos.

A submissão pode ser feita após a resolução dos itens 1, 2, 4 e 5. Os itens 3 e 6 são conferências finais.
