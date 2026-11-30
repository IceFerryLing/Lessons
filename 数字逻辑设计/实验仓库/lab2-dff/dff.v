`timescale 1ns / 1ps

module dff (
    input  wire clk,   
    input  wire clr,   
    input  wire en ,   
    input  wire d  ,  
    output reg  q      
);

    always @(posedge clk or posedge clr) begin
        if (clr == 1'b1)
            q <= 1'b0;      
        else if (en == 1'b1)
            q <= d;        
    end

endmodule
