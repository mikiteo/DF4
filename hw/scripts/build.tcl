# paths
set script_dir      [file dirname [info script]]
set repository_dir  [file normalize "$script_dir/.."]

# settings
source "$repository_dir/scripts/settings.tcl"

# project
file mkdir "$repository_dir/project"
cd "$repository_dir/project"

if {[file exists "$_xil_proj_name_.xpr"]} {
    open_project "$_xil_proj_name_"
} else {
    create_project "$_xil_proj_name_" "$repository_dir/project" \
        -part "$_part_number_" -force
}

# RTL
set rtl_files [add_repo_files sources_1 $_src_dir_ "sv,svh,v,vh,vhd,mif"]
set_filetype_by_ext sources_1 $rtl_files sv SystemVerilog

# constraints
add_repo_files constrs_1 $_cnstr_dir_ "xdc,sdc"

# sim
set sim_files [add_repo_files sim_1 $_sim_dir_ "sv,svh,v,vh,vhd"]
set_filetype_by_ext sim_1 $sim_files sv SystemVerilog

set_top_and_reorder $_inst_top_name_

# BD
import_bd_and_make_top "$repository_dir/bd"

exit