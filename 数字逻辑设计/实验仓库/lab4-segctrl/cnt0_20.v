`timescale 1ns/1ps

module cnt0_20 #(
    parameter TICK_MAX = 10_000_000 - 1,
    parameter WIDTH    = 24
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       en,
    output reg  [3:0] tens,
    output reg  [3:0] units
);

    reg [WIDTH-1:0] div;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            div   <= 0;
            tens  <= 4'd0;
            units <= 4'd0;
        end else if (en) begin
            if (div == TICK_MAX) begin
                div <= 0;
                if (tens == 4'd2) begin
                    tens  <= 4'd0;
                    units <= 4'd0;
                end else if (units == 4'd9) begin
                    units <= 4'd0;
                    tens  <= tens + 1'b1;
                end else begin
                    units <= units + 1'b1;
                end
            end else begin
                div <= div + 1'b1;
            end
        end
    end

endmodule
