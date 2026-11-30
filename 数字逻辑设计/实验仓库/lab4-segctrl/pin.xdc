# clk
set_property -dict { PACKAGE_PIN P17 IOSTANDARD LVCMOS33 } [get_ports clk]

# rst，S1 控制异步复位（按下为 1）
set_property -dict { PACKAGE_PIN R17 IOSTANDARD LVCMOS33 } [get_ports rst]

# sw_mode，SW0 控制模式（0：实验2.2；1：学号后8位）
set_property -dict { PACKAGE_PIN R1 IOSTANDARD LVCMOS33 } [get_ports sw_mode]

# btn_cnt，S3 按键计数
set_property -dict { PACKAGE_PIN V1 IOSTANDARD LVCMOS33 } [get_ports btn_cnt]

# btn_run，S2 控制 0~20 计数启停
set_property -dict { PACKAGE_PIN R15 IOSTANDARD LVCMOS33 } [get_ports btn_run]

# 位选，led_en[7] 接最左侧数码管
set_property -dict { PACKAGE_PIN G2 IOSTANDARD LVCMOS33 } [get_ports led_en[7]]
set_property -dict { PACKAGE_PIN C2 IOSTANDARD LVCMOS33 } [get_ports led_en[6]]
set_property -dict { PACKAGE_PIN C1 IOSTANDARD LVCMOS33 } [get_ports led_en[5]]
set_property -dict { PACKAGE_PIN H1 IOSTANDARD LVCMOS33 } [get_ports led_en[4]]
set_property -dict { PACKAGE_PIN G1 IOSTANDARD LVCMOS33 } [get_ports led_en[3]]
set_property -dict { PACKAGE_PIN F1 IOSTANDARD LVCMOS33 } [get_ports led_en[2]]
set_property -dict { PACKAGE_PIN E1 IOSTANDARD LVCMOS33 } [get_ports led_en[1]]
set_property -dict { PACKAGE_PIN G6 IOSTANDARD LVCMOS33 } [get_ports led_en[0]]

# 右侧 4 位段选，led_cx[7:0] = {CA,CB,...,DP}
set_property -dict { PACKAGE_PIN D4 IOSTANDARD LVCMOS33 } [get_ports led_cx[7]]
set_property -dict { PACKAGE_PIN E3 IOSTANDARD LVCMOS33 } [get_ports led_cx[6]]
set_property -dict { PACKAGE_PIN D3 IOSTANDARD LVCMOS33 } [get_ports led_cx[5]]
set_property -dict { PACKAGE_PIN F4 IOSTANDARD LVCMOS33 } [get_ports led_cx[4]]
set_property -dict { PACKAGE_PIN F3 IOSTANDARD LVCMOS33 } [get_ports led_cx[3]]
set_property -dict { PACKAGE_PIN E2 IOSTANDARD LVCMOS33 } [get_ports led_cx[2]]
set_property -dict { PACKAGE_PIN D2 IOSTANDARD LVCMOS33 } [get_ports led_cx[1]]
set_property -dict { PACKAGE_PIN H2 IOSTANDARD LVCMOS33 } [get_ports led_cx[0]]

# 左侧 4 位段选，led_cx1[7:0] = {CA,CB,...,DP}
set_property -dict { PACKAGE_PIN B4 IOSTANDARD LVCMOS33 } [get_ports led_cx1[7]]
set_property -dict { PACKAGE_PIN A4 IOSTANDARD LVCMOS33 } [get_ports led_cx1[6]]
set_property -dict { PACKAGE_PIN A3 IOSTANDARD LVCMOS33 } [get_ports led_cx1[5]]
set_property -dict { PACKAGE_PIN B1 IOSTANDARD LVCMOS33 } [get_ports led_cx1[4]]
set_property -dict { PACKAGE_PIN A1 IOSTANDARD LVCMOS33 } [get_ports led_cx1[3]]
set_property -dict { PACKAGE_PIN B3 IOSTANDARD LVCMOS33 } [get_ports led_cx1[2]]
set_property -dict { PACKAGE_PIN B2 IOSTANDARD LVCMOS33 } [get_ports led_cx1[1]]
set_property -dict { PACKAGE_PIN D5 IOSTANDARD LVCMOS33 } [get_ports led_cx1[0]]

# clk 设置
create_clock -period 10.000 -name clk [get_ports clk]

# EGO1 的配置 bank 是 3.3V，且 CFGBVS 跟随 VCCO。
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
