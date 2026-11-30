`timescale 1ns/1ps

// 二进制结果转 4 位十进制数字（纯组合，固定 4 位、前导零照常显示）
//
// d3 千位、d2 百位、d1 十位、d0 个位。
module bin2bcd (
    input  wire [13:0] bin,
    output wire [3:0]  d3 ,
    output wire [3:0]  d2 ,
    output wire [3:0]  d1 ,
    output wire [3:0]  d0
);

    assign d3 = bin / 14'd1000;                     // 0~9
    assign d2 = (bin % 14'd1000) / 10'd100;         // 0~9
    assign d1 = (bin % 10'd100) / 7'd10;            // 0~9
    assign d0 = bin % 7'd10;                        // 0~9

endmodule
