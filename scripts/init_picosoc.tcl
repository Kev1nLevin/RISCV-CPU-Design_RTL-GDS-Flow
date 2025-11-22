# ==== Config ====
set PIN_LAYER        M3
set SPACING_LEFT     2.0
set SPACING_RIGHT    2.0
set SPACING_TOP      2.0
set SPACING_BOTTOM   2.0

# Helper: collect ports robustly (works for scalars or vectors)
proc add_ports_if_exist {dstVar patterns} {
  upvar 1 $dstVar L
  foreach pat $patterns {
    # try vector form first (name[*]); if none, try exact name
    set got [get_ports -quiet ${pat}[*]]
    if {[llength $got] == 0} {
      set got [get_ports -quiet $pat]
    }
    if {[llength $got]} {
      set L [concat $L $got]
    }
  }
}

# ==== Side groupings (by your spec) ====
# LEFT  : core / memory bus (mostly inputs)
set LEFT_LIST {}
add_ports_if_exist LEFT_LIST {
  clk resetn
  iomem_valid iomem_wstrb iomem_addr iomem_wdata
  irq_5 irq_6 irq_7
}

# RIGHT : memory bus outputs
set RIGHT_LIST {}
add_ports_if_exist RIGHT_LIST {
  iomem_ready iomem_rdata
}

# TOP   : QSPI flash (grouped together)
set TOP_LIST {}
add_ports_if_exist TOP_LIST {
  flash_csb flash_clk
  flash_io0_oe flash_io1_oe flash_io2_oe flash_io3_oe
  flash_io0_do flash_io1_do flash_io2_do flash_io3_do
  flash_io0_di flash_io1_di flash_io2_di flash_io3_di
}

# BOTTOM: UART
set BOTTOM_LIST {}
add_ports_if_exist BOTTOM_LIST { ser_rx ser_tx }

# ==== Place pins ====
proc place_side {side pins layer spacing} {
  if {[llength $pins]} {
    setPinAssignMode -pinEditInBatch true
    editPin -fixOverlap 1 -unit MICRON -spreadDirection clockwise \
            -side $side -layer $layer -spreadType center \
            -spacing $spacing -pin $pins
    setPinAssignMode -pinEditInBatch false
  }
}

place_side Left   $LEFT_LIST   $PIN_LAYER $SPACING_LEFT
place_side Right  $RIGHT_LIST  $PIN_LAYER $SPACING_RIGHT
place_side Top    $TOP_LIST    $PIN_LAYER $SPACING_TOP
place_side Bottom $BOTTOM_LIST $PIN_LAYER $SPACING_BOTTOM

# Snap pins to routing tracks and legalize
editPin -snap TRACK -pin *
legalizePin

