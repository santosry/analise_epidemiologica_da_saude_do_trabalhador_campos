#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Gera e verifica o manifesto SHA-256 dos arquivos do estudo atual.

Uso:
    python3 auditoria/verificar_manifesto.py --write
    python3 auditoria/verificar_manifesto.py --check

O manifesto cobre README, scripts, dados e registros de auditoria. Ficam de fora
apenas o próprio manifesto, artefatos gerados (saidas/, *.rds, __pycache__) e
arquivos de sistema.
"""
from __future__ import annotations

import argparse
import csv
import gzip
import hashlib
import sys
from pathlib import Path

BASE = Path(__file__).resolve().parents[1]
MANIFEST = BASE / "auditoria" / "manifesto_sha256.csv"
EXCLUDE_DIRS = {"saidas", "__pycache__", ".git", ".pytest_cache"}
EXCLUDE_SUFFIXES = {".rds", ".pyc"}
EXCLUDE_NAMES = {MANIFEST.name, ".DS_Store", "Thumbs.db"}


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def iter_files():
    for path in sorted(BASE.rglob("*")):
        if not path.is_file():
            continue
        rel = path.relative_to(BASE)
        if any(part in EXCLUDE_DIRS for part in rel.parts):
            continue
        if path.suffix.lower() in EXCLUDE_SUFFIXES:
            continue
        if path.name in EXCLUDE_NAMES:
            continue
        yield path, rel


def write_manifest() -> None:
    rows = [
        {
            "caminho": rel.as_posix(),
            "tamanho_bytes": path.stat().st_size,
            "sha256": sha256(path),
        }
        for path, rel in iter_files()
    ]
    MANIFEST.parent.mkdir(parents=True, exist_ok=True)
    with MANIFEST.open("w", encoding="utf-8", newline="") as handle:
        writer = csv.DictWriter(
            handle, fieldnames=["caminho", "tamanho_bytes", "sha256"]
        )
        writer.writeheader()
        writer.writerows(rows)
    print(f"Manifesto gravado: {MANIFEST.relative_to(BASE)} ({len(rows)} arquivos)")


def check_manifest() -> int:
    if not MANIFEST.exists():
        print(f"ERRO: manifesto ausente: {MANIFEST}", file=sys.stderr)
        return 1

    with MANIFEST.open(encoding="utf-8", newline="") as handle:
        expected = {row["caminho"]: row for row in csv.DictReader(handle)}

    errors = []
    found = set()
    for path, rel in iter_files():
        key = rel.as_posix()
        found.add(key)
        row = expected.get(key)
        if row is None:
            errors.append(f"arquivo não listado no manifesto: {key}")
            continue
        size = path.stat().st_size
        if str(size) != row["tamanho_bytes"]:
            errors.append(
                f"tamanho divergente: {key} (esperado {row['tamanho_bytes']}, atual {size})"
            )
        digest = sha256(path)
        if digest != row["sha256"]:
            errors.append(f"SHA-256 divergente: {key}")

    for key in sorted(set(expected) - found):
        errors.append(f"arquivo do manifesto não encontrado: {key}")

    if errors:
        print("Falha na verificação do manifesto:", file=sys.stderr)
        for error in errors:
            print(f"  - {error}", file=sys.stderr)
        return 1

    print(f"Manifesto OK: {len(expected)} arquivos verificados.")
    return 0


def check_key_totals() -> int:
    errors = []

    raw = BASE / "dados" / "brutos" / "campos_cat.csv.gz"
    if not raw.exists():
        errors.append(f"base consolidada ausente: {raw.relative_to(BASE)}")
    else:
        with gzip.open(raw, "rt", encoding="utf-8", newline="") as handle:
            reader = csv.reader(handle)
            header = next(reader)
            rows = sum(1 for _ in reader)
        if len(header) != 29:
            errors.append(f"base consolidada com {len(header)} colunas; esperado 29")
        if rows != 4348:
            errors.append(f"base consolidada com {rows} linhas; esperado 4348")

    ano = BASE / "dados" / "processados" / "tab_ano.csv"
    if not ano.exists():
        errors.append("tabela anual ausente: dados/processados/tab_ano.csv")
    else:
        with ano.open(encoding="utf-8", newline="") as handle:
            total = sum(int(row["n"]) for row in csv.DictReader(handle))
        if total != 3892:
            errors.append(f"tab_ano.csv soma {total} CAT; esperado 3892")

    gravidade = BASE / "dados" / "processados" / "tab_gravidade_grupo.csv"
    if not gravidade.exists():
        errors.append("tabela de gravidade ausente: dados/processados/tab_gravidade_grupo.csv")
    else:
        with gravidade.open(encoding="utf-8", newline="") as handle:
            total = sum(int(row["n"]) for row in csv.DictReader(handle))
        if total != 3242:
            errors.append(
                f"tab_gravidade_grupo.csv soma {total} CAT; esperado 3242 (comparação)"
            )

    if errors:
        print("Falha na verificação dos totais-chave:", file=sys.stderr)
        for error in errors:
            print(f"  - {error}", file=sys.stderr)
        return 1

    print("Totais-chave OK: 4.348 registros brutos, 3.892 CAT e 3.242 na comparação.")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--write", action="store_true", help="regrava o manifesto SHA-256")
    group.add_argument("--check", action="store_true", help="verifica o manifesto e os totais-chave")
    args = parser.parse_args()

    if args.write:
        write_manifest()
        return 0

    status = check_manifest()
    status |= check_key_totals()
    return status


if __name__ == "__main__":
    raise SystemExit(main())
