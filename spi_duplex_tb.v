`timescale 1ns/1ps

module spi_duplex_tb;
 reg clk ;
 reg reset ;
 reg start ;
 reg [7:0] master_tx_data;
 reg [7:0] slave_tx_data;
 wire sclk;
 wire mosi;
 wire miso;
 wire cs_n;
 wire [7:0] master_rx_data;
 wire [7:0] slave_rx_data;
 wire master_busy;
 wire master_done;
 wire slave_rx_valid;


spi_master #(
   .clk_freq(50000000),
   .spi_freq(5000000)
)   master_inst (
   .clk(clk),
   .reset(reset),
   .start(start),
   .tx_data(master_tx_data),
   .rx_data(master_rx_data),
   .sclk(sclk),
   .mosi(mosi),
   .miso(miso),
   .cs_n(cs_n),
   .busy(master_busy),
   .done(master_done)
);

spi_slave slave_inst (
  .reset(reset),
  .sclk(sclk),
  .mosi(mosi),
  .miso(miso),
  .tx_data(slave_tx_data),
  .rx_valid(slave_rx_valid),
  .rx_data(slave_rx_data),
  .cs_n(cs_n)
);

initial begin 
    clk = 0;
end 
always #10 clk = ~clk;



initial begin 
  reset = 1 ;
  start = 0 ;
     master_tx_data =  8'b10110010;
      slave_tx_data  = 8'b01010101;

  $dumpfile("spi_duplex.vcd");
  $dumpvars(0, spi_duplex_tb);
     repeat (5) @(posedge clk);

  @(negedge clk);
     reset = 0;
  @(negedge clk);
     start = 1;
   @(negedge clk);
     start = 0;
  wait(master_done == 1'b1);
    #1;
 
 $display("--------------------------------");
        $display("       SPI FULL DUPLEX TEST");
        $display("--------------------------------");

        $display("Master transmitted = %b", master_tx_data);
        $display("Slave received     = %b", slave_rx_data);

        $display("Slave transmitted  = %b", slave_tx_data);
        $display("Master received    = %b", master_rx_data);

        // Check Master reception
        if (master_rx_data === slave_tx_data)
            $display("MASTER RECEIVE: PASS");
        else
            $display("MASTER RECEIVE: FAIL");

        // Check Slave reception
        if (slave_rx_data === master_tx_data)
            $display("SLAVE RECEIVE: PASS");
        else
            $display("SLAVE RECEIVE: FAIL");

        $display("--------------------------------");

        #20;
        $finish;

    end

endmodule
