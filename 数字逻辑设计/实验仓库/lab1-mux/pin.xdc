# ========== 配置电压 ==========
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

# ========== input_a[3:0] -> SW3~SW0 ==========
set_property -dict {PACKAGE_PIN R1 IOSTANDARD LVCMOS33} [get_ports {input_a[0]}]
set_property -dict {PACKAGE_PIN N4 IOSTANDARD LVCMOS33} [get_ports {input_a[1]}]
set_property -dict {PACKAGE_PIN M4 IOSTANDARD LVCMOS33} [get_ports {input_a[2]}]
set_property -dict {PACKAGE_PIN R2 IOSTANDARD LVCMOS33} [get_ports {input_a[3]}]

# ========== input_b[3:0] -> SW7~SW4 ==========
set_property -dict {PACKAGE_PIN P2 IOSTANDARD LVCMOS33} [get_ports {input_b[0]}]
set_property -dict {PACKAGE_PIN P3 IOSTANDARD LVCMOS33} [get_ports {input_b[1]}]
set_property -dict {PACKAGE_PIN P4 IOSTANDARD LVCMOS33} [get_ports {input_b[2]}]
set_property -dict {PACKAGE_PIN P5 IOSTANDARD LVCMOS33} [get_ports {input_b[3]}]

# ========== en / mux_sel -> 8位DIP开关 ==========
# DIP开关 SW8 的 bit0 -> T5，作为 en
# DIP开关 SW8 的 bit1 -> T3，作为 mux_sel
set_property -dict {PACKAGE_PIN T5 IOSTANDARD LVCMOS33} [get_ports en]
set_property -dict {PACKAGE_PIN T3 IOSTANDARD LVCMOS33} [get_ports mux_sel]

# ========== output_c[3:0] -> LD2_3~LD2_0 ==========
# output_c[3] 为最高位，接 LD2_3；output_c[0] 为最低位，接 LD2_0
set_property -dict {PACKAGE_PIN H4 IOSTANDARD LVCMOS33} [get_ports {output_c[3]}]
set_property -dict {PACKAGE_PIN J3 IOSTANDARD LVCMOS33} [get_ports {output_c[2]}]
set_property -dict {PACKAGE_PIN J2 IOSTANDARD LVCMOS33} [get_ports {output_c[1]}]
set_property -dict {PACKAGE_PIN K2 IOSTANDARD LVCMOS33} [get_ports {output_c[0]}]