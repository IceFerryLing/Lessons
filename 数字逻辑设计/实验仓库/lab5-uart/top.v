`timescale 1ns/1ps

module top #(
    parameter GAP_CYC        = 25_000_000,
    parameter BIT_CYC        = 10416,
    parameter CHAR_IDLE_BITS = 4
)(
    input  wire clk,
    input  wire rst,
    output wire uart_tx
);

localparam STR_LEN  = 15;
localparam CHAR_CYC = BIT_CYC * (10 + CHAR_IDLE_BITS);

reg  [31:0] tick_cnt;
reg  [3:0]  str_idx;
reg         valid;
reg  [7:0]  data;

function [7:0] str_char;
    input [3:0] idx;
    begin
        case (idx)
            4'd0 : str_char = "h";
            4'd1 : str_char = "i";
            4'd2 : str_char = "t";
            4'd3 : str_char = "s";
            4'd4 : str_char = "z";
            4'd5 : str_char = "2";
            4'd6 : str_char = "0";
            4'd7 : str_char = "2";
            4'd8 : str_char = "5";
            4'd9 : str_char = "3";
            4'd10: str_char = "1";
            4'd11: str_char = "1";
            4'd12: str_char = "0";
            4'd13: str_char = "7";
            default: str_char = "3";
        endcase
    end
endfunction

wire [3:0]  next_idx = (str_idx == STR_LEN - 1) ? 4'd0 : str_idx + 1'b1;

wire [31:0] next_period = (str_idx == STR_LEN - 1) ? GAP_CYC[31:0] : CHAR_CYC[31:0];

reg [31:0] period_r;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        tick_cnt <= CHAR_CYC - 1;
        period_r <= CHAR_CYC[31:0];
        str_idx  <= 4'd0;
        valid    <= 1'b0;
        data     <= str_char(4'd0);
    end
    else begin
        valid <= 1'b0;
        if (tick_cnt >= period_r - 1) begin
            tick_cnt <= 32'd0;
            data     <= str_char(str_idx);
            period_r <= next_period;
            str_idx  <= next_idx;
            valid    <= 1'b1;
        end
        else begin
            tick_cnt <= tick_cnt + 1'b1;
        end
    end
end

uart_send u_uart_send (
    .clk   (clk),
    .rst   (rst),
    .valid (valid),
    .data  (data),
    .dout  (uart_tx)
);

endmodule
