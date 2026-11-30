`timescale 1ns/1ps

module testbench();

    reg        clk       = 1'b0;  
    reg        rst       = 1'b1;
    reg        freq_ctrl = 1'b0;
    reg        dir_ctrl  = 1'b0;
    reg        mode_sel  = 1'b0;
    wire [7:0] led;

    always #5 clk = ~clk;

    top #(
        .CNT_MAX_FAST(7),
        .CNT_MAX_SLOW(12),
        .WIDTH       (4)
    ) u_top(
        .clk      (clk),
        .rst      (rst),
        .freq_ctrl(freq_ctrl),
        .dir_ctrl (dir_ctrl),
        .mode_sel (mode_sel),
        .led      (led)
    );

    initial begin
        #12  rst = 1'b0;  // 复位释放
        #440 freq_ctrl = 1'b1;  // 频率切换
        #550 mode_sel = 1'b1;  // 模式切换
        #1000;                  // 结束仿真
        $finish;
    end

endmodule
