`timescale 1ns/1ps

module tx_ctrl #(
    parameter STR_LEN = 13
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       start,
    input  wire       busy,
    output reg        valid,
    output reg  [7:0] data
);

    localparam IDLE    = 2'b00;
    localparam LOAD    = 2'b01;
    localparam WAIT_HI = 2'b10;
    localparam WAIT_LO = 2'b11;

    // 待发送字符串："19+2025311073"，即 2 位实验组别 + '+' + 10 位个人学号
    localparam [3:0]  GROUP_TEN = 4'd1;
    localparam [3:0]  GROUP_UNI = 4'd9;
    localparam [7:0]  SEP       = "+";
    localparam [39:0] ID_BCD    = {4'd2, 4'd0, 4'd2, 4'd5, 4'd3, 4'd1, 4'd1, 4'd0, 4'd7, 4'd3};

    reg [1:0] curr_state;
    reg [1:0] next_state;
    reg [3:0] str_idx;

    function [7:0] str_char(input [3:0] idx);
        begin
            case (idx)
                4'd0 :   str_char = 8'h30 + {4'd0, GROUP_TEN};
                4'd1 :   str_char = 8'h30 + {4'd0, GROUP_UNI};
                4'd2 :   str_char = SEP;
                4'd3 :   str_char = 8'h30 + {4'd0, ID_BCD[39:36]};
                4'd4 :   str_char = 8'h30 + {4'd0, ID_BCD[35:32]};
                4'd5 :   str_char = 8'h30 + {4'd0, ID_BCD[31:28]};
                4'd6 :   str_char = 8'h30 + {4'd0, ID_BCD[27:24]};
                4'd7 :   str_char = 8'h30 + {4'd0, ID_BCD[23:20]};
                4'd8 :   str_char = 8'h30 + {4'd0, ID_BCD[19:16]};
                4'd9 :   str_char = 8'h30 + {4'd0, ID_BCD[15:12]};
                4'd10:   str_char = 8'h30 + {4'd0, ID_BCD[11:8]};
                4'd11:   str_char = 8'h30 + {4'd0, ID_BCD[7:4]};
                4'd12:   str_char = 8'h30 + {4'd0, ID_BCD[3:0]};
                default: str_char = 8'h30;
            endcase
        end
    endfunction

    // 第一段：状态寄存器
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            curr_state <= IDLE;
        end else begin
            curr_state <= next_state;
        end
    end

    // 第二段：次态组合逻辑
    // LOAD 在 uart_send 空闲时给出一个字符；WAIT_HI / WAIT_LO 等待发送模块
    // 先进入忙状态再退出，保证一个字符发送完整后才发下一个。
    always @(*) begin
        case (curr_state)
            IDLE   : next_state = start ? LOAD : IDLE;
            LOAD   : next_state = busy ? LOAD : WAIT_HI;
            WAIT_HI: next_state = busy ? WAIT_LO : WAIT_HI;
            WAIT_LO: next_state = busy ? WAIT_LO :
                                  ((str_idx == STR_LEN) ? IDLE : LOAD);
            default: next_state = IDLE;
        endcase
    end

    // 第三段：输出逻辑。valid 即"发出一个字符"的单周期脉冲，
    // 上层直接用它做发送计数，不需要再单独产生 sent_pulse。
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            valid <= 1'b0;
            data  <= 8'h00;
        end else begin
            valid <= (curr_state == LOAD) && !busy;
            if ((curr_state == LOAD) && !busy) begin
                data <= str_char(str_idx);
            end
        end
    end

    // 字符索引
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            str_idx <= 4'd0;
        end else if (curr_state == IDLE) begin
            str_idx <= 4'd0;
        end else if ((curr_state == LOAD) && !busy) begin
            str_idx <= str_idx + 1'b1;
        end
    end

endmodule
