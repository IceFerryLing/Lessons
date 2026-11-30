`timescale 1ns/1ps

module bcd_cnt2 (
    input  wire       clk,
    input  wire       rst,
    input  wire       inc,
    output reg  [3:0] tens,
    output reg  [3:0] units
);

    // 两位十进制计数
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            tens  <= 4'd0;
            units <= 4'd0;
        end else if (inc) begin
            if (units == 4'd9) begin
                units <= 4'd0;
                tens  <= (tens == 4'd9) ? 4'd0 : tens + 1'b1;
            end else begin
                units <= units + 1'b1;
            end
        end
    end

endmodule
