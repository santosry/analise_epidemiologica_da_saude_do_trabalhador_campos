# Arquivos do CNES (não versionados)

Baixe os seis arquivos anuais do DATASUS e mantenha-os neste diretório com os
nomes originais:

```bash
for ano in 2019 2020 2021 2022 2023 2024; do
  curl -O "ftp://ftp.datasus.gov.br/cnes/BASE_DE_DADOS_CNES_${ano}12.ZIP"
done
```

| Arquivo | Tamanho | SHA-256 |
|---|---|---|
| BASE_DE_DADOS_CNES_201912.ZIP | 397 MB | 6e2d8fc60b633eb6f041edd9dd67b684b76d3d4db3f4cbc975944da97b86f09e |
| BASE_DE_DADOS_CNES_202012.ZIP | 426 MB | c3da0608019c9a349bf00f884904020511dcb2fe380c96b02be4f11c89832089 |
| BASE_DE_DADOS_CNES_202112.ZIP | 478 MB | 4bd87bdd601deed09e0af43be1bc233641b92d18d6d31ad66c60d77545bfaa8b |
| BASE_DE_DADOS_CNES_202212.ZIP | 509 MB | da33e231accaf2348c74804e551fdcdf73520a9f618844c33402e503e3bc60d3 |
| BASE_DE_DADOS_CNES_202312.ZIP | 550 MB | b7933bb5af98e594d3b39652d28c1129b03844c2715594138cb264cc8d51bd42 |
| BASE_DE_DADOS_CNES_202412.ZIP | 596 MB | 6490fe149865f9094f4420285f91d02088614b633a7860e37cc816b7b4c87a01 |

Os arquivos contêm nomes e CNS dos profissionais e, por isso, **não são
versionados**. O script `scripts/extrair_denominador_cnes.py` lê os ZIPs
localmente e grava apenas contagens agregadas.
