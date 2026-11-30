`timescale 1ns / 1ps

module reg8file (
    input  wire       clk,   
    input  wire       clr,  
    input  wire       en,    
    input  wire [7:0] d,   
    input  wire [2:0] wsel, 
    input  wire [2:0] rsel,  
    output reg  [7:0] q     
);

    reg [7:0] regfile [7:0];
    integer i;

    always @ (posedge clk or posedge clr) begin
        if (clr == 1'b1) begin
            for (i = 0; i < 8; i = i + 1)
                regfile[i] <= 8'h00;    
        end
        else if (en == 1'b1) begin
            regfile[wsel] <= d;         
        end
    end

    always @(*) begin
        q = regfile[rsel];
    end

endmodule
