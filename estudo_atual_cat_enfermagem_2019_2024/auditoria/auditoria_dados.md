# Auditoria de dados — CAT Campos dos Goytacazes (2019–2024)

Registro das verificações aplicadas à base consolidada e às tabelas do estudo
atual. O log completo de execução está em `log_analises.txt`; a definição das
variáveis está em `dicionario_de_dados.md`.

## 1. Rastreabilidade da execução

- **Ambiente registrado:** R 4.3.3 (2024-02-29).
- **Data da execução de referência:** 2026-12-07 12:28:52.
- **Script de consolidação:** `scripts/filtrar_campos.py`.
- **Script de análise:** `scripts/analise_cat_campos.R`.
- **Entrada da análise:** `dados/brutos/campos_cat.csv.gz` (4.348 registros, 29 colunas).
- **Saída da análise:** 37 tabelas em `dados/processados/` e o log integral em
  `auditoria/log_analises.txt`.

## 2. Deduplicação

O INSS republica registros em snapshots mensais sucessivos. A deduplicação
compara todas as colunas, exceto `arquivo` (nome do CSV de origem):

```r
dados <- dados %>% distinct(across(-arquivo), .keep_all = TRUE)
```

| Verificação | Resultado |
|---|---|
| Registros brutos consolidados | 4.348 |
| Registros após deduplicação | 3.892 |
| Duplicatas removidas | 456 (10,5%) |

## 3. Consistência dos totais

| Verificação | Resultado |
|---|---|
| Média anual de CAT | 649 (3.892 ÷ 6) |
| Enfermagem | 754 (19,4%) |
| Mulheres na enfermagem | 651/754 = 86,3% |
| Idade média na enfermagem | 37,7 anos |
| Capítulo XXI da CID-10: enfermagem vs demais | 24,7% vs 1,8% |
| Exposição biológica direta: enfermagem vs demais | 29,9% (221/740) vs 1,4% |
| Exposição biológica com missing como não exposto | 221/754 = 29,3% |
| Lesões em dedos: enfermagem vs demais | 49,1% vs 19,3% |
| Acidentes de trajeto: enfermagem vs demais | 14,9% vs 26,6% |
| Razão de prevalência de trajeto (demais vs enfermagem) | 1,79 (IC95% 1,47–2,20) |
| Óbitos na enfermagem | 0/504 registros com informação |
| CAT do setor saúde (CNAE Q) | 1.237 (31,8%) |

A soma da coluna `n` em `tab_ano.csv` deve ser 3.892. A soma da coluna `n` em
`tab_gravidade_grupo.csv` deve ser 3.242, correspondente à comparação principal
(754 + 146 + 2.342).

## 4. Completude das variáveis

| Variável | Registros com informação |
|---|---|
| Data de acidente válida | 3.892 |
| Idade válida | 3.885 |
| CBO | 3.706 |
| CID-10 | 3.835 |
| CNAE | 3.883 |
| Indicador de óbito | 2.763 |

Os percentuais das tabelas são calculados sobre registros não ausentes na
variável analisada, salvo indicação contrária no log. Por isso, o denominador de
algumas linhas pode ser menor que 3.892.

## 5. Checagens específicas

- **Categoria “Outros (enfermagem)”.** A linha combina “Enfermeiro do trabalho”
  (n = 2) e “Outros (enfermagem)” (n = 7), totalizando n = 9. Valores conferidos:
  idade média 34,8 anos; 77,8% mulheres; 55,6% trauma; 11,1% capítulo XXI; 22,2%
  trajeto.
- **Série temporal.** A descrição removeu a afirmação de patamar superior a 80 CAT
  por mês em 2023 e 2024. O log registra as descontinuidades de cobertura em
  janeiro a maio de 2022, junho de 2023 e setembro a dezembro de 2024.
- **Comparação nacional.** Não há afirmação de que a proporção de trajeto seja
  superior à média nacional, pois essa comparação não está documentada na base.
- **Óbitos.** Foram 13 óbitos informados no total; nenhum entre os 504 registros de
  enfermagem com informação de desfecho.
- **p-valores.** Como a base é um conjunto de registros administrativos do período,
  e não uma amostra probabilística, os testes são descritos como medidas
  descritivas de associação.

## 6. Integridade dos arquivos

O manifesto `manifesto_sha256.csv` registra tamanho e SHA-256 de todos os arquivos
versionados. O verificador confere os hashes e os totais-chave:

```bash
python3 auditoria/verificar_manifesto.py --check
```

Chaves esperadas: 4.348 registros brutos, 3.892 CAT na tabela anual e 3.242 CAT na
comparação principal.
