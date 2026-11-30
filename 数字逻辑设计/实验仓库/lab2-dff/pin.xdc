set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

# 板载100MHz系统时钟
set_property -dict {PACKAGE_PIN P17 IOSTANDARD LVCMOS33} [get_ports clk]
create_clock -period 10.000 -name sys_clk [get_ports clk]

# 异步复位/清零，按键开关 S1
set_property -dict {PACKAGE_PIN R17 IOSTANDARD LVCMOS33} [get_ports clr]

# 同步使能，拨码开关 SW7
set_property -dict {PACKAGE_PIN P5 IOSTANDARD LVCMOS33} [get_ports en]

# 数据输入，拨码开关 SW0
set_property -dict {PACKAGE_PIN R1 IOSTANDARD LVCMOS33} [get_ports d]

# 输出，绿色LED LD2_0
set_property -dict {PACKAGE_PIN K2 IOSTANDARD LVCMOS33} [get_ports q]
