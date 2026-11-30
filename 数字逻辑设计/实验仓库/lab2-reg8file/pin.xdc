set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

# 系统时钟
set_property -dict {PACKAGE_PIN P17 IOSTANDARD LVCMOS33} [get_ports clk]
create_clock -period 10.000 -name sys_clk [get_ports clk]

# 异步复位/清零，按键开关 S1
set_property -dict {PACKAGE_PIN R17 IOSTANDARD LVCMOS33} [get_ports clr]

# 写使能 en ，拨码开关 SW7
set_property -dict {PACKAGE_PIN P5 IOSTANDARD LVCMOS33} [get_ports en]

# 写选择 wsel[2:0]，拨码开关 SW6,SW5,SW4
set_property -dict {PACKAGE_PIN P4 IOSTANDARD LVCMOS33} [get_ports {wsel[2]}]
set_property -dict {PACKAGE_PIN P3 IOSTANDARD LVCMOS33} [get_ports {wsel[1]}]
set_property -dict {PACKAGE_PIN P2 IOSTANDARD LVCMOS33} [get_ports {wsel[0]}]

# 读选择 rsel[2:0]，拨码开关 SW3,SW2,SW1
set_property -dict {PACKAGE_PIN R2 IOSTANDARD LVCMOS33} [get_ports {rsel[2]}]
set_property -dict {PACKAGE_PIN M4 IOSTANDARD LVCMOS33} [get_ports {rsel[1]}]
set_property -dict {PACKAGE_PIN N4 IOSTANDARD LVCMOS33} [get_ports {rsel[0]}]

# 输入数据 d[7:0]， 8位DIP开关（器件名SW8，位7~位0）
set_property -dict {PACKAGE_PIN U3 IOSTANDARD LVCMOS33} [get_ports {d[7]}]
set_property -dict {PACKAGE_PIN U2 IOSTANDARD LVCMOS33} [get_ports {d[6]}]
set_property -dict {PACKAGE_PIN V2 IOSTANDARD LVCMOS33} [get_ports {d[5]}]
set_property -dict {PACKAGE_PIN V5 IOSTANDARD LVCMOS33} [get_ports {d[4]}]
set_property -dict {PACKAGE_PIN V4 IOSTANDARD LVCMOS33} [get_ports {d[3]}]
set_property -dict {PACKAGE_PIN R3 IOSTANDARD LVCMOS33} [get_ports {d[2]}]
set_property -dict {PACKAGE_PIN T3 IOSTANDARD LVCMOS33} [get_ports {d[1]}]
set_property -dict {PACKAGE_PIN T5 IOSTANDARD LVCMOS33} [get_ports {d[0]}]

# 输出数据 q[7:0]，绿色LED LD2_7~LD2_0
set_property -dict {PACKAGE_PIN F6 IOSTANDARD LVCMOS33} [get_ports {q[7]}]
set_property -dict {PACKAGE_PIN G4 IOSTANDARD LVCMOS33} [get_ports {q[6]}]
set_property -dict {PACKAGE_PIN G3 IOSTANDARD LVCMOS33} [get_ports {q[5]}]
set_property -dict {PACKAGE_PIN J4 IOSTANDARD LVCMOS33} [get_ports {q[4]}]
set_property -dict {PACKAGE_PIN H4 IOSTANDARD LVCMOS33} [get_ports {q[3]}]
set_property -dict {PACKAGE_PIN J3 IOSTANDARD LVCMOS33} [get_ports {q[2]}]
set_property -dict {PACKAGE_PIN J2 IOSTANDARD LVCMOS33} [get_ports {q[1]}]
set_property -dict {PACKAGE_PIN K2 IOSTANDARD LVCMOS33} [get_ports {q[0]}]
