// morse_timing.v
// Handles the timing for Morse code input.
// Distinguishes between dots, dashes, and spaces.
`timescale 1ns / 1ps

module morse_timing #(
    parameter DOT_TIME_CYCLES = 120000,
    parameter DASH_TIME_CYCLES = 360000,
    parameter ELEMENT_SPACE_CYCLES = 120000,
    parameter CHAR_SPACE_CYCLES = 360000,
    parameter WORD_SPACE_CYCLES = 840000
) (
    input wire clk,
    input wire dot_in,          // Debounced dot switch input (active low)
    input wire dash_in,         // Debounced dash switch input (active low)
    output reg [4:0] morse_seq, // Output Morse sequence (max 5 elements)
    output reg [2:0] morse_len,
    output reg new_char_valid   // Pulse to indicate a new character is ready
);

    localparam IDLE = 0,
               DOT_TIMING = 1,
               DASH_TIMING = 2,
               ELEMENT_SPACE_TIMING = 3;

    reg [2:0] state = IDLE;
    reg [31:0] timer = 0;
    reg morse_in_progress = 1'b0;
    reg [2:0] morse_seq_counter = 0;

    always @(posedge clk) begin
        new_char_valid <= 1'b0;

        case (state)
            IDLE: begin
                if (dot_in == 1'b0) begin
                    state <= DOT_TIMING;
                    timer <= 0;
                    if (!morse_in_progress) begin
                        morse_seq_counter <= 0;
                    end
                    morse_in_progress <= 1'b1;
                end else if (dash_in == 1'b0) begin
                    state <= DASH_TIMING;
                    timer <= 0;
                    if (!morse_in_progress) begin
                        morse_seq_counter <= 0;
                    end
                    morse_in_progress <= 1'b1;
                end else if (morse_in_progress) begin
                    timer <= timer + 1;
                    if (timer >= CHAR_SPACE_CYCLES) begin
                        if (morse_seq_counter > 0) begin
                            new_char_valid <= 1'b1;
                            morse_len <= morse_seq_counter;
                        end
                        morse_in_progress <= 1'b0;
                        state <= IDLE;
                    end
                end
            end

            // MODIFIED: Simplified the state to just register the release of the button
            DOT_TIMING: begin
                if (dot_in == 1'b1) begin // Dot button released
                    if (morse_seq_counter < 5) begin
                        morse_seq[morse_seq_counter] <= 1'b0;
                        morse_seq_counter <= morse_seq_counter + 1;
                        state <= ELEMENT_SPACE_TIMING;
                        timer <= 0;
                    end else begin // Sequence full, go idle
                        state <= IDLE;
                        morse_in_progress <= 1'b0;
                    end
                end
            end

            // MODIFIED: Simplified the state to just register the release of the button
            DASH_TIMING: begin
                if (dash_in == 1'b1) begin // Dash button released
                    if (morse_seq_counter < 5) begin
                        morse_seq[morse_seq_counter] <= 1'b1;
                        morse_seq_counter <= morse_seq_counter + 1;
                        state <= ELEMENT_SPACE_TIMING;
                        timer <= 0;
                    end else begin // Sequence full, go idle
                        state <= IDLE;
                        morse_in_progress <= 1'b0;
                    end
                end
            end

            ELEMENT_SPACE_TIMING: begin
                if (dot_in == 1'b0) begin
                    state <= DOT_TIMING;
                    timer <= 0;
                end else if (dash_in == 1'b0) begin
                    state <= DASH_TIMING;
                    timer <= 0;
                end else begin
                    timer <= timer + 1;
                    if (timer >= ELEMENT_SPACE_CYCLES) begin
                        state <= IDLE; // Return to IDLE to time char/word space
                    end
                end
            end
        endcase
    end
endmodule