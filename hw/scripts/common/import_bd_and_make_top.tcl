proc import_bd_and_make_top {bd_dir} {
    source [lindex [glob "$bd_dir/*.tcl"] 0]

    set bd_obj  [lindex [get_files -all "*.bd"] 0]
    set bd_path [get_property NAME $bd_obj];
    set bd_name [file rootname [file tail $bd_path]];

    generate_target all $bd_obj
    make_wrapper -files $bd_obj -top

    set gen_path $bd_path
    regsub {\.srcs} $gen_path {.gen} gen_path
    set gen_dir  [file dirname $gen_path]
    set wrapper  "$gen_dir/hdl/${bd_name}_wrapper.v"

    add_files -norecurse -fileset sources_1 $wrapper
    set_top_and_reorder "${bd_name}_wrapper"
}