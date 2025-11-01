// morse_to_char.v
// Decodes a Morse code sequence into an ASCII character.
// MODIFIED: Uses morse_len to correctly decode characters of varying lengths.

`timescale 1ns / 1ps

module morse_to_char (
    input wire clk,
    input wire [4:0] morse_seq, // Morse sequence (1=dash, 0=dot)
    input wire [2:0] morse_len, // The actual length of the sequence
    output reg [7:0] decoded_char
);

    // This logic decodes the character based on its length and sequence.
    // A dot is represented by 0, a dash by 1.
    // The sequence is read from right to left (e.g., 'A' is dot-dash, so 2'b10)
    always @(*) begin
        case (morse_len)
            1: case (morse_seq[0])
                1'b0: decoded_char <= "E";
                1'b1: decoded_char <= "T";
                default: decoded_char <= "?";
            endcase
            2: case (morse_seq[1:0])
                2'b00: decoded_char <= "I";
                2'b10: decoded_char <= "A";
                2'b01: decoded_char <= "N";
                2'b11: decoded_char <= "M";
                default: decoded_char <= "?";
            endcase
            3: case (morse_seq[2:0])
                3'b000: decoded_char <= "S";
                3'b100: decoded_char <= "U";
                3'b010: decoded_char <= "R";
                3'b110: decoded_char <= "W";
                3'b001: decoded_char <= "D";
                3'b101: decoded_char <= "K";
                3'b011: decoded_char <= "G";
                3'b111: decoded_char <= "O";
                default: decoded_char <= "?";
            endcase
            4: case (morse_seq[3:0])
                4'b0000: decoded_char <= "H";
                4'b1000: decoded_char <= "V";
                4'b0100: decoded_char <= "F";
                4'b0010: decoded_char <= "L";
                4'b1100: decoded_char <= "P";
                4'b0110: decoded_char <= "J";
                4'b0001: decoded_char <= "B";
                4'b1001: decoded_char <= "X";
                4'b0101: decoded_char <= "C";
                4'b1011: decoded_char <= "Y";
                4'b0111: decoded_char <= "Z";
                4'b1101: decoded_char <= "Q";
                default: decoded_char <= "?";
            endcase
            5: case (morse_seq[4:0])
                5'b11111: decoded_char <= "0";
                5'b01111: decoded_char <= "1";
                5'b00111: decoded_char <= "2";
                5'b00011: decoded_char <= "3";
                5'b00001: decoded_char <= "4";
                5'b00000: decoded_char <= "5";
                5'b10000: decoded_char <= "6";
                5'b11000: decoded_char <= "7";
                5'b11100: decoded_char <= "8";
                5'b11110: decoded_char <= "9";
                default: decoded_char <= "?";
            endcase
            default: decoded_char <= " "; // No character or invalid length
        endcase
    end

endmodule