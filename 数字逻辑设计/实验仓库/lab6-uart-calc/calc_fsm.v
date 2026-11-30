`timescale 1ns/1ps

// 表达式解析与计算（三段式状态机，三状态）
//
// 输入：串口收到的 ASCII 字符流，例如 "12+3="
// 输出：识别到 '=' 时给出一个时钟的 res_pulse，同时更新 result
//
// 支持两位以内的十进制操作数与 + - * / 四种运算。
// 边界情况按题目要求不做处理（减法为负、除数为 0 均不给特殊结果）。
// 四种运算都直接用 Verilog 算术运算符；组合算术需要多拍才能稳定，
// 因此 CALC 状态统一等 7 拍后再采样结果。
module calc_fsm (
    input  wire        clk      ,
    input  wire        rst      ,
    input  wire        in_valid ,
    input  wire [7:0]  in_data  ,
    output reg         res_pulse,
    output reg  [13:0] result
);

    // 状态定义：复位即处于 NUM1，因此不需要单独的 IDLE；
    // 结果输出与清场在 CALC 算完的那一拍完成，因此不需要单独的 DONE。
    localparam NUM1 = 2'd0;   // 接收第一个操作数（最多两位）
    localparam NUM2 = 2'd1;   // 接收第二个操作数（最多两位）
    localparam CALC = 2'd2;   // 计算并输出结果，统一等 7 拍

    // 运算符编码
    localparam OP_ADD = 2'd0;
    localparam OP_SUB = 2'd1;
    localparam OP_MUL = 2'd2;
    localparam OP_DIV = 2'd3;

    reg [1:0] curr_state;
    reg [1:0] next_state;

    reg [6:0] num1;      // 第一个操作数，0~99
    reg [6:0] num2;      // 第二个操作数，0~99
    reg [1:0] oper;      // 运算符编码
    reg [1:0] cnt1;      // 第一个操作数已收到的位数
    reg [1:0] cnt2;      // 第二个操作数已收到的位数

    // 字符判定
    function is_digit(input [7:0] ch);
        is_digit = (ch >= 8'h30) && (ch <= 8'h39);
    endfunction

    function is_oper(input [7:0] ch);
        is_oper = (ch == 8'h2B) || (ch == 8'h2D) || (ch == 8'h2A) || (ch == 8'h2F);
    endfunction

    wire take_digit = in_valid && is_digit(in_data);
    wire take_oper  = in_valid && is_oper(in_data);
    wire take_eq    = in_valid && (in_data == 8'h3D);      // '='

    // 十进制累加：num * 10 + 新数字。
    // cnt1/cnt2 限制最多两位，累加时 num 不超过 9，结果不超过 99，7 位足够。
    wire [6:0] num1_next = num1 * 7'd10 + {3'd0, in_data[3:0]};
    wire [6:0] num2_next = num2 * 7'd10 + {3'd0, in_data[3:0]};

    reg         calc_done;
    reg  [13:0] calc_value;
    reg  [2:0]  calc_wait;     // 计算等待计数

    // 四种运算统一在 CALC 状态等 7 拍，等组合算术结果稳定后再采样
    always @(*) begin
        if (curr_state != CALC) begin
            calc_done = 1'b0;
        end else begin
            calc_done = (calc_wait == 3'd6);
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            calc_wait <= 3'd0;
        end else if (curr_state != CALC) begin
            calc_wait <= 3'd0;
        end else if (calc_wait != 3'd6) begin
            calc_wait <= calc_wait + 1'b1;
        end
    end

    // 运算选择：四种运算直接使用 Verilog 算术运算符
    // 边界情况按题目要求不做处理（减法为负、除数为 0 均不给特殊结果）
    always @(*) begin
        if (oper == OP_ADD) begin
            calc_value = num1 + num2;
        end else if (oper == OP_SUB) begin
            calc_value = num1 - num2;
        end else if (oper == OP_MUL) begin
            calc_value = num1 * num2;
        end else begin
            calc_value = num1 / num2;
        end
    end

    // 第一段：状态寄存器
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            curr_state <= NUM1;
        end else begin
            curr_state <= next_state;
        end
    end

    // 第二段：次态组合逻辑
    // NUM1 收到运算符进入 NUM2；NUM2 收到 '=' 进入 CALC；
    // CALC 算完回到 NUM1，保证不需要复位即可连续计算。
    always @(*) begin
        case (curr_state)
            NUM1 :   next_state = take_oper ? NUM2 : NUM1;
            NUM2 :   next_state = take_eq   ? CALC : NUM2;
            CALC :   next_state = calc_done ? NUM1 : CALC;
            default: next_state = NUM1;
        endcase
    end

    // 第三段：输出逻辑，result 更新与 res_pulse 同拍，res_pulse 只维持一个时钟
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            res_pulse <= 1'b0;
            result    <= 14'd0;
        end else begin
            res_pulse <= calc_done;
            if (calc_done) begin
                result <= calc_value;
            end
        end
    end

    // 数据通路：第一个操作数（复位后即为 NUM1，收满两位后拒收第三位）
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            num1 <= 7'd0;
        end else if (calc_done) begin
            num1 <= 7'd0;
        end else if ((curr_state == NUM1) && take_digit && (cnt1 != 2'd2)) begin
            num1 <= num1_next;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            cnt1 <= 2'd0;
        end else if (calc_done) begin
            cnt1 <= 2'd0;
        end else if ((curr_state == NUM1) && take_digit && (cnt1 != 2'd2)) begin
            cnt1 <= cnt1 + 1'b1;
        end
    end

    // 数据通路：第二个操作数（计算阶段必须保持数值，所以算完才清）
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            num2 <= 7'd0;
        end else if (calc_done) begin
            num2 <= 7'd0;
        end else if ((curr_state == NUM2) && take_digit && (cnt2 != 2'd2)) begin
            num2 <= num2_next;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            cnt2 <= 2'd0;
        end else if (calc_done) begin
            cnt2 <= 2'd0;
        end else if ((curr_state == NUM2) && take_digit && (cnt2 != 2'd2)) begin
            cnt2 <= cnt2 + 1'b1;
        end
    end

    // 数据通路：运算符锁存
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            oper <= OP_ADD;
        end else if ((curr_state == NUM1) && take_oper) begin
            case (in_data)
                8'h2B :  oper <= OP_ADD;
                8'h2D :  oper <= OP_SUB;
                8'h2A :  oper <= OP_MUL;
                8'h2F :  oper <= OP_DIV;
                default: oper <= OP_ADD;
            endcase
        end
    end

endmodule
