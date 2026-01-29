from __future__ import annotations
from pathlib import Path
from typing import Iterable


def get_files(
    src_dir: Path,
    exts: Iterable[str] | None = None,
) -> list[Path]:

    if not src_dir.exists():
        raise FileNotFoundError(f"Source directory does not exist: {src_dir}")

    files = [p for p in src_dir.iterdir() if p.is_file()]

    if exts is None:
        return files

    exts = {e.lower() for e in exts}
    return [p for p in files if p.suffix.lower() in exts]
