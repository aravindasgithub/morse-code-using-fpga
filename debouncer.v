// debouncer.v
// A simple debouncer module to filter out switch bounce.

`timescale 1ns / 1ps

module debouncer #(
    parameter CLK_FREQ = 12_000_000 // Clock frequency in Hz
) (
    input wire clk,
    input wire switch_in,    // Active-low input from switch
    output reg switch_out   // Debounced output
);

    // Debounce time of 20ms
    localparam DEBOUNCE_CYCLES = (CLK_FREQ / 1000) * 20;

    reg [23:0] counter = 0;
    reg last_switch_state = 1'b1;

    always @(posedge clk) begin
        // Check for state change
        if (switch_in !== last_switch_state) begin
            counter <= 0;
            last_switch_state <= switch_in;
        end else if (counter < DEBOUNCE_CYCLES) begin
            counter <= counter + 1;
        end else begin
            switch_out <= switch_in;
        end
    end

endmodule
