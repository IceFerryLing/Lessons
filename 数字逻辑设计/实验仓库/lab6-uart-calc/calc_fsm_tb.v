`timescale 1ns/1ps

// calc_fsm 单元仿真：连续输入多组表达式，检查计算结果
module calc_fsm_tb;

    reg         clk;
    reg         rst;
    reg         in_valid;
    reg  [7:0]  in_data;
    wire        res_pulse;
    wire [13:0] result;

    integer     errs;
    integer     case_id;
    integer     res_cnt;
    integer     case_start_cnt;
    reg  [13:0] captured;
    reg  [13:0] got;

    calc_fsm u_calc_fsm (
        .clk      (clk      ),
        .rst      (rst      ),
        .in_valid (in_valid ),
        .in_data  (in_data  ),
        .res_pulse(res_pulse),
        .result   (result   )
    );

    always #5 clk = ~clk;

    // 捕获单周期结果脉冲（脉冲只维持一个时钟，不能用 @(posedge) 等）
    always @(posedge clk) begin
        if (res_pulse) begin
            captured <= result;
            res_cnt  <= res_cnt + 1;
        end
    end

    // 一个时钟周期的有效字符
    task send_char(input [7:0] c);
        begin
            @(negedge clk);
            in_data  = c;
            in_valid = 1'b1;
            @(negedge clk);
            in_valid = 1'b0;
        end
    endtask

    // 等待一次结果并检查
    task expect_res(input [13:0] want);
        integer wait_cnt;
        begin
            wait_cnt = 0;
            while ((res_cnt == case_start_cnt) && (wait_cnt < 1000)) begin
                @(posedge clk);
                wait_cnt = wait_cnt + 1;
            end
            #1;
            got = captured;
            if (res_cnt == case_start_cnt) begin
                errs = errs + 1;
                $display("FAIL: case %0d no result pulse", case_id);
            end else if (got !== want) begin
                errs = errs + 1;
                $display("FAIL: case %0d result = %0d, expect %0d", case_id, got, want);
            end else begin
                $display("  ok  : case %0d result = %0d", case_id, got);
            end
            #(50);
        end
    endtask

    initial begin
        #(2_000_000);
        $display("TIMEOUT: no res_pulse seen at case %0d", case_id);
        $finish;
    end

    initial begin
        clk            = 1'b0;
        rst            = 1'b1;
        in_valid       = 1'b0;
        in_data        = 8'h00;
        errs           = 0;
        case_id        = 0;
        res_cnt        = 0;
        captured       = 14'd0;
        case_start_cnt = 0;
        #(100) rst = 1'b0;
        #(50);

        // 12+3= -> 15
        case_id = 1;
        send_char(8'h31); send_char(8'h32); send_char(8'h2B); send_char(8'h33); send_char(8'h3D);
        expect_res(14'd15);

        // 36/12= -> 3
        case_id = 2;
        case_start_cnt = res_cnt;
        send_char(8'h33); send_char(8'h36); send_char(8'h2F); send_char(8'h31);
        send_char(8'h32); send_char(8'h3D);
        expect_res(14'd3);

        // 9*9= -> 81
        case_id = 3;
        case_start_cnt = res_cnt;
        send_char(8'h39); send_char(8'h2A); send_char(8'h39); send_char(8'h3D);
        expect_res(14'd81);

        // 99-99= -> 0
        case_id = 4;
        case_start_cnt = res_cnt;
        send_char(8'h39); send_char(8'h39); send_char(8'h2D); send_char(8'h39);
        send_char(8'h39); send_char(8'h3D);
        expect_res(14'd0);

        // 7+8= -> 15（连续处理，不按复位）
        case_id = 5;
        case_start_cnt = res_cnt;
        send_char(8'h37); send_char(8'h2B); send_char(8'h38); send_char(8'h3D);
        expect_res(14'd15);

        // 20*3= -> 60（连续处理）
        case_id = 6;
        case_start_cnt = res_cnt;
        send_char(8'h32); send_char(8'h30); send_char(8'h2A); send_char(8'h33); send_char(8'h3D);
        expect_res(14'd60);

        // 99*99= -> 9801
        case_id = 7;
        case_start_cnt = res_cnt;
        send_char(8'h39); send_char(8'h39); send_char(8'h2A); send_char(8'h39);
        send_char(8'h39); send_char(8'h3D);
        expect_res(14'd9801);

        // 95+5= -> 100
        case_id = 8;
        case_start_cnt = res_cnt;
        send_char(8'h39); send_char(8'h35); send_char(8'h2B); send_char(8'h35); send_char(8'h3D);
        expect_res(14'd100);

        // 0+0= -> 0
        case_id = 9;
        case_start_cnt = res_cnt;
        send_char(8'h30); send_char(8'h2B); send_char(8'h30); send_char(8'h3D);
        expect_res(14'd0);

        // 1*1= -> 1
        case_id = 10;
        case_start_cnt = res_cnt;
        send_char(8'h31); send_char(8'h2A); send_char(8'h31); send_char(8'h3D);
        expect_res(14'd1);

        // 99/9= -> 11
        case_id = 11;
        case_start_cnt = res_cnt;
        send_char(8'h39); send_char(8'h39); send_char(8'h2F); send_char(8'h39); send_char(8'h3D);
        expect_res(14'd11);

        // 95/5= -> 19
        case_id = 12;
        case_start_cnt = res_cnt;
        send_char(8'h39); send_char(8'h35); send_char(8'h2F); send_char(8'h35); send_char(8'h3D);
        expect_res(14'd19);

        // 9/2= -> 4
        case_id = 13;
        case_start_cnt = res_cnt;
        send_char(8'h39); send_char(8'h2F); send_char(8'h32); send_char(8'h3D);
        expect_res(14'd4);

        // 1/99= -> 0
        case_id = 14;
        case_start_cnt = res_cnt;
        send_char(8'h31); send_char(8'h2F); send_char(8'h39); send_char(8'h39); send_char(8'h3D);
        expect_res(14'd0);

        // 99/1= -> 99
        case_id = 15;
        case_start_cnt = res_cnt;
        send_char(8'h39); send_char(8'h39); send_char(8'h2F); send_char(8'h31); send_char(8'h3D);
        expect_res(14'd99);

        // 99+99= -> 198（超过 7 位，用来验证加法没有位宽截断）
        case_id = 16;
        case_start_cnt = res_cnt;
        send_char(8'h39); send_char(8'h39); send_char(8'h2B); send_char(8'h39);
        send_char(8'h39); send_char(8'h3D);
        expect_res(14'd198);

        if (errs == 0) $display("CALC FSM TEST PASSED");
        else           $display("CALC FSM TEST FAILED, %0d errors", errs);
        $finish;
    end

endmodule
