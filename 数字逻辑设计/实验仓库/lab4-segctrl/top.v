`timescale 1ns/1ps

module top #(
    parameter SCAN_MAX = 100_000 - 1,
    parameter DEB_MAX  = 2_000_000 - 1,
    parameter DEB_W    = 21,
    parameter TICK_MAX = 10_000_000 - 1,
    parameter TICK_W   = 24
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       sw_mode,
    input  wire       btn_cnt,
    input  wire       btn_run,
    output wire [7:0] led_en,
    output wire [7:0] led_cx,
    output wire [7:0] led_cx1
);

    wire s3_raw_pos;
    edge_detect u_edge_raw (
        .clk   (clk),
        .rst   (rst),
        .signal(btn_cnt),
        .pos_edge(s3_raw_pos)
    );

    wire s3_deb, s2_deb;
    debounce #(.CNT_MAX(DEB_MAX), .WIDTH(DEB_W)) u_deb_cnt (
        .clk(clk), .rst(rst), .btn(btn_cnt), .btn_out(s3_deb)
    );
    debounce #(.CNT_MAX(DEB_MAX), .WIDTH(DEB_W)) u_deb_run (
        .clk(clk), .rst(rst), .btn(btn_run), .btn_out(s2_deb)
    );

    wire s3_pos, s2_pos;
    edge_detect u_edge_cnt_deb (.clk(clk), .rst(rst), .signal(s3_deb), .pos_edge(s3_pos));
    edge_detect u_edge_run  (.clk(clk), .rst(rst), .signal(s2_deb), .pos_edge(s2_pos));

    wire [3:0] raw_tens, raw_units, deb_tens, deb_units;
    bcd_cnt2 u_cnt_raw (.clk(clk), .rst(rst), .inc(s3_raw_pos), .tens(raw_tens), .units(raw_units));
    bcd_cnt2 u_cnt_deb (.clk(clk), .rst(rst), .inc(s3_pos),     .tens(deb_tens), .units(deb_units));

    reg running;
    always @(posedge clk or posedge rst) begin
        if (rst)             running <= 1'b1;
        else if (s2_pos)     running <= ~running;
    end

    wire [3:0] c20_tens, c20_units;
    cnt0_20 #(.TICK_MAX(TICK_MAX), .WIDTH(TICK_W)) u_cnt20 (
        .clk(clk), .rst(rst), .en(running), .tens(c20_tens), .units(c20_units)
    );

    wire [31:0] disp_id   = 32'h2531_1073;
    wire [31:0] disp_lab4 = {4'd7, 4'd3, raw_tens, raw_units, deb_tens, deb_units, c20_tens, c20_units};

    led_ctrl_unit #(.SCAN_MAX(SCAN_MAX)) u_led_ctrl (
        .clk     (clk),
        .rst     (rst),
        .display (sw_mode ? disp_id : disp_lab4),
        .led_en  (led_en),
        .led_cx  (led_cx),
        .led_cx1 (led_cx1)
    );

endmodule
