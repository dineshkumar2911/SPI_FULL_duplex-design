//======================================================
// SPI MODE 0 CONFIGURATION
//======================================================
// CPOL = 0 : SCLK idle state is LOW
// CPHA = 0 : Data is sampled on the FIRST clock edge
//
// SCLK EDGE       | MASTER                  | SLAVE
//-----------------|-------------------------|------------------------
// Rising edge     | Samples MISO            | Samples MOSI
// Falling edge    | Changes next MOSI bit   | Changes next MISO bit
//
//======================================================
// SPI DATA FORMAT
//======================================================
// 1. Data transfer is MSB FIRST.
// 2. Master generates SCLK.
// 3. CS_N = 0 selects the Slave.
// 4. CS_N = 1 deselects the Slave.
// 5. One bit is transferred in each SCLK cycle.
// 6. Both Master and Slave transmit and receive
//    simultaneously (FULL DUPLEX).
//======================================================

module spi_master #(
    parameter clk_freq = 50000000,
    parameter spi_freq = 5000000
)(
    input  clk,
    input  reset,
    input  start,
    input   [7:0] tx_data,
    input   miso,

    output reg  sclk,
    output reg  mosi,
    output reg  cs_n,

    output reg  [7:0] rx_data,
    output reg  busy,
    output reg  done
);

    // Number of system-clock cycles per sclk half-period
    localparam half_divider = clk_freq / (2 * spi_freq);


    reg [31:0] divider_count;
    reg [7:0] tx_shift;
    reg [7:0] rx_shift;
    reg [3:0] bit_count;
    reg       last_bit_seen;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            divider_count <= 0;
            tx_shift      <= 0;
            rx_shift      <= 0;
            bit_count     <= 0;
            last_bit_seen <= 0;

            sclk          <= 0;
            mosi          <= 0;
            cs_n          <= 1;

            rx_data       <= 0;
            busy          <= 0;
            done          <= 0;
        end

        else begin
             done <= 0;

            if (!busy && start) begin

                tx_shift      <= tx_data;
                rx_shift      <= 0;
                bit_count     <= 0;
                divider_count <= 0;
                last_bit_seen <= 0;

                // Mode 0: idle clock LOW
                sclk <= 0;

                // Send the first MSB before the first sample edge 
                mosi <= tx_data[7];

                // Select the Slave
                cs_n <= 0;

                busy <= 1;
            end

            else if (busy) begin

                // Generate the SPI clock
                if (divider_count == half_divider - 1) begin
                    divider_count <= 0;

      //--------------    Rising edge: sample MISO (Mode 0) -------------//
                    if (sclk == 0) begin

                        sclk <= 1;

                        rx_shift <= {rx_shift[6:0], miso};

                        if (bit_count == 7)
                            last_bit_seen <= 1;
                        else
                            bit_count <= bit_count + 1'b1;

                    end

                    // Falling edge: shift next MOSI bit
                    else begin

                        sclk <= 0;

                        if (last_bit_seen) begin

                            // Transfer completed
                            rx_data <= rx_shift;

                            cs_n <= 1;
                            mosi <= 0;
                            busy <= 0;
                            done <= 1;

                        end

                        else begin

                            tx_shift <= {tx_shift[6:0], 1'b0};
                            mosi <= tx_shift[6];

                        end
                    end
                end

                else begin
                    divider_count <= divider_count + 1'b1;
                end
            end
        end
    end

endmodule
