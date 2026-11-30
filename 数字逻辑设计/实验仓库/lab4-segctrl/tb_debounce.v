`timescale 1ns/1ps

module tb_debounce();

    localparam DEB_MAX = 19;
    localparam DEB_W   = 5;

    reg        clk = 1'b0;
    reg        rst = 1'b1;
    reg        btn = 1'b0;
    wire       btn_deb;
    wire       pos;
    wire [3:0] tens;
    wire [3:0] units;

    always #5 clk = ~clk;

    debounce #(.CNT_MAX(DEB_MAX), .WIDTH(DEB_W)) u_deb (
        .clk(clk), .rst(rst), .btn(btn), .btn_out(btn_deb)
    );

    edge_detect u_edge (
        .clk(clk), .rst(rst), .signal(btn_deb), .pos_edge(pos)
    );

    bcd_cnt2 u_cnt (
        .clk(clk), .rst(rst), .inc(pos), .tens(tens), .units(units)
    );

    task press;
        begin
            btn = 1'b1; #20;  btn = 1'b0; #15;  btn = 1'b1; #10;  btn = 1'b0; #25;
            btn = 1'b1; #400;
            btn = 1'b0; #15;  btn = 1'b1; #10;  btn = 1'b0; #20;
            btn = 1'b0; #400;
        end
    endtask

    initial begin
        #12 rst = 1'b0;
        #50;
        press;
        press;
        #100;
        $finish;
    end

endmodule
