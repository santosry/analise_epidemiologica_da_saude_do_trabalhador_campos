# Análises de robustez

Este documento resume as verificações de sensibilidade do estudo e indica os
arquivos que as reproduzem. O log completo está em `auditoria/log_robustez.txt`;
as tabelas, em `dados/processados/robustez_*.csv`.

## 1. Definição de exposição biológica

- Códigos CID-10 observados no intervalo Z20–Z29: Z20.0 (8), Z20.8 (15) e Z20.9
  (194) — todos de contato/exposição, sem códigos de portador ou imunização.
- Concordância CID × agente: κ = 0,40; 139 registros só por CID, 67 só por agente,
  78 por ambos.
- Prevalência na enfermagem: 29,9% (221/740; definição principal), 28,6% (apenas
  Z20.8/Z20.9), 14,5% (apenas agente) e 8,8% (exigência de ambos).
- A direção das diferenças entre grupos não se altera em nenhuma definição.

Arquivo: `dados/processados/robustez_exposicao.csv`.

## 2. Dados ausentes e denominadores

- Parte do corpo: 0% de ausência.
- Óbito: 33,2% de ausência na enfermagem e 30,6% nas demais ocupações.
- Limites extremos para a mortalidade proporcional: 0–33,2% na enfermagem;
  sob a taxa das demais ocupações (0,68%), seriam esperados 3,4 óbitos entre os
  504 registros com informação.
- Teste de Fisher: p = 0,067 (observado), 0,070 (ausentes = não óbito) e 0,53
  (ausentes = óbito).

Arquivo: `dados/processados/robustez_ausencia.csv` e
`dados/processados/robustez_mortalidade.csv`.

## 3. Razões de prevalência com variância robusta

Modelo de Poisson modificado (log-linear) com variância HC1, referência =
enfermagem:

| Desfecho | Comparação | RP bruta (IC95%) | RP ajustada* (IC95%) |
|---|---|---|---|
| Trajeto | Demais ocupações | 1,79 (1,49–2,15) | 1,87 (1,53–2,28) |
| Trajeto | Outros da saúde | 1,48 (1,04–2,10) | 1,44 (1,01–2,05) |
| Dedos | Demais ocupações | 2,55 (2,28–2,84) | 2,82 (2,46–3,23) |
| Exposição biológica | Demais ocupações | 21,4 (14,9–31,3) | 21,7 (14,7–32,3) |

\* Ajuste por sexo, faixa etária e ano; para trajeto, o ajuste adicional por setor
produziu 1,93 (1,48–2,51). Incluindo administrativo/comércio entre as demais
ocupações, a RP bruta de trajeto foi 2,05 (1,71–2,45).

## 4. Estabilidade da ACM e do agrupamento

- ACM: 12,8% de inércia nos dois primeiros eixos; permutação (499 réplicas)
  indicou 7,8% esperados (p = 0,002).
- Bootstrap (499): RV mediano = 0,90; 91% dos replicados com RV > 0,80;
  correlação por eixo de 0,99 (eixo 1) e 0,91 (eixo 2).
- Ward (500 réplicas): Jaccard = 1,00 (bancários), 0,83 (serviços/indústria/
  transporte) e 0,18 (saúde); ARI mediano = 0,36. Os três perfis são descrição
  exploratória, não tipologia validada.

Arquivos: `robustez_acm_permutacao.csv`, `robustez_acm_bootstrap.csv` e
`robustez_ward.csv`.

## 5. Mortalidade proporcional

- 0/504 na enfermagem (0%; IC95% 0–0,76), contra 0,68% nas demais ocupações e
  1,01% nos outros profissionais de saúde.
- A CAT registra a morte no acidente, não a mortalidade subsequente; a letalidade
  da exposição biológica (HIV, hepatites B e C) não é testável com esses dados e
  exigiria vinculação ao SINAN e aos sistemas de mortalidade.

## 6. Tendência temporal e cobertura

Modelos quasi-Poisson com erro-padrão HAC (Newey-West, lag 6):

| Especificação | IRR/mês (IC95%) | p |
|---|---|---|
| A. Todos os meses | 1,008 (0,995–1,021) | 0,242 |
| B. Todos + lacuna documentada | 1,013 (1,008–1,019) | <0,001 |
| C. Sem lacunas documentadas | 1,015 (1,010–1,020) | <0,001 |
| D. Todos + lacuna empírica | 1,009 (0,998–1,020) | 0,120 |
| E. Sem lacunas empíricas | 1,009 (0,999–1,020) | 0,090 |
| F. Inclinação pós-2020 (segmentado) | 1,008 (0,995–1,022) | — |

ACF(1) dos resíduos = 0,51; Ljung-Box p < 0,001. A estimativa com erro-padrão
baseado no modelo (0,78%/mês; IC95% 1,001–1,015; p = 0,033) não se sustenta
quando a autocorrelação é acomodada. A direção positiva é consistente, mas a
magnitude e a significância dependem da modelagem da cobertura; a série não mede
incidência.

Arquivo: `dados/processados/robustez_tendencia.csv`.

## 7. Reprodutibilidade

```bash
Rscript scripts/analises_robustez.R
Rscript scripts/estabilidade_ward.R
```

Semente: `20240101`. O log é gravado em `auditoria/log_robustez.txt`.
