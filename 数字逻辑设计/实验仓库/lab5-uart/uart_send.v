`timescale 1ns/1ps

module uart_send(
    input        clk,
    input        rst,
    input        valid,
    input [7:0]  data,
    output reg   dout
);

localparam IDLE  = 2'b00;
localparam START = 2'b01;
localparam DATA  = 2'b10;
localparam STOP  = 2'b11;

localparam CLK_FREQ = 100_000_000;
localparam BAUD     = 9600;
localparam BAUD_DIV = CLK_FREQ / BAUD;

reg [1:0]  curr_state;
reg [1:0]  next_state;
reg [13:0] baud_cnt;
reg [2:0]  bit_cnt;
reg [7:0]  tx_data;

wire bit_done = (baud_cnt == BAUD_DIV - 1);

always @(posedge clk or posedge rst) begin
    if (rst) curr_state <= IDLE;
    else     curr_state <= next_state;
end

always @(*) begin
    case (curr_state)
        IDLE :   next_state = valid ? START : IDLE;
        START:   next_state = bit_done ? DATA : START;
        DATA :   next_state = (bit_done && bit_cnt == 3'd7) ? STOP : DATA;
        STOP :   next_state = bit_done ? IDLE : STOP;
        default: next_state = IDLE;
    endcase
end

always @(posedge clk or posedge rst) begin
    if (rst) begin
        dout    <= 1'b1;
        tx_data <= 8'h00;
    end
    else begin
        case (curr_state)
            IDLE : begin
                dout <= 1'b1;
                if (valid) tx_data <= data;
            end
            START: dout <= 1'b0;
            DATA : dout <= tx_data[bit_cnt];
            STOP : dout <= 1'b1;
            default: dout <= 1'b1;
        endcase
    end
end

always @(posedge clk or posedge rst) begin
    if (rst)                       baud_cnt <= 14'd0;
    else if (curr_state == IDLE)   baud_cnt <= 14'd0;
    else if (bit_done)             baud_cnt <= 14'd0;
    else                           baud_cnt <= baud_cnt + 1'b1;
end

always @(posedge clk or posedge rst) begin
    if (rst)                        bit_cnt <= 3'd0;
    else if (curr_state != DATA)    bit_cnt <= 3'd0;
    else if (bit_done)              bit_cnt <= bit_cnt + 1'b1;
end

endmodule
