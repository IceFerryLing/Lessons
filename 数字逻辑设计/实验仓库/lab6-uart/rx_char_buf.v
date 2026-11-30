`timescale 1ns/1ps

module rx_char_buf (
    input  wire        clk   ,
    input  wire        rst   ,
    input  wire        valid ,
    input  wire [7:0]  data  ,
    output reg  [23:0] nibble,
    output wire [5:0]  blank
);

    reg [5:0] blank_r;

    function [4:0] char_decode(input [7:0] ch);
        begin
            if ((ch >= 8'h30) && (ch <= 8'h39)) begin
                char_decode = {1'b0, ch[3:0]};
            end else if ((ch >= 8'h41) && (ch <= 8'h46)) begin
                char_decode = {1'b0, ch[3:0] + 4'd9};
            end else if ((ch >= 8'h61) && (ch <= 8'h66)) begin
                char_decode = {1'b0, ch[3:0] + 4'd9};
            end else begin
                char_decode = {1'b1, 4'd0};
            end
        end
    endfunction

    wire [4:0] decoded = char_decode(data);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            nibble <= 24'd0;
        end else if (valid) begin
            nibble <= {nibble[19:0], decoded[3:0]};
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            blank_r <= 6'b111111;
        end else if (valid) begin
            blank_r <= {blank_r[4:0], decoded[4]};
        end
    end

    assign blank = blank_r;

endmodule
