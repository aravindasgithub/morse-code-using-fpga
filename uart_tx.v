// uart_tx.v
// Simple UART transmitter module.

`timescale 1ns / 1ps

module uart_tx #(
    parameter CLK_FREQ = 12_000_000,
    parameter BAUD_RATE = 9600
) (
    input wire clk,
    input wire [7:0] data_in,
    input wire send_req,
    output reg tx_out = 1'b1
);

    localparam TX_CLK_FREQ = CLK_FREQ / BAUD_RATE;
    reg [15:0] tx_counter = 0;
    reg [3:0] bit_counter = 0;
    reg [7:0] tx_data = 0;
    reg tx_busy = 1'b0;

    always @(posedge clk) begin
        if (send_req && !tx_busy) begin
            tx_busy <= 1'b1;
            tx_data <= data_in;
            bit_counter <= 0;
            tx_counter <= 0;
            tx_out <= 1'b0; // Start bit
        end else if (tx_busy) begin
            tx_counter <= tx_counter + 1;
            if (tx_counter >= TX_CLK_FREQ) begin
                tx_counter <= 0;
                if (bit_counter < 8) begin
                    tx_out <= tx_data[bit_counter];
                    bit_counter <= bit_counter + 1;
                end else begin
                    tx_out <= 1'b1; // Stop bit
                    tx_busy <= 1'b0;
                end
            end
        end
    end
endmodule

