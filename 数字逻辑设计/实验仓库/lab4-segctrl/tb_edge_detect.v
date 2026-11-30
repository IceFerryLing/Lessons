`timescale 1ns/1ps

module tb_edge_detect();

    reg  clk = 1'b0;
    reg  rst = 1'b1;
    reg  signal_in = 1'b0;
    wire pos_edge;

    always #5 clk = ~clk;

    edge_detect u_dut (
        .clk      (clk),
        .rst      (rst),
        .signal   (signal_in),
        .pos_edge (pos_edge)
    );

    initial begin
        #12  rst = 1'b0;
        #20  signal_in = 1'b1;
        #50  signal_in = 1'b0;
        #40  signal_in = 1'b1;
        #30  signal_in = 1'b0;
        #40  $finish;
    end

endmodule
