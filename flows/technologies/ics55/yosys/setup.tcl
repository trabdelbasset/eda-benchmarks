# Copyright (c) 2026 ETH Zurich and University of Bologna.
# SPDX-License-Identifier: Apache-2.0

set yosys_dir [file dirname [file normalize [info script]]]
set technology_dir [file join [file dirname $yosys_dir] technology]

if {![file isdirectory $technology_dir] && \
    [info exists ::env(ECC_PDK_ROOT)] && $::env(ECC_PDK_ROOT) ne "" && \
    [file isdirectory $::env(ECC_PDK_ROOT)]} {
    set technology_dir [file normalize $::env(ECC_PDK_ROOT)]
}

if {![file isdirectory $technology_dir]} {
    error "Missing ICsprout55 PDK in $technology_dir; link technologies/ics55/technology or set ECC_PDK_ROOT"
}

set version_marker ""
set version_file [file join $technology_dir VERSION]
if {[file isfile $version_file]} {
    set vh [open $version_file r]
    set version_marker [string trim [read $vh]]
    close $vh
}

if {$version_marker eq "ics55-v2" || \
    [file isdirectory [file join $technology_dir IP STD_cell ICsprout55_SC9T_BASIC_SVT]]} {
    set release v2
} elseif {($version_marker eq "" || $version_marker eq "ics55-v1") && \
          [file isdirectory [file join $technology_dir IP STD_cell ics55_LLSC_H7C_V1p10C100]]} {
    set release v1
} else {
    error "Missing ICsprout55 PDK in $technology_dir; link technologies/ics55/technology or set ECC_PDK_ROOT"
}

set corner "tt"
if {[info exists ::env(ICS55_CORNER)] && $::env(ICS55_CORNER) ne ""} {
    set corner [string tolower [string trim $::env(ICS55_CORNER)]]
}
if {$corner ne "tt" && $corner ne "ss"} {
    error "Unsupported ICS55_CORNER '$corner': expected 'tt' or 'ss'"
}

if {$release eq "v2"} {
    set valid_vts {SVT LVT HVT}
    set base_vt SVT
    set latch_map_file [file join $yosys_dir latch_map.v]
} else {
    set valid_vts {H7CR H7CL H7CH}
    set base_vt H7CR
    set latch_map_file [file join $yosys_dir latch_map_v1.v]
}

if {[info exists ::env(ICS55_VTS)] && [string trim $::env(ICS55_VTS)] ne ""} {
    set requested_vts [regexp -all -inline {\S+} $::env(ICS55_VTS)]
} else {
    set requested_vts [list $base_vt]
}

set vt_list {}
foreach vt $requested_vts {
    if {[lsearch -exact $valid_vts $vt] < 0} {
        error "Unsupported ICS55 VT '$vt' for $release: expected subset of {$valid_vts}"
    }
    if {[lsearch -exact $vt_list $vt] < 0} {
        lappend vt_list $vt
    }
}
if {[lsearch -exact $vt_list $base_vt] < 0} {
    lappend vt_list $base_vt
}

set tech_cells {}
foreach vt $vt_list {
    if {$release eq "v2"} {
        if {$corner eq "tt"} {
            set lib_name "ICsprout55_9T${vt}_tt_v1p2_25c_basic_nldm.lib"
        } else {
            set lib_name "ICsprout55_9T${vt}_ss_v1p08_125c_basic_nldm.lib"
        }
        set lib_path [file join $technology_dir IP STD_cell "ICsprout55_SC9T_BASIC_${vt}" liberty $lib_name]
    } else {
        if {$corner eq "tt"} {
            set lib_name "ics55_LLSC_${vt}_typ_tt_1p2_25_nldm.lib"
        } else {
            set lib_name "ics55_LLSC_${vt}_ss_rcworst_1p08_125_nldm.lib"
        }
        set lib_path [file join $technology_dir IP STD_cell ics55_LLSC_H7C_V1p10C100 "ics55_LLSC_${vt}" liberty $lib_name]
    }
    if {![file isfile $lib_path]} {
        error "Missing Liberty file: $lib_path; check technologies/ics55/technology"
    }
    lappend tech_cells $lib_path
}

foreach liberty_file $tech_cells {
    yosys read_liberty -lib $liberty_file
}

set tech_cell_args {}
foreach liberty_file $tech_cells {
    lappend tech_cell_args -liberty $liberty_file
}
set liberty_args $tech_cell_args

proc map_latches {} {
    global latch_map_file

    yosys techmap -map $latch_map_file
    yosys techmap
}
