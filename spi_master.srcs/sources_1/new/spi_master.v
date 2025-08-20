`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11.02.2025 22:43:29
// Design Name: 
// Module Name: spi_master
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: SPI Master with improved MISO handling and CS control.
//
// Dependencies: None
// 
// Revision:
// Revision 0.02 - Improved MISO handling and proper CS toggling
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module spi_master(
  input wire clk,
  input wire reset,
  input wire miso,            // Added MISO input for data reception
  input wire [15:0] data_in,  // 16-bit data to transmit
  output wire spi_cs,         // SPI Chip Select (Active Low)
  output wire spi_clk,        // SPI Clock
  output wire tx_data,        // SPI Master Out Slave In (MOSI)
  output [4:0] counter,       // Bit counter (0-16)
  output [15:0] data_out      // Shift register storing received data
);

  reg txdata;
  reg [15:0] tx_data_reg;     // Register to hold input data for transmission
  reg [15:0] shift_register;  // Shift register for received data
  reg [4:0] count;            // Bit counter
  reg cs;                     // Chip Select (Active Low)
  reg sclk;                   // SPI Clock
  reg [1:0] state;            // FSM State Register

  parameter IDLE  = 2'b00;
  parameter START = 2'b01;
  parameter CLOCK = 2'b10;

  always @ (posedge clk or posedge reset)
  begin
    if (reset) begin
      tx_data_reg   <= 16'b0;
      shift_register <= 16'b0;
      count         <= 5'd0;
      cs           <= 1'b1;  // CS inactive
      sclk         <= 1'b0;  // SPI clock low
      state        <= IDLE;  // Reset FSM state
    end else begin
      case(state)
        IDLE: begin
          sclk <= 1'b0;  
          cs <= 1'b1;  // Deactivate SPI
          state <= START;  
        end

        START: begin
          cs <= 1'b0;               // Activate SPI (CS Low)
          tx_data_reg <= data_in;   // Load data to transmit
          count <= 5'd0;            // Reset bit counter
          shift_register <= 16'b0;  // Reset shift register
          state <= CLOCK;           // Move to CLOCK state
        end

        CLOCK: begin
          sclk <= ~sclk;  // Toggle SPI Clock
          if (sclk == 1'b1) begin
            txdata <= tx_data_reg[0];  // Send LSB first
            tx_data_reg <= {1'b0, tx_data_reg[15:1]};  // Shift data register
            
            // Capture received data via MISO
            shift_register <= {miso, shift_register[15:1]};  

            count <= count + 1;  // Increment counter
            
            if (count == 16) begin
              cs <= 1'b1;  // Deactivate CS after 16 bits
              state <= IDLE;  // Return to IDLE state
            end else begin
              state <= CLOCK;
            end
          end
        end
        
        default: state <= IDLE;  
      endcase
    end
  end

  assign spi_cs = cs;  
  assign spi_clk = sclk;  
  assign tx_data = txdata;  
  assign counter = count;
  assign data_out = shift_register;  // Store received data correctly

endmodule
