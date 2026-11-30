`timescale 1ns/1ps

module led_ctrl_unit #(
    parameter SCAN_MAX = 100_000 - 1
)(
    input  wire        clk    ,
    input  wire        rst    ,
    input  wire [31:0] display,
    input  wire [7:0]  blank  ,
    output reg  [7:0]  led_en ,
    output reg  [7:0]  led_cx ,
    output reg  [7:0]  led_cx1
);

    localparam CNT_W = $clog2(SCAN_MAX + 1);

    reg [CNT_W-1:0] scan_cnt;
    reg [2:0]       scan_idx;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            scan_cnt <= 0;
            scan_idx <= 3'd0;
        end else if (scan_cnt == SCAN_MAX) begin
            scan_cnt <= 0;
            scan_idx <= scan_idx + 1'b1;
        end else begin
            scan_cnt <= scan_cnt + 1'b1;
        end
    end

    wire       left  = scan_idx[2];
    wire [3:0] digit = display[scan_idx*4 +: 4];
    wire [7:0] seg   = blank[scan_idx] ? 8'h00 : seg_code(digit);

    function [7:0] seg_code(input [3:0] hex);  // 段选高电平有效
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
                4'hA:    seg_code = 8'hEE;
                4'hB:    seg_code = 8'h3E;
                4'hC:    seg_code = 8'h9C;
                4'hD:    seg_code = 8'h7A;
                4'hE:    seg_code = 8'h9E;
                default: seg_code = 8'h8E;
            endcase
        end
    endfunction

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            led_en  <= 8'h00;
            led_cx  <= 8'h00;
            led_cx1 <= 8'h00;
        end else begin
            led_en  <= 8'h01 << scan_idx;
            led_cx  <= left ? 8'h00 : seg;
            led_cx1 <= left ? seg  : 8'h00;
        end
    end

endmodule
