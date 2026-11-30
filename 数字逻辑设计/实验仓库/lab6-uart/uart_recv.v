`timescale 1ns/1ps

module uart_recv #(
    parameter CLK_FREQ = 100_000_000,
    parameter BAUD     = 9600
)(
    input  wire       clk  ,
    input  wire       rst  ,
    input  wire       din  ,
    output reg        valid,
    output reg  [7:0] data
);

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    localparam [13:0] BAUD_END = CLK_FREQ / BAUD - 1;
    localparam [13:0] HALF_END = CLK_FREQ / BAUD / 2 - 1;

    reg [1:0]  curr_state;
    reg [1:0]  next_state;
    reg [13:0] baud_cnt;
    reg [2:0]  bit_cnt;
    reg [7:0]  shift_reg;

    wire cnt_half = (baud_cnt == HALF_END);
    wire cnt_end  = (baud_cnt == BAUD_END);

    // 第一段：状态寄存器
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            curr_state <= IDLE;
        end else begin
            curr_state <= next_state;
        end
    end

    // 第二段：次态组合逻辑
    always @(*) begin
        case (curr_state)
            IDLE :   next_state = (din == 1'b0) ? START : IDLE;
            START:   if (cnt_half && din) begin
                        next_state = IDLE;          // 起始位中点仍为高 → 毛刺
                    end else if (cnt_end) begin
                        next_state = DATA;          // 起始位结束
                    end else begin
                        next_state = START;
                    end
            DATA :   next_state = (cnt_end && (bit_cnt == 3'd7)) ? STOP : DATA;
            STOP :   next_state = cnt_end ? IDLE : STOP;
            default: next_state = IDLE;
        endcase
    end

    // 第三段：输出逻辑
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            valid <= 1'b0;
            data  <= 8'h00;
        end else begin
            valid <= (curr_state == STOP) && cnt_half;
            if ((curr_state == STOP) && cnt_half) begin
                data <= shift_reg;
            end
        end
    end

    // 位内计数器
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            baud_cnt <= 14'd0;
        end else if (curr_state == IDLE) begin
            baud_cnt <= 14'd0;
        end else if (cnt_end) begin
            baud_cnt <= 14'd0;
        end else begin
            baud_cnt <= baud_cnt + 1'b1;
        end
    end

    // 已接收的数据位数
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            bit_cnt <= 3'd0;
        end else if (curr_state != DATA) begin
            bit_cnt <= 3'd0;
        end else if (cnt_end) begin
            bit_cnt <= bit_cnt + 1'b1;
        end
    end

    // 数据移位寄存器
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            shift_reg <= 8'h00;
        end else if ((curr_state == DATA) && cnt_half) begin
            shift_reg <= {din, shift_reg[7:1]};
        end
    end

endmodule
