from __future__ import annotations
from pathlib import Path

def find_xsa(xsa_root: Path) -> Path:
    xsas = list(xsa_root.rglob("*.xsa"))
    if not xsas:
        raise FileNotFoundError(f"No .xsa found under: {xsa_root}")
    xsas.sort(key=lambda p: p.stat().st_mtime, reverse=True)
    return xsas[0]