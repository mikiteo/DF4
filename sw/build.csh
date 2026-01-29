#!/bin/csh

set script_dir = `cd \`dirname "$0"\` && pwd`

if ( -f "$script_dir/scripts/build.py" ) then
    set py_script = "$script_dir/scripts/build.py"
else if ( -f "$script_dir/tools/build_app.py" ) then
    set py_script = "$script_dir/tools/build_app.py"
else
    echo "ERROR: Python build script not found"
    exit 2
endif

if ( $?VITIS_BIN && -x "$VITIS_BIN" ) then
    set vitis_cmd = "$VITIS_BIN"
else
    set vitis_cmd = `which vitis 2>/dev/null`
endif

if ( "$vitis_cmd" == "" ) then
    foreach root ( /opt/Xilinx /opt/AMD /tools/Xilinx )
        if ( -d "$root/Vitis" ) then
            foreach d ( $root/Vitis/* )
                if ( -x "$d/bin/vitis" ) then
                    set vitis_cmd = "$d/bin/vitis"
                    break
                endif
            end
        endif
        if ( "$vitis_cmd" != "" ) break
    end
endif

if ( "$vitis_cmd" == "" ) then
    echo "ERROR: vitis not found"
    echo "Hint: source <Vitis>/settings64.csh"
    echo "Or set explicitly:"
    echo "    setenv VITIS_BIN /path/to/vitis"
    exit 3
endif

echo "Vitis:  $vitis_cmd"
echo "Script: $py_script"

"$vitis_cmd" -s "$py_script" $argv
exit $status
