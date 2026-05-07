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
 * Module: axi_lite_otm
 *
 * Route input master traffic to the appropriate slave interface.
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
 *   aclk             - input clock
 *   arstn            - negative reset
 *   s_axi_awaddr     - Port for master input, write address.
 *   s_axi_awprot     - Port for master input, write address protection
 *   s_axi_awvalid    - Port for master input, write address valid
 *   s_axi_awready    - Port for master input, write address is ready
 *   s_axi_wdata      - Port for master input, write data
 *   s_axi_wstrb      - Port for master input, write data bytes
 *   s_axi_wvalid     - Port for master input, write data valid
 *   s_axi_wready     - Port for master input, write data is ready
 *   s_axi_bresp      - Port for master input, write response
 *   s_axi_bvalid     - Port for master input, write response valid
 *   s_axi_bready     - Port for master input, write response is ready
 *   s_axi_araddr     - Port for master input, read address
 *   s_axi_arprot     - Port for master input, read address protection
 *   s_axi_arvalid    - Port for master input, read address valid
 *   s_axi_arready    - Port for master input, read address is ready
 *   s_axi_rdata      - Port for master input, read data
 *   s_axi_rresp      - Port for master input, read data response
 *   s_axi_rvalid     - Port for master input, read data valid
 *   s_axi_rready     - Port for master input, read data is ready
 *   m_axi_awaddr     - Vector port for slave devices, write address
 *   m_axi_awprot     - Vector port for slave devices, write address protection
 *   m_axi_awvalid    - Vector port for slave devices, write address valid
 *   m_axi_awready    - Vector port for slave devices, write address is ready
 *   m_axi_wdata      - Vector port for slave devices, write data
 *   m_axi_wstrb      - Vector port for slave devices, write data bytes
 *   m_axi_wvalid     - Vector port for slave devices, write data valid
 *   m_axi_wready     - Vector port for slave devices, write data is ready
 *   m_axi_bresp      - Vector port for slave devices, write response
 *   m_axi_bvalid     - Vector port for slave devices, write response valid
 *   m_axi_bready     - Vector port for slave devices, write response is ready
 *   m_axi_araddr     - Vector port for slave devices, read address
 *   m_axi_arprot     - Vector port for slave devices, read address protection
 *   m_axi_arvalid    - Vector port for slave devices, read address valid
 *   m_axi_arready    - Vector port for slave devices, read address is ready
 *   m_axi_rdata      - Vector port for slave devices, read data
 *   m_axi_rresp      - Vector port for slave devices, read data response
 *   m_axi_rvalid     - Vector port for slave devices, read data valid
 *   m_axi_rready     - Vector port for slave devices, read data is ready.
 */
module axi_lite_otm #(
    parameter integer   ADDRESS_WIDTH = 32,
    parameter integer   BUS_WIDTH     = 4,
    parameter integer   TIMEOUT_BEATS = 32,
    parameter integer   SLAVES        = 3,
    parameter [SLAVES*ADDRESS_WIDTH-1:0]  SLAVE_ADDRESS = {
      {32'h44A20000},
      {32'h44A10000},
      {32'h44A00000}},
    parameter [SLAVES*ADDRESS_WIDTH-1:0]  SLAVE_REGION  = {
      {32'h0000FFFF},
      {32'h0000FFFF},
      {32'h0000FFFF}}
  ) 
  (
    input   wire                            aclk,
    input   wire                            arstn,
    input   wire [ADDRESS_WIDTH-1:0]        s_axi_awaddr,
    input   wire [2:0]                      s_axi_awprot,
    input   wire                            s_axi_awvalid,
    output  wire                            s_axi_awready,
    input   wire [BUS_WIDTH*8-1:0]          s_axi_wdata,
    input   wire [BUS_WIDTH-1:0]            s_axi_wstrb,
    input   wire                            s_axi_wvalid,
    output  wire                            s_axi_wready,
    output  wire [1:0]                      s_axi_bresp,
    output  wire                            s_axi_bvalid,
    input   wire                            s_axi_bready,
    input   wire [ADDRESS_WIDTH-1:0]        s_axi_araddr,
    input   wire [2:0]                      s_axi_arprot,
    input   wire                            s_axi_arvalid,
    output  wire                            s_axi_arready,
    output  wire [BUS_WIDTH*8-1:0]          s_axi_rdata,
    output  wire [1:0]                      s_axi_rresp,
    output  wire                            s_axi_rvalid,
    input   wire                            s_axi_rready,
    output  wire [SLAVES*ADDRESS_WIDTH-1:0] m_axi_awaddr,
    output  wire [SLAVES*3-1:0]             m_axi_awprot,
    output  wire [SLAVES-1:0]               m_axi_awvalid,
    input   wire [SLAVES-1:0]               m_axi_awready,
    output  wire [SLAVES*BUS_WIDTH*8-1:0]   m_axi_wdata,
    output  wire [SLAVES*BUS_WIDTH-1:0]     m_axi_wstrb,
    output  wire [SLAVES-1:0]               m_axi_wvalid,
    input   wire [SLAVES-1:0]               m_axi_wready,
    input   wire [SLAVES*2-1:0]             m_axi_bresp,
    input   wire [SLAVES-1:0]               m_axi_bvalid,
    output  wire [SLAVES-1:0]               m_axi_bready,
    output  wire [SLAVES*ADDRESS_WIDTH-1:0] m_axi_araddr,
    output  wire [SLAVES*3-1:0]             m_axi_arprot,
    output  wire [SLAVES-1:0]               m_axi_arvalid,
    input   wire [SLAVES-1:0]               m_axi_arready,
    input   wire [SLAVES*BUS_WIDTH*8-1:0]   m_axi_rdata,
    input   wire [SLAVES*2-1:0]             m_axi_rresp,
    input   wire [SLAVES-1:0]               m_axi_rvalid,
    output  wire [SLAVES-1:0]               m_axi_rready
  );
  
  localparam DECERR = 2'b11;

  genvar index;
  
  wire  [SLAVES-1:0]      w_r_connected;
  wire  [SLAVES-1:0]      w_w_connected;
  
  wire                    w_s_axi_arready;
  wire [SLAVES-1:0]       wv_s_axi_arready;
  wire                    w_s_axi_awready;
  wire [SLAVES-1:0]       wv_s_axi_awready;
  wire                    w_s_axi_wready;
  wire [SLAVES-1:0]       wv_s_axi_wready;
  
  wire [1:0]              w_s_axi_bresp;
  wire                    w_s_axi_bvalid;
  
  wire [SLAVES*2-1:0]     wv_s_axi_bresp;
  wire [SLAVES-1:0]       wv_s_axi_bvalid;
  
  wire [BUS_WIDTH*8-1:0]  w_s_axi_rdata;
  wire [1:0]              w_s_axi_rresp;
  wire                    w_s_axi_rvalid;
  
  wire [SLAVES*BUS_WIDTH*8-1:0]   wv_s_axi_rdata;
  wire [SLAVES*2-1:0]             wv_s_axi_rresp;
  wire [SLAVES-1:0]               wv_s_axi_rvalid;
  
  wire                    w_read_addr_invalid;
  wire                    w_write_addr_invalid;
  
  //invalid address, output decoder error.
  assign s_axi_rdata  = (w_read_addr_invalid ? {BUS_WIDTH{8'hA5}} : w_s_axi_rdata);
  assign s_axi_rresp  = (w_read_addr_invalid ? DECERR             : w_s_axi_rresp);
  assign s_axi_rvalid = (w_read_addr_invalid ? 1'b1               : w_s_axi_rvalid);
  
  assign s_axi_bresp  = (w_write_addr_invalid ? DECERR : w_s_axi_bresp);
  assign s_axi_bvalid = (w_write_addr_invalid ? 1'b1   : w_s_axi_bvalid);
  
  assign s_axi_arready = (w_r_connected ? w_s_axi_arready : 1'b1 & arstn);
  
  assign s_axi_awready = (w_w_connected ? w_s_axi_awready : 1'b1 & arstn);
  
  assign s_axi_wready  = (w_w_connected ? w_s_axi_wready  : 1'b1 & arstn);

  // create a read and write channel decoder for each slave.
  generate
    for(index = 0; index < SLAVES; index = index + 1) begin : gen_SLAVE_DECODERS
    
      // only allow connected core i/o to master.
      assign w_s_axi_arready = (w_r_connected[index] ? wv_s_axi_arready[index] : 1'bz);
      assign w_s_axi_awready = (w_w_connected[index] ? wv_s_axi_arready[index] : 1'bz);
      assign w_s_axi_wready  = (w_w_connected[index] ? wv_s_axi_wready[index] : 1'bz);
      
      assign w_s_axi_rdata  = (w_r_connected[index] ? wv_s_axi_rdata[BUS_WIDTH*8*index +: BUS_WIDTH*8] : {BUS_WIDTH{8'hzz}});
      assign w_s_axi_rresp  = (w_r_connected[index] ? wv_s_axi_rresp[index*2 +: 2] : 2'bzz);
      assign w_s_axi_rvalid = (w_r_connected[index] ? wv_s_axi_rvalid[index]  : 1'bz);
      
      assign w_s_axi_bresp  = (w_w_connected[index] ? wv_s_axi_bresp[index*2 +: 2] : 2'bzz);
      assign w_s_axi_bvalid = (w_w_connected[index] ? wv_s_axi_bvalid[index] : 1'bz);
      
      // read channel decoder
      axi_lite_read_channel_decoder #(
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .BUS_WIDTH(BUS_WIDTH),
        .TIMEOUT_BEATS(0),
        .SLAVE_ADDRESS(SLAVE_ADDRESS[ADDRESS_WIDTH*index +: ADDRESS_WIDTH]),
        .SLAVE_REGION(SLAVE_REGION[ADDRESS_WIDTH*index +: ADDRESS_WIDTH])
      ) inst_axi_lite_read_channel_decoder (
        .connected(w_r_connected[index]),
        .aclk(aclk),
        .arstn(arstn),
        //master interface
        //input master read address
        .s_axi_araddr(s_axi_araddr),
        .s_axi_arprot(s_axi_arprot),
        .s_axi_arvalid(s_axi_arvalid),
        .s_axi_arready(wv_s_axi_arready[index]),
        //output master read data
        .s_axi_rdata(wv_s_axi_rdata[BUS_WIDTH*8*index +: BUS_WIDTH*8]),
        .s_axi_rresp(wv_s_axi_rresp[index*2 +: 2]),
        .s_axi_rvalid(wv_s_axi_rvalid[index]),
        .s_axi_rready(s_axi_rready),
        //slave interfaces
        //output slave read address
        .m_axi_araddr(m_axi_araddr[ADDRESS_WIDTH*index +: ADDRESS_WIDTH]),
        .m_axi_arprot(m_axi_arprot[index*3 +: 3]),
        .m_axi_arvalid(m_axi_arvalid[index]),
        .m_axi_arready(m_axi_arready[index]),
        //input slave read data
        .m_axi_rdata(m_axi_rdata[BUS_WIDTH*8*index +: BUS_WIDTH*8]),
        .m_axi_rresp(m_axi_rresp[index*2 +: 2]),
        .m_axi_rvalid(m_axi_rvalid[index]),
        .m_axi_rready(m_axi_rready[index])
      );
      
      // write channel decoder
      axi_lite_write_channel_decoder #(
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .BUS_WIDTH(BUS_WIDTH),
        .TIMEOUT_BEATS(0),
        .SLAVE_ADDRESS(SLAVE_ADDRESS[ADDRESS_WIDTH*index +: ADDRESS_WIDTH]),
        .SLAVE_REGION(SLAVE_REGION[ADDRESS_WIDTH*index +: ADDRESS_WIDTH])
      ) inst_axi_lite_write_channel_decoder (
        .connected(w_w_connected[index]),
        .aclk(aclk),
        .arstn(arstn),
        //master interface
        //input master write address
        .s_axi_awaddr(s_axi_awaddr),
        .s_axi_awprot(s_axi_awprot),
        .s_axi_awvalid(s_axi_awvalid),
        .s_axi_awready(wv_s_axi_awready[index]),
        //input master write data
        .s_axi_wdata(s_axi_wdata),
        .s_axi_wstrb(s_axi_wstrb),
        .s_axi_wvalid(s_axi_wvalid),
        .s_axi_wready(wv_s_axi_wready[index]),
        //output master write data state
        .s_axi_bresp(wv_s_axi_bresp[index*2 +: 2]),
        .s_axi_bvalid(wv_s_axi_bvalid[index]),
        .s_axi_bready(s_axi_bready),
        //slave interfaces
        //output slave write address
        .m_axi_awaddr(m_axi_awaddr[ADDRESS_WIDTH*index +: ADDRESS_WIDTH]),
        .m_axi_awprot(m_axi_awprot[index*3 +: 3]),
        .m_axi_awvalid(m_axi_awvalid[index]),
        .m_axi_awready(m_axi_awready[index]),
        //output slave write data
        .m_axi_wdata(m_axi_wdata[BUS_WIDTH*8*index +: BUS_WIDTH*8]),
        .m_axi_wstrb(m_axi_wstrb[BUS_WIDTH*index +: BUS_WIDTH]),
        .m_axi_wvalid(m_axi_wvalid[index]),
        .m_axi_wready(m_axi_wready[index]),
        //input slave write data state
        .m_axi_bresp(m_axi_bresp[index*2 +: 2]),
        .m_axi_bvalid(m_axi_bvalid[index]),
        .m_axi_bready(m_axi_bready[index])
      );
      
    end
  endgenerate
  
  // check for read channel address
  invalid_addr_check #(
    .TIMEOUT_BEATS(TIMEOUT_BEATS),
    .SLAVES(SLAVES)
  ) inst_read_invalid_conn_check (
    .clk(aclk),
    .rstn(arstn),
    .addr_valid(s_axi_arvalid),
    .dev_ready(s_axi_rready),
    .connected(w_r_connected),
    .invalid(w_read_addr_invalid)
  );
  
  // check for write channel address
  invalid_addr_check #(
    .TIMEOUT_BEATS(TIMEOUT_BEATS),
    .SLAVES(SLAVES)
  ) inst_write_invalid_conn_check (
    .clk(aclk),
    .rstn(arstn),
    .addr_valid(s_axi_awvalid),
    .dev_ready(s_axi_bready),
    .connected(w_w_connected),
    .invalid(w_write_addr_invalid)
  );
  
endmodule

`resetall
