# Vivado build

This directory contains the **Vivado (hardware) part of the project**.  
The build flow is based on the Tcl script `scripts/build.tcl`.

All generated Vivado files and projects are created in the `project/` directory.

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
```bash
./build.csh
```

---

### Build manually from Vivado

If the build scripts do not work, the project can be built directly from Vivado.

1. Open Vivado  
2. Open **Tools → Tcl Console**  
3. Run the following command:

```tcl
source <ABSOLUTE_PATH_TO_REPO>/scripts/build.tcl
```

### IMPORTANT

After modifying hardware part xsa has to be saved in platform_output dir and rechenged in Vitis.
