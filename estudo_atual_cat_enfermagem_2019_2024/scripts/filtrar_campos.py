"""Consolida os microdados de CAT do INSS (2019-2024) e filtra Campos dos Goytacazes (IBGE 3301009).

Os arquivos do INSS mudam de layout ao longo do tempo (24, 25 ou 27 colunas; campos ora
com código+descrição no mesmo campo, ora em colunas separadas; datas ora DD/MM/AAAA, ora AAAA/MM).
Por isso o mapeamento é feito pelo NOME do cabeçalho e os códigos são extraídos por regex.
"""
import argparse
import glob
import os
import re
import unicodedata
from pathlib import Path

import pandas as pd

BASE = Path(__file__).resolve().parents[1]
DEFAULT_OUT = BASE / "dados" / "brutos" / "campos_cat.csv.gz"


def parse_args():
    parser = argparse.ArgumentParser(
        description="Consolida microdados CAT do INSS e filtra Campos dos Goytacazes (IBGE 3301009)."
    )
    parser.add_argument(
        "--raw", required=True,
        help="Diretório com os arquivos CSV brutos de CAT do INSS (busca recursiva)."
    )
    parser.add_argument(
        "--out", default=str(DEFAULT_OUT),
        help="CSV consolidado de saída (.csv ou .csv.gz). Padrão: dados/brutos/campos_cat.csv.gz"
    )
    return parser.parse_args()


ARGS = parse_args()
RAW = str(Path(ARGS.raw).expanduser().resolve())
OUT = str(Path(ARGS.out).expanduser().resolve())
if not os.path.isdir(RAW):
    raise SystemExit(f"Diretório de entrada não encontrado: {RAW}")
os.makedirs(os.path.dirname(OUT), exist_ok=True)


def norm(s):
    s = unicodedata.normalize("NFKD", str(s))
    s = "".join(c for c in s if not unicodedata.combining(c))
    return re.sub(r"\s+", " ", s.strip().lower())


# regras de mapeamento: (regex no cabeçalho normalizado, variável)
REGRAS = [
    (r"\bagente\b", "agente"), (r"\bdata acidente\b", "data_acidente"), (r"\bcbo\b", "cbo"),
    (r"\bcid\b", "cid"), (r"\bcnae", "cnae"), (r"\bemitente\b", "emitente"),
    (r"\bespecie\b", "especie"), (r"\bfiliacao\b", "filiacao"),
    (r"\bindica obito\b", "indicador"), (r"\bmunic empr\b", "municipio"),
    (r"\bnatureza\b", "natureza"), (r"\borigem\b", "origem"),
    (r"\bparte corpo\b", "parte_corpo"), (r"\bsexo\b", "sexo"),
    (r"\btipo do acidente\b", "tipo_acidente"),
    (r"\buf munic\. acidente\b", "uf_acidente"),
    (r"\buf munic\. empregador\b", "uf_empregador"),
    (r"\bdata afastamento\b", "data_afastamento"), (r"\bdata despacho\b", "data_despacho"),
    (r"\bdata nascimento\b", "data_nascimento"), (r"\bdata emissao\b", "data_emissao"),
    (r"\btipo de empregador\b", "tipo_empregador"), (r"\bcnpj\b", "cnpj"),
]

RE_CBO = re.compile(r"\b(\d{6})\b")
RE_CID = re.compile(r"\b([A-Z]\d{2})\.?(\d)?\b")
RE_CNAE = re.compile(r"\b(\d{4,7}(?:-\d/\d{2})?)\b")


def consertar_mojibake(s):
    if isinstance(s, str) and "Ã" in s:
        try:
            return s.encode("latin-1").decode("utf-8")
        except (UnicodeEncodeError, UnicodeDecodeError):
            return s
    return s


def extrair(valor, regex, grupos=1):
    if not isinstance(valor, str):
        return None, None
    valor = consertar_mojibake(valor).strip()
    m = regex.search(valor.upper())
    if not m:
        return None, valor or None
    cod = "".join(g for g in m.groups() if g) if grupos > 1 else m.group(1)
    desc = valor[m.end():].lstrip(" -") or None
    return cod, desc


partes = []
for arq in sorted(glob.glob(os.path.join(RAW, "**", "*.csv"), recursive=True)):
    df = pd.read_csv(arq, sep=";", encoding="latin-1", dtype=str, header=0,
                     on_bad_lines="skip", na_values=["", " "], low_memory=False)
    mapa, vistos = {}, {}
    for col in df.columns:
        alvo = None
        for teste, var in REGRAS:
            if re.search(teste, norm(col)):
                alvo = var
                break
        if alvo is None:
            continue
        vistos[alvo] = vistos.get(alvo, 0) + 1
        if vistos[alvo] > 1:
            if alvo in ("cbo", "cid", "cnae"):
                alvo = alvo + "_desc"
            else:
                alvo = f"{alvo}{vistos[alvo]}"
        mapa[col] = alvo

    df = df[list(mapa)].rename(columns=mapa)
    for c in df.columns:
        df[c] = df[c].astype("string").str.strip()

    df["municipio"] = df["municipio"].astype(str).str.split("-").str[0].str.strip()
    cam = df[df["municipio"].str.startswith("330100")].copy()
    if cam.empty:
        print(f"{os.path.basename(arq)[:34]:36s} n=    0 (sem registros de Campos)")
        continue

    for col, rx in [("cbo", RE_CBO), ("cid", RE_CID), ("cnae", RE_CNAE)]:
        if col not in cam.columns:
            cam[col], cam[col + "_desc"] = None, None
            continue
        par = cam[col].map(lambda v: extrair(v, rx, grupos=rx.groups))
        cam[col] = [p[0] for p in par]
        if col + "_desc" not in cam.columns:
            cam[col + "_desc"] = None
        cam[col + "_desc"] = [p[1] for p in par]

    cam["arquivo"] = os.path.basename(arq)
    partes.append(cam)
    print(f"{os.path.basename(arq)[:34]:36s} n={len(cam):5d} colunas={len(mapa)}")

base = pd.concat(partes, ignore_index=True)
base["municipio"] = base["municipio"].str.split("-").str[0]
for c in ["cbo_desc", "cid_desc", "cnae_desc", "data_afastamento", "tipo_empregador", "cnpj"]:
    if c not in base.columns:
        base[c] = None

# preenche descrições a partir dos arquivos que as trazem
for col in ["cbo", "cid", "cnae"]:
    mp = (base.dropna(subset=[col + "_desc"]).drop_duplicates(col)
          .set_index(col)[col + "_desc"])
    base[col + "_desc"] = base[col + "_desc"].fillna(base[col].map(mp))

if OUT.lower().endswith(".gz"):
    base.to_csv(OUT, index=False, encoding="utf-8", compression="gzip")
else:
    base.to_csv(OUT, index=False, encoding="utf-8")
print("\nTOTAL:", len(base))
print(base["municipio"].value_counts().head(3))
