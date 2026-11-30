`timescale 1ns/1ps

module debounce #(
    parameter CNT_MAX = 2_000_000 - 1,
    parameter WIDTH   = 21
)(
    input  wire clk,
    input  wire rst,
    input  wire btn,
    output reg  btn_out
);

    reg [WIDTH-1:0] cnt;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            cnt     <= 0;
            btn_out <= 1'b0;
        end else if (btn == btn_out) begin
            cnt <= 0;
        end else if (cnt == CNT_MAX) begin
            cnt     <= 0;
            btn_out <= btn;
        end else begin
            cnt <= cnt + 1'b1;
        end
    end

endmodule
