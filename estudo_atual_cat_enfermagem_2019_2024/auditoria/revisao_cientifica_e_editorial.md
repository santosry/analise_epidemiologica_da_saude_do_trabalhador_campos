# Relatório de revisão científica e editorial

**Manuscrito:** `artigo_recien_campos_goytacazes.docx`  
**Autor:** Romulo da Silva Viana — professor e pesquisador em Saúde do Trabalhador do IFFluminense, Campus Campos Guarus.  
**Financiamento:** projeto de Iniciação Científica financiado pelo IFFluminense, por meio da Pró-Reitoria de Pesquisa, Pós-Graduação e Inovação.  
**Data de envio:** 18/12/2026.  
**Paginação:** 19 páginas (LibreOffice), dentro do limite de 15–20 páginas da Revista Recien.  
**Referências:** 26, em Vancouver, numeradas na ordem de citação.  
**Ilustrações:** 5 tabelas nativas e 4 figuras JPEG 300 dpi.  
**Resumos:** 148 palavras (português), 142 (inglês) e 149 (espanhol).  
**Descritores:** 4 termos DeCS em cada idioma.  
**Arquivos de trabalho:** restaurados em `dados_e_fontes/`, sem duplicação do artigo final na raiz.

## 1. Correções científicas e metodológicas

1. **Título ajustado à fonte de dados.** O título passou a explicitar “notificados por CAT”, evitando a leitura de que o estudo abrange todos os acidentes e doenças do município.
2. **Hipótese explicitada.** Foi incluída, na seção 2, a hipótese de que a enfermagem apresenta maior exposição biológica, mais lesões em dedos/mãos e menos acidentes de trajeto que as demais ocupações.
3. **“Censo administrativo” corrigido.** O texto passou a descrever o material como “conjunto de registros administrativos do período”, evitando a ideia de censo populacional. Os valores de p foram apresentados como medidas descritivas, não como inferência populacional.
4. **Modelo de razão de prevalência corrigido.** A análise de trajeto foi descrita como modelo log-linear de Poisson, conforme o script efetivamente executado, e não como “Poisson robusto” ou “quasi-Poisson”. Foi acrescentada limitação sobre intervalos de confiança baseados no modelo.
5. **Exposição biológica separada do capítulo XXI.** O manuscrito distingue o capítulo XXI da CID-10 (24,7% na enfermagem) do indicador direto de exposição a material biológico (29,9%; 221/740 registros com informação). A nota de sensibilidade informa que, se os 14 registros sem informação fossem tratados como não expostos, a proporção seria 29,3%.
6. **Tabela 3 validada.** A linha “Outros (enfermagem)” foi recalculada a partir dos dois subgrupos combinados: “Enfermeiro do trabalho” (n = 2) e “Outros (enfermagem)” (n = 7). Os valores foram conferidos no banco original: n = 9; idade média = 34,8; mulheres = 77,8%; trauma = 55,6%; capítulo XXI = 11,1%; trajeto = 22,2%.
7. **Média anual corrigida.** A média passou de 648 para 649 notificações por ano (3.892 ÷ 6 = 648,7).
8. **Série temporal sem extrapolação.** Foi removida a afirmação de “patamar superior a 80 CAT por mês em 2023 e 2024”, substituída pela descrição das descontinuidades específicas (janeiro a maio de 2022, junho de 2023 e setembro a dezembro de 2024).
9. **Comparação com a média nacional removida.** A afirmação de que 27,0% de trajeto seria superior à média nacional não tinha fonte no manuscrito e foi retirada.
10. **Interpretações especulativas moderadas.** Foram removidas ou reformuladas afirmações sobre proximidade entre casa e trabalho, cultura de notificação do setor bancário e relação causal entre resíduos perfurocortantes e acidentes de coletores.

## 2. Correções de linguagem e estilo

- Removidas metáforas e construções ensaísticas (“retrato”, “nicho”, “cena do perfurocortante”, “à luz de”, “instrumento de reconhecimento e invisibilização”, “materialização de processos de trabalho”).
- Reduzidas frases genéricas, adjetivos e repetições.
- Variadas as aberturas de parágrafos e as estruturas sintáticas.
- Mantidos os resultados, a metodologia e a contribuição original, com linguagem científica mais direta.
- Todo o texto corrido, títulos, resumos e referências estão em Times New Roman 12. As tabelas usam Times New Roman 8,5–9,5 para caber no limite de páginas da revista.

## 3. Auditoria de dados

| Verificação | Resultado |
|---|---|
| Registros brutos / após deduplicação | 4.348 / 3.892 |
| Duplicatas removidas | 456 (10,5%) |
| Média anual | 649 CAT |
| Enfermagem | 754 (19,4%) |
| Mulheres na enfermagem | 86,3% |
| Idade média da enfermagem | 37,7 anos |
| Capítulo XXI na enfermagem vs demais | 24,7% vs 1,8% |
| Exposição biológica direta na enfermagem vs demais | 29,9% (221/740) vs 1,4% |
| Exposição biológica com missing como não exposto | 29,3% (221/754) |
| Lesões em dedos na enfermagem vs demais | 49,1% vs 19,3% |
| Trajeto na enfermagem vs demais | 14,9% vs 26,6% |
| Razão de prevalência de trajeto (demais vs enfermagem) | 1,79 (IC95% 1,47–2,20) |
| Óbitos na enfermagem | 0/504 |
| Referências | 26, todas citadas e na ordem 1–26 |

## 4. Auditoria de referências

- DOIs verificados por Crossref e resolução em doi.org:
  - Mendes R, Dias EC (1991): `10.1590/S0034-89101991000500003`
  - Minayo-Gomez C, Thedim-Costa SMF (1997): `10.1590/S0102-311X1997000600003`
  - Cordeiro R et al. (2005): `10.1590/S0034-89102005000200017`
  - Marziale MHP, Rodrigues CH (2002): `10.1590/S0104-11692002000400015`
- As demais referências são livros, legislação, relatórios institucionais ou convenções e não possuem DOI. Títulos, anos, edições e páginas foram conferidos; foi acrescentado “2 v.” à referência de Mendes (2013).
- Todas as 26 referências estão citadas no texto e a lista segue a ordem de primeira citação.

## 5. Integridade e declarações

- Incluída a seção 5.1 com a declaração de uso do DeepSeek V4 Flash, conforme as Portarias CNPq nº 2.664/2026 e nº 3.004/2026, com as finalidades informadas pelo autor: organização de ideias, identificação de inconsistências e elaboração dos scripts.
- Incluídas as seções 5.2 (conflito de interesses), 5.3 (contribuições dos autores em CRediT) e 5.4 (financiamento).
- Mantida a declaração de dispensa de apreciação ética para dados públicos secundários, com base na Resolução CNS 510/2016.
- Removidos apêndice, material suplementar, links do Manus e artefatos de IA.

## 6. Validações concluídas nesta rodada

1. **Nome e titulação:** Romulo da Silva Viana; professor e pesquisador em Saúde do Trabalhador do IFFluminense, Campus Campos Guarus.
2. **Afiliação:** Instituto Federal de Educação, Ciência e Tecnologia Fluminense (IFFluminense), Campus Campos Guarus, Campos dos Goytacazes/RJ.
3. **Escopo de IA:** declaração ajustada para organização de ideias, identificação de inconsistências e elaboração dos scripts.
4. **Financiamento:** projeto de Iniciação Científica financiado pelo IFFluminense, por meio da Pró-Reitoria de Pesquisa, Pós-Graduação e Inovação.
5. **Exposição biológica:** definição operacional validada no banco original; 221/740 = 29,9%; 221/754 = 29,3% se os missing forem tratados como não expostos.
6. **Categoria “Outros (enfermagem)”:** combinação de “Enfermeiro do trabalho” (n = 2) e “Outros (enfermagem)” (n = 7) validada; valores da Tabela 3 conferidos.
7. **Referências:** DOIs dos quatro artigos verificados; demais referências conferidas quanto a título, ano, edição e páginas.
8. **Data de envio:** 18/12/2026.
9. **Forma de citação:** removida da primeira página, conforme solicitado.

## 7. Pendências que exigem validação humana

1. **Coautores:** o manuscrito está com autoria única. Inserir os demais autores e suas contribuições CRediT quando definidos.
2. **Conflito de interesses:** confirmar a declaração de ausência de conflito para todos os autores que serão incluídos.
3. **Paginação final:** a prévia tem 19 páginas no LibreOffice; conferir no Microsoft Word.
4. **Política editorial sobre IA:** confirmar se a revista aceita a declaração como seção 5.1 do manuscrito ou se prefere recebê-la na carta de submissão.
