`timescale 1ns/1ps

// 4 位数码管动态扫描（只用最右侧 4 位，左侧 4 位不驱动）
//
// 输入是 4 个十进制数字，直接决定显示内容；没有灭位概念，
// 因为结果固定 4 位显示（例如 0015 就显示 0 0 1 5）。
module led_ctrl_unit #(
    parameter SCAN_MAX = 100_000 - 1
)(
    input  wire        clk    ,
    input  wire        rst    ,
    input  wire [3:0]  d3     ,
    input  wire [3:0]  d2     ,
    input  wire [3:0]  d1     ,
    input  wire [3:0]  d0     ,
    output reg  [7:0]  led_en ,
    output reg  [7:0]  led_cx ,
    output reg  [7:0]  led_cx1
);

    localparam CNT_W = $clog2(SCAN_MAX + 1);

    reg [CNT_W-1:0] scan_cnt;
    reg [1:0]       scan_idx;

    // 扫描分频：每 SCAN_MAX+1 个时钟换一位
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            scan_cnt <= 0;
            scan_idx <= 2'd0;
        end else if (scan_cnt == SCAN_MAX) begin
            scan_cnt <= 0;
            scan_idx <= scan_idx + 1'b1;
        end else begin
            scan_cnt <= scan_cnt + 1'b1;
        end
    end

    wire [3:0] cur_digit = (scan_idx == 2'd3) ? d3 :
                           (scan_idx == 2'd2) ? d2 :
                           (scan_idx == 2'd1) ? d1 : d0;

    function [7:0] seg_code(input [3:0] hex);   // 段选高电平有效
        begin
            case (hex)
                4'h0:    seg_code = 8'hFC;
                4'h1:    seg_code = 8'h60;
                4'h2:    seg_code = 8'hDA;
                4'h3:    seg_code = 8'hF2;
                4'h4:    seg_code = 8'h66;
                4'h5:    seg_code = 8'hB6;
                4'h6:    seg_code = 8'hBE;
                4'h7:    seg_code = 8'hE0;
                4'h8:    seg_code = 8'hFE;
                4'h9:    seg_code = 8'hF6;
                default: seg_code = 8'h00;
            endcase
        end
    endfunction

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            led_en  <= 8'h00;
            led_cx  <= 8'h00;
            led_cx1 <= 8'h00;
        end else begin
            led_en  <= 8'h01 << scan_idx;    // 只用到低 4 位：最右 4 个数码管
            led_cx  <= seg_code(cur_digit);
            led_cx1 <= 8'h00;                // 左 4 位不用
        end
    end

endmodule
