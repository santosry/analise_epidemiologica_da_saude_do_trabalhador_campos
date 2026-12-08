#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Extrai o denominador de profissionais de saúde do CNES/DATASUS.

Fonte: arquivos anuais ``BASE_DE_DADOS_CNES_YYYY12.ZIP`` publicados em
ftp://ftp.datasus.gov.br/cnes/. O script lê, dentro de cada ZIP, as tabelas
``tbEstabelecimento`` (para identificar os estabelecimentos de Campos dos
Goytacazes, IBGE 330100) e ``tbCargaHorariaSus`` (vínculos profissionais,
CBO, carga horária e indicador de vinculação).

Saída agregada (sem nomes, CNS, CPF ou CNPJ):
    ano;grupo;vinculo;links;horas_semana;profissionais

Uso (a partir da raiz do estudo):
    python scripts/extrair_denominador_cnes.py \
        --cnes-dir dados/brutos/cnes \
        --out dados/processados/denominador_cnes.csv
"""
from __future__ import annotations

import argparse
import collections
import csv
import hashlib
import io
import json
import zipfile
from pathlib import Path

MUNICIPIO = "330100"
ENFERMAGEM = {"2235", "3222"}
OUTROS_SAUDE = {
    "2231", "2232", "2233", "2234", "2236", "2237", "2238",
    "2251", "2252", "2253", "3242", "3221", "3223", "3224",
    "3225", "3251", "3252", "3253", "5151", "5152", "5153",
}


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def abrir_csv(zf: zipfile.ZipFile, prefixo: str):
    nome = next(n for n in zf.namelist() if n.lower().startswith(prefixo))
    return io.TextIOWrapper(zf.open(nome), encoding="latin-1", newline="")


def processar_zip(caminho: Path) -> list[dict]:
    ano = int(caminho.stem.split("_")[-1][:4])
    zf = zipfile.ZipFile(caminho)
    unidades = set()
    with abrir_csv(zf, "tbestabelecimento") as fh:
        for row in csv.DictReader(fh, delimiter=";", quotechar='"'):
            if row.get("CO_MUNICIPIO_GESTOR", "").strip() == MUNICIPIO:
                unidades.add(row["CO_UNIDADE"].strip())

    contagem = collections.Counter()
    horas = collections.Counter()
    profissionais = collections.defaultdict(set)

    with abrir_csv(zf, "tbcargahoraria") as fh:
        for row in csv.DictReader(fh, delimiter=";", quotechar='"'):
            if row["CO_UNIDADE"].strip() not in unidades:
                continue
            cbo4 = row["CO_CBO"].strip()[:4]
            if cbo4 in ENFERMAGEM:
                grupo = "Enfermagem"
            elif cbo4 in OUTROS_SAUDE:
                grupo = "Outros da saúde"
            else:
                continue
            vinculo = (row.get("IND_VINCULACAO") or "").strip()[:2]
            chave = (grupo, vinculo)
            contagem[chave] += 1
            total_horas = 0.0
            for campo in (
                "QT_CARGA_HORARIA_AMBULATORIAL",
                "QT_CARGA_HOR_HOSP_SUS",
                "QT_CARGA_HORARIA_OUTROS",
            ):
                try:
                    total_horas += float(row.get(campo) or 0)
                except ValueError:
                    pass
            horas[chave] += total_horas
            profissionais[chave].add(row["CO_PROFISSIONAL_SUS"])

    linhas = [
        {
            "ano": ano,
            "grupo": grupo,
            "vinculo": vinculo,
            "links": contagem[(grupo, vinculo)],
            "horas_semana": round(horas[(grupo, vinculo)], 1),
            "profissionais": len(profissionais[(grupo, vinculo)]),
        }
        for grupo, vinculo in contagem
    ]
    print(
        f"{caminho.name}: {len(unidades)} estabelecimentos | "
        f"{sum(contagem.values())} vínculos | sha256={sha256(caminho)[:16]}…",
        flush=True,
    )
    return linhas


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--cnes-dir", default="dados/brutos/cnes", type=Path)
    ap.add_argument("--out", default="dados/processados/denominador_cnes.csv", type=Path)
    ap.add_argument("--competencia", default="12", help="mês de competência (padrão: 12)")
    args = ap.parse_args()

    zips = sorted(args.cnes_dir.glob(f"BASE_DE_DADOS_CNES_*{args.competencia}.ZIP"))
    if not zips:
        raise SystemExit(
            f"Nenhum arquivo BASE_DE_DADOS_CNES_*{args.competencia}.ZIP em {args.cnes_dir}. "
            "Baixe em ftp://ftp.datasus.gov.br/cnes/."
        )

    linhas: list[dict] = []
    for z in zips:
        linhas.extend(processar_zip(z))

    args.out.parent.mkdir(parents=True, exist_ok=True)
    with args.out.open("w", encoding="utf-8", newline="") as fh:
        w = csv.DictWriter(
            fh,
            fieldnames=["ano", "grupo", "vinculo", "links", "horas_semana", "profissionais"],
            delimiter=";",
        )
        w.writeheader()
        w.writerows(sorted(linhas, key=lambda r: (r["ano"], r["grupo"], r["vinculo"])))

    resumo = {
        "arquivos": [z.name for z in zips],
        "municipio": MUNICIPIO,
        "saida": str(args.out),
    }
    print(json.dumps(resumo, ensure_ascii=False, indent=2))
    print(f"OK: {len(linhas)} linhas agregadas em {args.out}")


if __name__ == "__main__":
    main()
