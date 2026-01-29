from __future__ import annotations
import sys
from pathlib import Path
from settings import *
from common import *

def main() -> int:

    xsa = find_xsa(xsa_dir)
    print(f"Using XSA: {xsa}")

    workspace_dir.mkdir(parents=True, exist_ok=True) 

    try:
        from vitis import create_client
    except Exception as e:
        print("ERROR: Cannot import 'vitis' Python module.")
        print("Run this script via: vitis -s scripts/build_app.py")
        print(f"Details: {e}")
        return 3

    client = create_client()
    client.set_workspace(str(workspace_dir))

    # create platform
    plat = client.create_platform_component(
        name=platform_name,
        hw_design=str(xsa),
        os=platform_os,
        cpu=platform_cpu,
        domain_name=domain_name,
    )
    plat.build()

    xpfms = list(workspace_dir.rglob("*.xpfm"))
    if not xpfms:
        print("ERROR: .xpfm was not generated. Check platform build output.")
        return 4
    xpfm_path = sorted(xpfms, key=lambda p: p.stat().st_mtime, reverse=True)[0]
    print(f"Using XPFM: {xpfm_path}")

    # create app
    app = client.create_app_component(
        name=app_name,
        platform=str(xpfm_path),
        domain=domain_name,
        template=app_template,
    )

    app_root = workspace_dir / app_name
    app_src_candidates = [p for p in app_root.rglob("src") if p.is_dir()]
    if not app_src_candidates:
        print(f"ERROR: Cannot find app src directory under: {app_root}")
        return 5
    app_src = app_src_candidates[0]
    print(f"App src dir: {app_src}")


    for f in get_files(src_dir, import_exts):
        dst = app_src / f.name
        dst.write_bytes(f.read_bytes())
        print(f"Imported: {f.name}")

    app.build()
    print("OK: platform + app built into ./project")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
