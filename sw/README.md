# Vitis build

This directory contains the **Vitis (software) part of the project**.  
The build flow is executed by Vitis in script mode using a Python entrypoint (run via `vitis -s ...`).

---

## Build options

There are two ways to build the project.

---

### Build using scripts

From the repository root:

**Windows**
```powershell
.\build.ps1
```

**Linux**
```csh
./build.csh
```

---

### Build manually from Vitis

If the build scripts do not work, the project can be built directly from Vitis.

1. Open Vitis  
2. Open the **Console**  
3. Run the following command:

```tcl
vitis -s <ABSOLUTE_PATH_TO_REPO>/tools/build_app.py
```

If your entrypoint is located under `scripts/` instead of `tools/`, use:

```tcl
vitis -s <ABSOLUTE_PATH_TO_REPO>/scripts/build.py
```
