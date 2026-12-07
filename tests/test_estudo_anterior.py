# -*- coding: utf-8 -*-
"""Ponte de CI para os dois estudos deste repositório.

O workflow da raiz executa `pytest tests`. Esta suíte encaminha para os testes
do estudo anterior (dentro de seu diretório) e para o verificador de manifesto
do estudo atual. Assim, a CI histórica continua válida sem duplicar os testes.
"""
import subprocess
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[1]
ESTUDO_ANTERIOR = RAIZ / "estudo_anterior_multifonte_2015_2025"
VERIFICADOR_ATUAL = (
    RAIZ
    / "estudo_atual_cat_enfermagem_2019_2024"
    / "auditoria"
    / "verificar_manifesto.py"
)


def test_estudo_anterior():
    resultado = subprocess.run(
        [sys.executable, "-m", "pytest", "tests", "-q"],
        cwd=ESTUDO_ANTERIOR,
    )
    assert resultado.returncode == 0, "os testes do estudo anterior falharam"


def test_manifesto_estudo_atual():
    resultado = subprocess.run(
        [sys.executable, str(VERIFICADOR_ATUAL), "--check"],
        cwd=RAIZ,
    )
    assert resultado.returncode == 0, "a verificação do estudo atual falhou"
