set_property -dict { PACKAGE_PIN P17 IOSTANDARD LVCMOS33 } [get_ports clk]

set_property -dict { PACKAGE_PIN R17 IOSTANDARD LVCMOS33 } [get_ports rst]

set_property -dict { PACKAGE_PIN T4 IOSTANDARD LVCMOS33 } [get_ports uart_tx]

create_clock -period 10.000 -name clk [get_ports clk]

set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
