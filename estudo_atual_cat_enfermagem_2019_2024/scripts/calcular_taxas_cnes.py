#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Calcula taxas de CAT por 1.000 vínculos empregados em estabelecimentos de saúde.

Numerador: CAT de residentes/empregadores de Campos dos Goytacazes (INSS),
por ano do acidente e grupo ocupacional (enfermagem vs outros profissionais
da saúde), após deduplicação.
Denominador: vínculos com indicador de vinculação 01 (empregado) no CNES,
competência de dezembro de cada ano.

Saída: dados/processados/taxas_cnes_2019_2024.csv

Uso (a partir da raiz do estudo):
    python scripts/calcular_taxas_cnes.py
"""
from __future__ import annotations

from pathlib import Path

import numpy as np
import pandas as pd
from scipy.stats import chi2

BASE = Path("dados/brutos")
PROC = Path("dados/processados")
CAT = BASE / "campos_cat.csv.gz"
DEN = PROC / "denominador_cnes.csv"
OUT = PROC / "taxas_cnes_2019_2024.csv"

ENFERMAGEM = {"2235", "3222"}
OUTROS_SAUDE = {
    "2231", "2232", "2233", "2234", "2236", "2237", "2238",
    "2251", "2252", "2253", "3242", "3221", "3223", "3224",
    "3225", "3251", "3252", "3253", "5151", "5152", "5153",
}


def carregar_cat() -> pd.DataFrame:
    df = pd.read_csv(CAT)
    df = df.drop_duplicates(subset=[c for c in df.columns if c != "arquivo"]).copy()
    dt = pd.to_datetime(df["data_acidente"], dayfirst=True, errors="coerce")
    dt = dt.fillna(pd.to_datetime(df["data_acidente"], format="%Y/%m", errors="coerce"))
    df["ano"] = dt.dt.year
    cbo = pd.to_numeric(df["cbo"], errors="coerce").astype("Int64").astype(str)
    df["cbo_familia"] = cbo.str.zfill(6).str[:4]
    df["grupo"] = np.select(
        [df.cbo_familia.isin(ENFERMAGEM), df.cbo_familia.isin(OUTROS_SAUDE)],
        ["Enfermagem", "Outros da saúde"],
        default="Outros grupos",
    )
    return df


def intervalo_poisson(k: int, n: int) -> tuple[float, float]:
    """IC95% exato (chi-quadrado) para taxa por 1.000."""
    if n == 0:
        return (np.nan, np.nan)
    lo = chi2.ppf(0.025, 2 * k) / 2 if k > 0 else 0.0
    hi = chi2.ppf(0.975, 2 * k + 2) / 2
    return (1000 * lo / n, 1000 * hi / n)


def main() -> None:
    cat = carregar_cat()
    contagens = (
        cat[cat.grupo.isin(["Enfermagem", "Outros da saúde"])]
        .dropna(subset=["ano"])
        .groupby(["ano", "grupo"])
        .size()
        .rename("n_cat")
        .reset_index()
    )

    den = pd.read_csv(DEN, sep=";", dtype={"vinculo": str})
    den["vinculo"] = den["vinculo"].str.zfill(2)
    den = den[den.vinculo.str.startswith("01")]
    den = den.groupby(["ano", "grupo"], as_index=False)["links"].sum()

    m = contagens.merge(den, on=["ano", "grupo"], how="inner")

    linhas = []
    for ano in sorted(m.ano.unique()):
        d = m[m.ano == ano].set_index("grupo")
        if not {"Enfermagem", "Outros da saúde"}.issubset(d.index):
            continue
        e, o = d.loc["Enfermagem"], d.loc["Outros da saúde"]
        te, oe = intervalo_poisson(int(e.n_cat), int(e.links))
        to, oo = intervalo_poisson(int(o.n_cat), int(o.links))
        rr = (e.n_cat / e.links) / (o.n_cat / o.links)
        se = np.sqrt(1 / e.n_cat + 1 / o.n_cat)
        linhas.append(
            {
                "ano": int(ano),
                "enf_n": int(e.n_cat),
                "enf_vinculos": int(e.links),
                "enf_taxa": 1000 * e.n_cat / e.links,
                "enf_li": te,
                "enf_ls": oe,
                "outros_n": int(o.n_cat),
                "outros_vinculos": int(o.links),
                "outros_taxa": 1000 * o.n_cat / o.links,
                "outros_li": to,
                "outros_ls": oo,
                "rr": rr,
                "rr_li": np.exp(np.log(rr) - 1.96 * se),
                "rr_ls": np.exp(np.log(rr) + 1.96 * se),
            }
        )

    out = pd.DataFrame(linhas)
    for c in [c for c in out.columns if c not in ("ano", "enf_n", "enf_vinculos", "outros_n", "outros_vinculos")]:
        out[c] = out[c].round(3)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    out.to_csv(OUT, index=False)
    print(out.to_string(index=False))
    print(f"\nOK: {OUT}")


if __name__ == "__main__":
    main()
