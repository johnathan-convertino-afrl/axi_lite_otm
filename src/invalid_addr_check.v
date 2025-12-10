//******************************************************************************
// file:    axi_lite_otm.v
//
// author:  JAY CONVERTINO
//
// date:    2025/12/01
//
// about:   Brief
// AXI Lite Single master to multiple slave crossbar.
//
// license: License MIT
// Copyright 2025 Jay Convertino
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to
// deal in the Software without restriction, including without limitation the
// rights to use, copy, modify, merge, publish, distribute, sublicense, and/or
// sell copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in
// all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
// FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS
// IN THE SOFTWARE.
//
//******************************************************************************

`resetall
`timescale 1 ns/100 ps
`default_nettype none

/*
 * Module: up_apb3
 *
 * APB3 slave to uP interface
 *
 * Parameters:
 *
 *   ADDRESS_WIDTH    - Width of the AXI LITE address port in bits.
 *   BUS_WIDTH        - Width of the AXI LITE bus data port in bytes.
 *   TIMEOUT_BEATS    - Number of beats of the clock to wait till timout a connection if the data path isn't ready.
 *   SLAVES           - Number of slave devices connected
 *   SLAVE_ADDRESS    - Array of Addresses for each slave (0 = slave 0 and so on).
 *   SLAVE_REGION     - Region for the address that is valid for the SLAVE ADDRESS.
 *
 * Ports:
 *
 *
 */
module invalid_addr_check #(
    parameter integer TIMEOUT_BEATS = 32,
    parameter integer SLAVES = 3
  ) 
  (
    input   wire                clk,
    input   wire                rstn,
    input   wire                addr_valid,
    input   wire                dev_ready,
    input   wire  [SLAVES-1:0]  connected,
    output  wire                invalid
  );
  
  localparam WAIT = 2'b01;
  localparam ADDR = 2'b11;
  localparam INV  = 2'b10;
  localparam ERR  = 2'b00;
  
  reg         r_invalid;
  reg  [1:0]  r_state;
  reg  [31:0] r_timeout;
  
  assign invalid = r_invalid;
  
  always @(posedge clk)
  begin
    if(rstn == 1'b0)
    begin
      r_invalid <= 1'b0;
      r_state <= WAIT;
      r_timeout <= {32{1'b0}};
    end else begin
      r_state <= r_state;

      case(r_state)
        WAIT:
        begin
          r_invalid <= 1'b0;
          
          if(addr_valid)
          begin
            r_state <= ADDR;
          end
        end
        ADDR:
        begin
          r_state <= INV;
          
          r_invalid <= 1'b1;
            
          if(|connected)
          begin
            r_invalid <= 1'b0;
            r_state <= WAIT;
          end
        end
        INV:
        begin
          r_timeout <= r_timeout + 1;
          
          if(dev_ready || (r_timeout >= TIMEOUT_BEATS))
          begin
            r_invalid <= 1'b0;
            r_state <= WAIT;
            r_timeout <= {32{1'b0}};
          end
        end
        default:
        begin
          r_invalid <= 1'b0;
          r_state <= WAIT;
        end
      endcase
    end
  end
endmodule

`resetall
