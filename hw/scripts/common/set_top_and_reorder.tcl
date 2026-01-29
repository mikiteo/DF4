proc set_top_and_reorder {top_name} {
    set_property top $top_name [get_filesets sources_1]
    set_property top $top_name [get_filesets sim_1]
    update_compile_order -fileset sources_1
    update_compile_order -fileset sim_1
    puts "INFO: TOP = $top_name"
}