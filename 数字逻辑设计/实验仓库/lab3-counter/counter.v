// 实验3：带参数的计数器，给流水灯提供时间基准
module counter #(
    parameter CNT_MAX = 24'd199_999,  // 一轮的时钟周期数，500Hz 时为 0.002s
    parameter WIDTH   = 24            // cnt 的位宽
)(
    input  wire             clk,
    input  wire             rst,
    output reg  [WIDTH-1:0] cnt
);

    // 计到最后一个值即本轮结束，只在本模块内使用
    wire cnt_end;
    assign cnt_end = (cnt == CNT_MAX - 1);

    always @(posedge clk or posedge rst) begin
        if (rst)          cnt <= {WIDTH{1'b0}};
        else if (cnt_end) cnt <= {WIDTH{1'b0}};
        else              cnt <= cnt + 1'b1;
    end

endmodule
