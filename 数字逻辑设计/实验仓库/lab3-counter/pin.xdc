# clk
set_property -dict { PACKAGE_PIN P17 IOSTANDARD LVCMOS33 } [get_ports clk]

# rst，S1控制异步复位
set_property -dict { PACKAGE_PIN R17 IOSTANDARD LVCMOS33 } [get_ports rst]

# freq_ctrl，SW0控制间隔选择（0，500Hz；1，10Hz）
set_property -dict { PACKAGE_PIN R1 IOSTANDARD LVCMOS33 } [get_ports freq_ctrl]

# dir_ctrl，SW1控制方向选择
set_property -dict { PACKAGE_PIN N4 IOSTANDARD LVCMOS33 } [get_ports dir_ctrl]

# mode_sel，SW7控制模式选择（0，1个灯；1，2个灯）
set_property -dict { PACKAGE_PIN P5 IOSTANDARD LVCMOS33 } [get_ports mode_sel]

# led，控制流水灯
set_property -dict { PACKAGE_PIN K2 IOSTANDARD LVCMOS33 } [get_ports led[0]]
set_property -dict { PACKAGE_PIN J2 IOSTANDARD LVCMOS33 } [get_ports led[1]]
set_property -dict { PACKAGE_PIN J3 IOSTANDARD LVCMOS33 } [get_ports led[2]]
set_property -dict { PACKAGE_PIN H4 IOSTANDARD LVCMOS33 } [get_ports led[3]]
set_property -dict { PACKAGE_PIN J4 IOSTANDARD LVCMOS33 } [get_ports led[4]]
set_property -dict { PACKAGE_PIN G3 IOSTANDARD LVCMOS33 } [get_ports led[5]]
set_property -dict { PACKAGE_PIN G4 IOSTANDARD LVCMOS33 } [get_ports led[6]]
set_property -dict { PACKAGE_PIN F6 IOSTANDARD LVCMOS33 } [get_ports led[7]]

# clk设置
create_clock -period 10.000 -name clk [get_ports clk]

# EGO1的配置bank是3.3V，且CFGBVS跟随VCCO。
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
