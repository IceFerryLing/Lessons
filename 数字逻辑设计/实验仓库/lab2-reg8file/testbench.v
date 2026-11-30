`timescale 1ns/1ps
module testbench ();

reg        clk;
reg        clr;
reg        en  ;
reg  [7:0] d   ;
reg  [2:0] wsel;
reg  [2:0] rsel;
wire [7:0] q   ;

initial begin
    clk  = 1'b0;
    clr  = 1'b1;
    en   = 1'b0;
    d    = 8'h00;
    wsel = 3'd0;
    rsel = 3'd0;

    #12 clr = 1'b0;                  // 12ns：撤销复位

    #10;                             // 22ns：写寄存器3 <- 8'hA5
    wsel = 3'd3; d = 8'hA5; en = 1'b1;
    #10 en = 1'b0;                   // 32ns：关写使能（30ns上升沿完成写入）

    #10;                             // 42ns：写寄存器5 <- 8'h3C
    wsel = 3'd5; d = 8'h3C; en = 1'b1;
    #10 en = 1'b0;                   // 52ns：关写使能（50ns上升沿完成写入）

    #10 rsel = 3'd3;                 // 62ns：读寄存器3，q异步变为8'hA5
    #20 rsel = 3'd5;                 // 82ns：读寄存器5，q异步变为8'h3C

    #20 clr = 1'b1;                  // 102ns：异步清零，q立即变为8'h00
    #10 clr = 1'b0;                  // 112ns：撤销清零

    #20 rsel = 3'd3;                 // 132ns：清零后读寄存器3，q为8'h00
    #20 rsel = 3'd5;                 // 152ns：清零后读寄存器5，q为8'h00

    #40 $finish;
end

always #5 clk = ~clk;                

reg8file u_reg8file(
    .clk(clk),
    .clr(clr),
    .en (en ),
    .d  (d  ),
    .wsel(wsel),
    .rsel(rsel),
    .q  (q  )
);

endmodule
