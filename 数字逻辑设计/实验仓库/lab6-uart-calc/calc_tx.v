`timescale 1ns/1ps

// 结果回发：固定发送 4 位十进制数字（d3 → d0，前导零照常发送）
//
// start 来自 bin2bcd 的 dvalid（3 级流水走完的那一拍），
// 与 uart_send 之间用 busy 握手，保证一个字符发完再发下一个。
module calc_tx (
    input  wire       clk  ,
    input  wire       rst  ,
    input  wire       start,
    input  wire       busy ,
    input  wire [3:0] d3   ,
    input  wire [3:0] d2   ,
    input  wire [3:0] d1   ,
    input  wire [3:0] d0   ,
    output reg        valid,
    output reg  [7:0] data
);

    localparam IDLE    = 2'b00;
    localparam LOAD    = 2'b01;
    localparam WAIT_HI = 2'b10;
    localparam WAIT_LO = 2'b11;

    reg [1:0] curr_state;
    reg [1:0] next_state;
    reg [1:0] digit_idx;   // 0→d3, 1→d2, 2→d1, 3→d0
    reg       more;        // 本次发出后是否还有下一位

    wire [3:0] cur_digit = (digit_idx == 2'd0) ? d3 :
                        (digit_idx == 2'd1) ? d2 :
                        (digit_idx == 2'd2) ? d1 : d0;

    // 第一段：状态寄存器
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            curr_state <= IDLE;
        end else begin
            curr_state <= next_state;
        end
    end

    // 第二段：次态组合逻辑
    // WAIT_HI 与 WAIT_LO 不可合并：发出 valid 的那一拍 busy 仍为 0，
    // 必须先看到 busy 变高，再等它变低，否则会误判成"已发完"。
    always @(*) begin
        case (curr_state)
            IDLE   : next_state = start ? LOAD : IDLE;
            LOAD   : next_state = busy ? LOAD : WAIT_HI;
            WAIT_HI: next_state = busy ? WAIT_LO : WAIT_HI;
            WAIT_LO: next_state = busy ? WAIT_LO : (more ? LOAD : IDLE);
            default: next_state = IDLE;
        endcase
    end

    // 第三段：输出逻辑，一个字符对应一个 valid 周期
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            valid <= 1'b0;
            data  <= 8'h00;
        end else begin
            valid <= (curr_state == LOAD) && !busy;
            if ((curr_state == LOAD) && !busy) begin
                data <= 8'h30 + {4'd0, cur_digit};   // 数字转 ASCII
            end
        end
    end

    // 数据通路：位下标
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            digit_idx <= 2'd0;
        end else if ((curr_state == IDLE) && start) begin
            digit_idx <= 2'd0;
        end else if ((curr_state == LOAD) && !busy) begin
            digit_idx <= digit_idx + 1'b1;
        end
    end

    // 数据通路：是否还有下一位
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            more <= 1'b0;
        end else if ((curr_state == LOAD) && !busy) begin
            more <= (digit_idx != 2'd3);
        end
    end

endmodule
