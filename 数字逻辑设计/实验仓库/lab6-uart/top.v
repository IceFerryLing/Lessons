`timescale 1ns/1ps

module top (
    input  wire       clk,
    input  wire       rst,
    input  wire       uart_rx,
    input  wire       btn_tx,
    output wire       uart_tx,
    output wire [7:0] led_en,
    output wire [7:0] led_cx,
    output wire [7:0] led_cx1
);

    wire        rx_valid;
    wire [7:0]  rx_data;

    wire        btn_deb;
    wire        btn_pos;

    wire        tx_valid;
    wire [7:0]  tx_data;
    wire        tx_busy;

    wire [23:0] rx_nibble;
    wire [5:0]  rx_blank;
    wire [3:0]  cnt_tens;
    wire [3:0]  cnt_units;

    wire [31:0] display;
    wire [7:0]  digit_blank;

    // 串口接收：din -> valid/data
    uart_recv u_uart_recv (
        .clk   (clk     ),
        .rst   (rst     ),
        .din   (uart_rx ),
        .valid (rx_valid),
        .data  (rx_data )
    );

    // S2 按键消抖
    debounce u_debounce_tx (
        .clk    (clk    ),
        .rst    (rst    ),
        .btn    (btn_tx ),
        .btn_out(btn_deb)
    );

    // 消抖后的按键取上升沿，按一次发送一次
    edge_detect u_edge_detect_tx (
        .clk     (clk    ),
        .rst     (rst    ),
        .signal  (btn_deb),
        .pos_edge(btn_pos)
    );

    // 字符串发送控制
    tx_ctrl u_tx_ctrl (
        .clk       (clk     ),
        .rst       (rst     ),
        .start     (btn_pos ),
        .busy      (tx_busy ),
        .valid     (tx_valid),
        .data      (tx_data )
    );

    // 串口发送
    uart_send u_uart_send (
        .clk   (clk     ),
        .rst   (rst     ),
        .valid (tx_valid),
        .data  (tx_data ),
        .dout  (uart_tx ),
        .busy  (tx_busy )
    );

    // 最近接收到的 6 个字符
    rx_char_buf u_rx_char_buf (
        .clk   (clk      ),
        .rst   (rst      ),
        .valid (rx_valid ),
        .data  (rx_data  ),
        .nibble(rx_nibble),
        .blank (rx_blank )
    );

    // 累计发送字符个数，两位十进制
    bcd_cnt2 u_bcd_cnt2_tx (
        .clk  (clk      ),
        .rst  (rst      ),
        .inc  (tx_valid ),
        .tens (cnt_tens ),
        .units(cnt_units)
    );

    // 数码管显示数据装配
    disp_assemble u_disp_assemble (
        .rx_nibble(rx_nibble ),
        .rx_blank (rx_blank  ),
        .cnt_tens (cnt_tens  ),
        .cnt_units(cnt_units ),
        .display  (display   ),
        .blank    (digit_blank)
    );

    // 8 位数码管动态扫描
    led_ctrl_unit u_led_ctrl_unit (
        .clk    (clk        ),
        .rst    (rst        ),
        .display(display    ),
        .blank  (digit_blank),
        .led_en (led_en     ),
        .led_cx (led_cx     ),
        .led_cx1(led_cx1    )
    );

endmodule
