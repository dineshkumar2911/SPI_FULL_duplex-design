module  spi_slave(
 input reset , sclk, cs_n, mosi , 
 input [7:0] tx_data,
 output  miso ,
output reg  rx_valid ,
 output reg [7:0] rx_data);

reg [7:0] rx_shift;
reg [2:0] rx_bit_count;
reg [2:0] tx_bit_count;

 assign miso = (cs_n || reset) ? 1'bz : tx_data[7 - tx_bit_count];


 always @(posedge sclk or posedge cs_n or posedge reset) begin 
    
       if(reset) begin 
           rx_shift  <= 0;
           rx_valid  <= 0;
           rx_bit_count <= 0;
           rx_data   <= 0;
       end 
        
          else if(cs_n) begin
           rx_shift  <= 0;
           rx_valid  <= 0;
           rx_bit_count <= 0;
 end 
   
         else  begin 
              rx_valid <= 0;
               rx_shift <= {rx_shift[6:0] , mosi};
         
          if (rx_bit_count == 3'd7) begin
               rx_data <= {rx_shift[6:0] , mosi};
                rx_valid <= 1'b1;
                rx_bit_count <= 0;
          end 
          else begin 
                rx_bit_count  <= rx_bit_count +1'b1;
           end 
       end 
end 
  

 always @(negedge sclk or posedge cs_n  or posedge reset) begin 
          if (reset || cs_n) begin 
              tx_bit_count <= 0 ;
           end 
           else begin 

             if(tx_bit_count < 3'd7)
                tx_bit_count <= tx_bit_count + 1'b1;
           end 
        end 
endmodule 
                 
