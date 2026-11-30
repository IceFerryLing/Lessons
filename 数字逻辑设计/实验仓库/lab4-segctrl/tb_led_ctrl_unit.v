`timescale 1ns/1ps

module tb_led_ctrl_unit();

    reg        clk = 1'b0;
    reg        rst = 1'b1;
    wire [7:0] led_en;
    wire [7:0] led_cx;
    wire [7:0] led_cx1;

    always #5 clk = ~clk;

    led_ctrl_unit #(
        .SCAN_MAX (9)
    ) u_dut (
        .clk     (clk),
        .rst     (rst),
        .display (32'h2531_1073),
        .led_en  (led_en),
        .led_cx  (led_cx),
        .led_cx1 (led_cx1)
    );

    initial begin
        #12 rst = 1'b0;
        #900;
        $finish;
    end

endmodule
