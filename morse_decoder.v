// morse_decoder.v
// Top-level module for Morse code decoder.
`timescale 1ns / 1ps

module main (
    input wire clk,
    input wire dot_switch_in,
    input wire dash_switch_in,
    output wire tx_out,
    output wire led_rgb_red_n,
    output wire led_rgb_green_n,
    output wire led_rgb_blue_n
);

    // Internal signals
    wire dot_debounced;
    wire dash_debounced;
    wire [4:0] morse_seq;
    wire [2:0] morse_len;       // MODIFIED: Added wire for sequence length
    wire new_char_valid;
    wire [7:0] decoded_char;

    // Parameters for morse code timing (in clock cycles)
    parameter CLK_FREQ = 12_000_000;
    parameter DOT_TIME_MS = 100;
    parameter DASH_TIME_MS = 300;
    parameter ELEMENT_SPACE_MS = 100;
    parameter CHAR_SPACE_MS = 300;
    parameter WORD_SPACE_MS = 700;

    // Convert milliseconds to clock cycles
    localparam DOT_TIME_CYCLES = (CLK_FREQ / 1000) * DOT_TIME_MS;
    localparam DASH_TIME_CYCLES = (CLK_FREQ / 1000) * DASH_TIME_MS;
    localparam ELEMENT_SPACE_CYCLES = (CLK_FREQ / 1000) * ELEMENT_SPACE_MS;
    localparam CHAR_SPACE_CYCLES = (CLK_FREQ / 1000) * CHAR_SPACE_MS;
    localparam WORD_SPACE_CYCLES = (CLK_FREQ / 1000) * WORD_SPACE_MS;

    // Instantiate Debouncer modules
    debouncer #(.CLK_FREQ(CLK_FREQ)) dot_debouncer_inst (.clk(clk), .switch_in(dot_switch_in), .switch_out(dot_debounced));
    debouncer #(.CLK_FREQ(CLK_FREQ)) dash_debouncer_inst (.clk(clk), .switch_in(dash_switch_in), .switch_out(dash_debounced));

    // Instantiate Morse Timing module
    morse_timing #(
        .DOT_TIME_CYCLES(DOT_TIME_CYCLES),
        .DASH_TIME_CYCLES(DASH_TIME_CYCLES),
        .ELEMENT_SPACE_CYCLES(ELEMENT_SPACE_CYCLES),
        .CHAR_SPACE_CYCLES(CHAR_SPACE_CYCLES),
        .WORD_SPACE_CYCLES(WORD_SPACE_CYCLES)
    ) morse_timing_inst (
        .clk(clk),
        .dot_in(dot_debounced),
        .dash_in(dash_debounced),
        .morse_seq(morse_seq),
        .morse_len(morse_len),           // MODIFIED: Connect new output
        .new_char_valid(new_char_valid)
    );

    // Instantiate Morse to Character decoder
    morse_to_char morse_to_char_inst (
        .clk(clk),
        .morse_seq(morse_seq),
        .morse_len(morse_len),           // MODIFIED: Pass length to decoder
        .decoded_char(decoded_char)
    );

    // Instantiate a simple UART Transmitter
    uart_tx #(.CLK_FREQ(CLK_FREQ), .BAUD_RATE(9600)) uart_tx_inst (
        .clk(clk),
        .data_in(decoded_char),
        .send_req(new_char_valid),
        .tx_out(tx_out)
    );

    // RGB LED Control Logic
    assign led_rgb_red_n   = (dash_debounced == 1'b0 || dot_debounced == 1'b0) ? 1'b0 : 1'b1;
    assign led_rgb_green_n = 1'b1;
    assign led_rgb_blue_n  = (dash_debounced == 1'b0) ? 1'b1 : ((dot_debounced == 1'b0) ? 1'b0 : 1'b1);

endmodule