proc add_repo_files {fileset dir exts_csv} {
    set obj [get_filesets $fileset]

    set dirs [get_dir_list $dir]
    set files [get_file_list $dirs $exts_csv]

    if {[llength $files] > 0} {
        add_files -norecurse -fileset $obj $files
    }
    return $files
}