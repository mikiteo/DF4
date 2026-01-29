from __future__ import annotations
from pathlib import Path

repo = Path(__file__).resolve().parents[2]

xsa_dir = repo / "hw" / "platform_output"
src_dir = repo / "sw" / "src"
workspace_dir = repo / "sw" / "project"

platform_name = "DF4"
platform_os = "standalone"
platform_cpu = "ps7_cortexa9_0"
domain_name = "standalone_ps7_cortexa9_0"

app_name = "gpio"
app_template = "hello_world"
app_lang = "c"
import_exts = {".c", ".h", ".ld"}
