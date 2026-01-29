proc set_filetype_by_ext {fileset files ext filetype} {
    set obj [get_filesets $fileset]
    set sel [lsearch -all -inline $files "*.$ext"]
    if {[llength $sel] > 0} {
        set fobj [get_files -of_objects $obj $sel]
        if {[llength $fobj] > 0} {
            set_property file_type $filetype $fobj
        }
    }
}