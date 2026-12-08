# Denominador de profissionais de saúde (CNES/DATASUS)

## 1. Objetivo

Estimar taxas de notificação de CAT por **1.000 vínculos empregados em
estabelecimentos de saúde** de Campos dos Goytacazes, comparando a enfermagem com
os demais profissionais de saúde. O denominador não é a população residente: como
a CAT cobre o emprego formal, o denominador compatível é o estoque de vínculos
formais no município do estabelecimento.

## 2. Fonte

- **Sistema:** Cadastro Nacional de Estabelecimentos de Saúde (CNES/DATASUS).
- **Acesso:** ftp://ftp.datasus.gov.br/cnes/
- **Competências:** dezembro de 2019, 2020, 2021, 2022, 2023 e 2024.
- **Arquivos:** `BASE_DE_DADOS_CNES_YYYY12.ZIP` (nacional; ~400–600 MB cada).
- **Hashes:** `auditoria/sha256_cnes.txt`.
- **Data de acesso:** 7 de dezembro de 2026.

## 3. Extração

Para cada competência:

1. `tbEstabelecimento`: selecionam-se os estabelecimentos com
   `CO_MUNICIPIO_GESTOR = 330100` (Campos dos Goytacazes).
2. `tbCargaHorariaSus`: mantêm-se os vínculos desses estabelecimentos.
3. Classificam-se os CBOs:
   - **Enfermagem:** famílias 2235 (enfermeiros) e 3222 (técnicos e auxiliares).
   - **Outros da saúde:** 2231–2234, 2236–2238, 2251–2253, 3242, 3221, 3223–3225,
     3251–3253 e 5151–5153.
4. Registram-se o número de vínculos, a soma de horas semanais e o número de
   profissionais distintos (hash `CO_PROFISSIONAL_SUS`).
5. Filtram-se os vínculos com `IND_VINCULACAO` iniciado por `01` (empregado),
   categoria mais próxima da cobertura da CAT.

O script `scripts/extrair_denominador_cnes.py` executa as etapas e grava
`dados/processados/denominador_cnes.csv` (sem nomes, CNS ou CPF).

## 4. Denominadores (vínculos empregados)

| Ano | Enfermagem | Outros da saúde | Estabelecimentos |
|---|---:|---:|---:|
| 2019 | 3.881 | 4.066 | 1.124 |
| 2020 | 3.885 | 3.955 | 1.159 |
| 2021 | 3.952 | 3.988 | 1.206 |
| 2022 | 3.927 | 3.872 | 1.257 |
| 2023 | 4.008 | 3.770 | 1.335 |
| 2024 | 4.462 | 3.840 | 1.424 |

## 5. Taxas de CAT por 1.000 vínculos

| Ano | Enfermagem (n) | Taxa (IC95%) | Outros da saúde (n) | Taxa (IC95%) | RR (IC95%) |
|---|---:|---:|---:|---:|---:|
| 2019 | 135 | 34,8 (29,2–41,2) | 27 | 6,6 (4,4–9,7) | 5,24 (3,47–7,92) |
| 2020 | 115 | 29,6 (24,4–35,5) | 20 | 5,1 (3,1–7,8) | 5,85 (3,64–9,41) |
| 2021 | 170 | 43,0 (36,8–50,0) | 29 | 7,3 (4,9–10,4) | 5,92 (3,99–8,77) |
| 2022 | 76 | 19,4 (15,2–24,2) | 9 | 2,3 (1,1–4,4) | 8,33 (4,17–16,62) |
| 2023 | 132 | 32,9 (27,6–39,1) | 32 | 8,5 (5,8–12,0) | 3,88 (2,64–5,71) |
| 2024 | 126 | 28,2 (23,5–33,6) | 29 | 7,6 (5,1–10,8) | 3,74 (2,50–5,60) |

IC95% exato (chi-quadrado) para as taxas; RR com IC de Katz. A taxa de 2022
acompanha a lacuna de cobertura dos arquivos de CAT e não deve ser lida como
redução real do risco.

## 6. Limitações

- O CNES cobre estabelecimentos de saúde; cerca de 2,5% das CAT da enfermagem
  ocorreram em estabelecimentos de outras seções CNAE.
- O denominador inclui vínculos registrados, não equivalentes a jornada integral;
  a soma de horas permite análise de sensibilidade, mas as colunas de carga
  horária não são comparáveis entre 2019–2020 e 2021–2024.
- O filtro `IND_VINCULACAO = 01` aproxima o denominador da cobertura da CAT, mas
  não garante correspondência individual entre as fontes.
- O CNES pode conter vínculos de profissionais que também atuam em outros
  municípios; a taxa é calculada por vínculo no município do estabelecimento.
- As taxas são de **notificação** por vínculo, não de incidência: a subnotificação
  da CAT permanece.

## 7. Reprodutibilidade

```bash
python scripts/extrair_denominador_cnes.py \
    --cnes-dir dados/brutos/cnes \
    --out dados/processados/denominador_cnes.csv

python scripts/calcular_taxas_cnes.py
```

O primeiro comando requer os seis ZIPs do CNES; o segundo lê
`dados/brutos/campos_cat.csv.gz` e o denominador agregado.
