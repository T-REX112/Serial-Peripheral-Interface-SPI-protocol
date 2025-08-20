`timescale 1ns / 1ps

module tb_spi_master;

  // Testbench Signals
  reg clk;
  reg reset;
  reg miso;                // Declare MISO as a register
  reg [15:0] data_in;
  
  wire spi_cs;
  wire spi_clk;
  wire tx_data;
  wire [4:0] counter;
  wire [15:0] data_out;

  // Instantiate SPI Master DUT with ALL ports connected
  spi_master dut (
    .clk(clk),
    .reset(reset),
    .miso(miso),           // Connect MISO port (previously missing)
    .data_in(data_in),
    .spi_cs(spi_cs),
    .spi_clk(spi_clk),
    .tx_data(tx_data),
    .counter(counter),
    .data_out(data_out)
  );

  // Generate a 100 MHz clock
  always #5 clk = ~clk;

  initial begin
    // Initialize signals
    clk = 0;
    reset = 1;
    data_in = 0;
    miso = 0;

    // Apply Reset
    #10 reset = 0;

    // Provide test input
    #10 data_in = 16'hA569;

    // Simulate MISO Response
    fork
      begin
        repeat (16) begin
          @(negedge spi_clk);
          miso = $random & 1;  // Generate random MISO data
        end
      end
    join_none

    // Wait for SPI transmission to complete
    while (spi_cs != 1'b1) begin
      @(posedge clk);
    end

    // Validate Results
    #10;
    $display("MOSI Data Sent: %h", data_in);
    $display("MISO Data Received: %h", data_out);
    $display("Test %s", (data_out == 16'hA569) ? "PASSED" : "FAILED");

    // End Simulation
    #100 $finish;
  end

  // Generate waveform dump for debugging
  initial begin
    $dumpfile("spi_master.vcd");
    $dumpvars(0, tb_spi_master);
  end

endmodule