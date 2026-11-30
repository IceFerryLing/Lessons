`timescale 1ns/1ps

module disp_assemble (
    input  wire [23:0] rx_nibble,
    input  wire [5:0]  rx_blank,
    input  wire [3:0]  cnt_tens,
    input  wire [3:0]  cnt_units,
    output wire [31:0] display,
    output wire [7:0]  blank
);

    assign display = {
        rx_nibble[23:20],
        rx_nibble[19:16],
        rx_nibble[15:12],
        rx_nibble[11:8],
        rx_nibble[7:4],
        rx_nibble[3:0],
        cnt_tens,
        cnt_units
    };

    assign blank = {rx_blank[5:0], 2'b00};

endmodule
