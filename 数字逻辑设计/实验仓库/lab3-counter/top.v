module top #(
    parameter CNT_MAX_FAST = 24'd199_999,    // 100MHz / 500Hz - 1
    parameter CNT_MAX_SLOW = 24'd9_999_999,  // 100MHz / 10Hz  - 1
    parameter WIDTH        = 24
)(
    input  wire       clk,  
    input  wire       rst,  
    input  wire       freq_ctrl,  
    input  wire       dir_ctrl,   
    input  wire       mode_sel,   
    output reg  [7:0] led
);

    wire [WIDTH-1:0] cnt_fast;
    wire [WIDTH-1:0] cnt_slow;

    counter #(
        .CNT_MAX (CNT_MAX_FAST),
        .WIDTH (WIDTH)
    ) u_counter_0(
        .clk (clk),
        .rst (rst),
        .cnt (cnt_fast)
    );

    counter #(
        .CNT_MAX (CNT_MAX_SLOW),
        .WIDTH (WIDTH)
    ) u_counter_1(
        .clk (clk),
        .rst (rst),
        .cnt (cnt_slow)
    );

    wire tick_fast;
    wire tick_slow;
    assign tick_fast = (cnt_fast == CNT_MAX_FAST - 1);
    assign tick_slow = (cnt_slow == CNT_MAX_SLOW - 1);

    wire tick;
    assign tick = freq_ctrl ? tick_slow : tick_fast;

    reg mode_last;

    always @(posedge clk or posedge rst) begin
        if (rst) 
            mode_last <= 1'b0;
        else
            mode_last <= mode_sel;
    end

    always @(posedge clk or posedge rst) begin
        if (rst)
            led <= 8'h01;
        else if (mode_sel != mode_last)
            led <= mode_sel ? 8'b0000_0011 : 8'b0000_0001;
        else if (tick)
            led <= dir_ctrl ? {led[6:0], led[7]}     // 左移，最高位绕回最低位
                            : {led[0],   led[7:1]};  // 右移，最低位绕回最高位
    end

endmodule
