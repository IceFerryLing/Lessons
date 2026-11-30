`timescale 1ns/1ps

module uart_send #(
    parameter CLK_FREQ = 100_000_000,
    parameter BAUD     = 9600
)(
    input  wire       clk  ,
    input  wire       rst  ,
    input  wire       valid,
    input  wire [7:0] data ,
    output reg        dout ,
    output wire       busy
);

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    localparam [13:0] BAUD_END = CLK_FREQ / BAUD - 1;

    reg [1:0]  curr_state;
    reg [1:0]  next_state;
    reg [13:0] baud_cnt;
    reg [2:0]  bit_cnt;
    reg [7:0]  tx_data;

    wire bit_done = (baud_cnt == BAUD_END);

    assign busy = (curr_state != IDLE);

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
            IDLE :   next_state = valid ? START : IDLE;
            START:   next_state = bit_done ? DATA : START;
            DATA :   next_state = (bit_done && (bit_cnt == 3'd7)) ? STOP : DATA;
            STOP :   next_state = bit_done ? IDLE : STOP;
            default: next_state = IDLE;
        endcase
    end

    // 第三段：输出逻辑，每位输出一个波特周期
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            dout <= 1'b1;
        end else begin
            case (curr_state)
                IDLE :   dout <= 1'b1;
                START:   dout <= 1'b0;
                DATA :   dout <= tx_data[bit_cnt];
                STOP :   dout <= 1'b1;
                default: dout <= 1'b1;
            endcase
        end
    end

    // 待发送数据锁存
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            tx_data <= 8'h00;
        end else if ((curr_state == IDLE) && valid) begin
            tx_data <= data;
        end
    end

    // 位内计数器
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            baud_cnt <= 14'd0;
        end else if (curr_state == IDLE) begin
            baud_cnt <= 14'd0;
        end else if (bit_done) begin
            baud_cnt <= 14'd0;
        end else begin
            baud_cnt <= baud_cnt + 1'b1;
        end
    end

    // 已发送的数据位数
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            bit_cnt <= 3'd0;
        end else if (curr_state != DATA) begin
            bit_cnt <= 3'd0;
        end else if (bit_done) begin
            bit_cnt <= bit_cnt + 1'b1;
        end
    end

endmodule
