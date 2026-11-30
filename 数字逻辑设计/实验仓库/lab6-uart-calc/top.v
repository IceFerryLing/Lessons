`timescale 1ns/1ps

// 实验6 附加题（2）简易计算器 顶层
//
// 功能：串口收到 "12+3=" 这类表达式，识别到 '=' 后计算，
//       结果从串口回发并显示在最右侧 4 位数码管；支持连续计算。
// 顶层不写功能逻辑，只做例化与连线。
module top (
    input  wire       clk    ,
    input  wire       rst    ,
    input  wire       uart_rx,
    output wire       uart_tx,
    output wire [7:0] led_en ,
    output wire [7:0] led_cx ,
    output wire [7:0] led_cx1
);

    // 接收
    wire        rx_valid;
    wire [7:0]  rx_data;

    // 解析与计算
    wire        res_pulse;
    wire [13:0] result;

    // 十进制转换结果
    wire [3:0]  d3;
    wire [3:0]  d2;
    wire [3:0]  d1;
    wire [3:0]  d0;

    // 回发
    wire        tx_valid;
    wire [7:0]  tx_data;
    wire        tx_busy;

    // 串口接收
    uart_recv u_uart_recv (
        .clk  (clk     ),
        .rst  (rst     ),
        .din  (uart_rx ),
        .valid(rx_valid),
        .data (rx_data )
    );

    // 表达式解析与计算
    calc_fsm u_calc_fsm (
        .clk      (clk      ),
        .rst      (rst      ),
        .in_valid (rx_valid ),
        .in_data  (rx_data  ),
        .res_pulse(res_pulse),
        .result   (result   )
    );

    // 结果转十进制
    bin2bcd u_bin2bcd (
        .bin(result),
        .d3 (d3    ),
        .d2 (d2    ),
        .d1 (d1    ),
        .d0 (d0    )
    );

    // 结果从串口回发
    calc_tx u_calc_tx (
        .clk  (clk      ),
        .rst  (rst      ),
        .start(res_pulse),
        .busy (tx_busy  ),
        .d3   (d3       ),
        .d2   (d2       ),
        .d1   (d1       ),
        .d0   (d0       ),
        .valid(tx_valid ),
        .data (tx_data  )
    );

    uart_send u_uart_send (
        .clk  (clk     ),
        .rst  (rst     ),
        .valid(tx_valid),
        .data (tx_data ),
        .dout (uart_tx ),
        .busy (tx_busy )
    );

    // 4 位数码管动态扫描
    led_ctrl_unit u_led_ctrl_unit (
        .clk    (clk    ),
        .rst    (rst    ),
        .d3     (d3     ),
        .d2     (d2     ),
        .d1     (d1     ),
        .d0     (d0     ),
        .led_en (led_en ),
        .led_cx (led_cx ),
        .led_cx1(led_cx1)
    );

endmodule
