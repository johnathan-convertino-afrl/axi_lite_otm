//******************************************************************************
// file:    tb_coctb.v
//
// author:  JAY CONVERTINO
//
// date:    2025/03/26
//
// about:   Brief
// Test bench wrapper for cocotb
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
// IN THE SOFTWARE.BUS_WIDTH
//
//******************************************************************************

`timescale 1ns/100ps

/*
 * Module: tb_cocotb
 *
 * APB3 slave to uP interface DUT
 *
 * Parameters:
 *
 *   ADDRESS_WIDTH   - Width of the APB3 address port in bits.
 *   BUS_WIDTH       - Width of the APB3 bus data port in bytes.
 *
 * Ports:
 *
 *   clk              - Clock
 *   rstn             - negative reset
 *   s_apb_paddr      - APB3 address bus, up to 32 bits wide.
 *   s_apb_psel       - APB3 select per slave (1 for this core).
 *   s_apb_penable    - APB3 enable device for multiple transfers after first.
 *   s_apb_pready     - APB3 ready is a output from the slave to indicate its able to process the request.
 *   s_apb_pwrite     - APB3 Direction signal, active high is a write access. Active low is a read access.
 *   s_apb_pwdata     - APB3 write data port.
 *   s_apb_prdata     - APB3 read data port.
 *   s_apb_pslverror  - APB3 error indicates transfer failure, not implimented.
 *   up_rreq          - uP bus read request
 *   up_rack          - uP bus read ack
 *   up_raddr         - uP bus read address
 *   up_rdata         - uP bus read data
 *   up_wreq          - uP bus write request
 *   up_wack          - uP bus write ack
 *   up_waddr         - uP bus write address
 *   up_wdata         - uP bus write data
 */
module tb_cocotb #(
    parameter integer   ADDRESS_WIDTH = 32,
    parameter integer   BUS_WIDTH     = 4,
    parameter integer   TIMEOUT_BEATS = 64,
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
    //master interface
    //input master write address
    input   wire [ADDRESS_WIDTH-1:0]        s_axi_awaddr,
    input   wire [2:0]                      s_axi_awprot,
    input   wire                            s_axi_awvalid,
    output  wire                            s_axi_awready,
    //input master write data
    input   wire [BUS_WIDTH*8-1:0]          s_axi_wdata,
    input   wire [BUS_WIDTH-1:0]            s_axi_wstrb,
    input   wire                            s_axi_wvalid,
    output  wire                            s_axi_wready,
    //output master write data state
    output  wire [1:0]                      s_axi_bresp,
    output  wire                            s_axi_bvalid,
    input   wire                            s_axi_bready,
    //input master read address
    input   wire [ADDRESS_WIDTH-1:0]        s_axi_araddr,
    input   wire [2:0]                      s_axi_arprot,
    input   wire                            s_axi_arvalid,
    output  wire                            s_axi_arready,
    //output master read data
    output  wire [BUS_WIDTH*8-1:0]          s_axi_rdata,
    output  wire [1:0]                      s_axi_rresp,
    output  wire                            s_axi_rvalid,
    input   wire                            s_axi_rready,
    //slave interface 0
    //output slave write address
    output  wire [ADDRESS_WIDTH-1:0] m_axi0_awaddr,
    output  wire [2:0]               m_axi0_awprot,
    output  wire                     m_axi0_awvalid,
    input   wire                     m_axi0_awready,
    //output slave write data
    output  wire [BUS_WIDTH*8-1:0]   m_axi0_wdata,
    output  wire [BUS_WIDTH-1:0]     m_axi0_wstrb,
    output  wire                     m_axi0_wvalid,
    input   wire                     m_axi0_wready,
    //input slave write data state
    input   wire [1:0]               m_axi0_bresp,
    input   wire                     m_axi0_bvalid,
    output  wire                     m_axi0_bready,
    //output slave read address
    output  wire [ADDRESS_WIDTH-1:0] m_axi0_araddr,
    output  wire [2:0]               m_axi0_arprot,
    output  wire                     m_axi0_arvalid,
    input   wire                     m_axi0_arready,
    //input slave read data
    input   wire [BUS_WIDTH*8-1:0]   m_axi0_rdata,
    input   wire [1:0]               m_axi0_rresp,
    input   wire                     m_axi0_rvalid,
    output  wire                     m_axi0_rready,
    //slave interface 1
    //output slave write address
    output  wire [ADDRESS_WIDTH-1:0] m_axi1_awaddr,
    output  wire [2:0]               m_axi1_awprot,
    output  wire                     m_axi1_awvalid,
    input   wire                     m_axi1_awready,
    //output slave write data
    output  wire [BUS_WIDTH*8-1:0]   m_axi1_wdata,
    output  wire [BUS_WIDTH-1:0]     m_axi1_wstrb,
    output  wire                     m_axi1_wvalid,
    input   wire                     m_axi1_wready,
    //input slave write data state
    input   wire [1:0]               m_axi1_bresp,
    input   wire                     m_axi1_bvalid,
    output  wire                     m_axi1_bready,
    //output slave read address
    output  wire [ADDRESS_WIDTH-1:0] m_axi1_araddr,
    output  wire [2:0]               m_axi1_arprot,
    output  wire                     m_axi1_arvalid,
    input   wire                     m_axi1_arready,
    //input slave read data
    input   wire [BUS_WIDTH*8-1:0]   m_axi1_rdata,
    input   wire [1:0]               m_axi1_rresp,
    input   wire                     m_axi1_rvalid,
    output  wire                     m_axi1_rready,
    //slave interface 2
    //output slave write address
    output  wire [ADDRESS_WIDTH-1:0] m_axi2_awaddr,
    output  wire [2:0]               m_axi2_awprot,
    output  wire                     m_axi2_awvalid,
    input   wire                     m_axi2_awready,
    //output slave write data
    output  wire [BUS_WIDTH*8-1:0]   m_axi2_wdata,
    output  wire [BUS_WIDTH-1:0]     m_axi2_wstrb,
    output  wire                     m_axi2_wvalid,
    input   wire                     m_axi2_wready,
    //input slave write data state
    input   wire [1:0]               m_axi2_bresp,
    input   wire                     m_axi2_bvalid,
    output  wire                     m_axi2_bready,
    //output slave read address
    output  wire [ADDRESS_WIDTH-1:0] m_axi2_araddr,
    output  wire [2:0]               m_axi2_arprot,
    output  wire                     m_axi2_arvalid,
    input   wire                     m_axi2_arready,
    //input slave read data
    input   wire [BUS_WIDTH*8-1:0]   m_axi2_rdata,
    input   wire [1:0]               m_axi2_rresp,
    input   wire                     m_axi2_rvalid,
    output  wire                     m_axi2_rready
  );
  // fst dump command
  initial begin
    $dumpfile ("tb_cocotb.fst");
    $dumpvars (0, tb_cocotb);
    #1;
  end
  
  wire [ADDRESS_WIDTH-1:0] w_m_axi0_awaddr;
  wire [ADDRESS_WIDTH-1:0] w_m_axi0_araddr;
  wire [ADDRESS_WIDTH-1:0] w_m_axi1_awaddr;
  wire [ADDRESS_WIDTH-1:0] w_m_axi1_araddr;
  wire [ADDRESS_WIDTH-1:0] w_m_axi2_awaddr;
  wire [ADDRESS_WIDTH-1:0] w_m_axi2_araddr;
  
  assign m_axi0_awaddr = w_m_axi0_awaddr & SLAVE_REGION[31:0];
  assign m_axi0_araddr = w_m_axi0_araddr & SLAVE_REGION[31:0];
  
  assign m_axi1_awaddr = w_m_axi1_awaddr & SLAVE_REGION[63:32];
  assign m_axi1_araddr = w_m_axi1_araddr & SLAVE_REGION[63:32];
  
  assign m_axi2_awaddr = w_m_axi2_awaddr & SLAVE_REGION[95:64];
  assign m_axi2_araddr = w_m_axi2_araddr & SLAVE_REGION[95:64];
  
  //Group: Instantiated Modules

  /*
   * Module: dut
   *
   * Device under test, axi_lite_otm
   */
  axi_lite_otm #(
    .ADDRESS_WIDTH(ADDRESS_WIDTH),
    .BUS_WIDTH(BUS_WIDTH),
    .TIMEOUT_BEATS(TIMEOUT_BEATS),
    .SLAVES(SLAVES),
    .SLAVE_ADDRESS(SLAVE_ADDRESS),
    .SLAVE_REGION(SLAVE_REGION)
  ) dut (
    .aclk(aclk),
    .arstn(arstn),
    .s_axi_awaddr(s_axi_awaddr),
    .s_axi_awprot(s_axi_awprot),
    .s_axi_awvalid(s_axi_awvalid),
    .s_axi_awready(s_axi_awready),
    .s_axi_wdata(s_axi_wdata),
    .s_axi_wstrb(s_axi_wstrb),
    .s_axi_wvalid(s_axi_wvalid),
    .s_axi_wready(s_axi_wready),
    .s_axi_bresp(s_axi_bresp),
    .s_axi_bvalid(s_axi_bvalid),
    .s_axi_bready(s_axi_bready),
    .s_axi_araddr(s_axi_araddr),
    .s_axi_arprot(s_axi_arprot),
    .s_axi_arvalid(s_axi_arvalid),
    .s_axi_arready(s_axi_arready),
    .s_axi_rdata(s_axi_rdata),
    .s_axi_rresp(s_axi_rresp),
    .s_axi_rvalid(s_axi_rvalid),
    .s_axi_rready(s_axi_rready),
    .m_axi_awaddr({{w_m_axi2_awaddr},{w_m_axi1_awaddr},{w_m_axi0_awaddr}}),
    .m_axi_awprot({{m_axi2_awprot},{m_axi1_awprot},{m_axi0_awprot}}),
    .m_axi_awvalid({m_axi2_awvalid,m_axi1_awvalid,m_axi0_awvalid}),
    .m_axi_awready({m_axi2_awready,m_axi1_awready,m_axi0_awready}),
    .m_axi_wdata({{m_axi2_wdata},{m_axi1_wdata},{m_axi0_wdata}}),
    .m_axi_wstrb({{m_axi2_wstrb},{m_axi1_wstrb},{m_axi0_wstrb}}),
    .m_axi_wvalid({m_axi2_wvalid,m_axi1_wvalid,m_axi0_wvalid}),
    .m_axi_wready({m_axi2_wready,m_axi1_wready,m_axi0_wready}),
    .m_axi_bresp({{m_axi2_bresp},{m_axi1_bresp},{m_axi0_bresp}}),
    .m_axi_bvalid({m_axi2_bvalid,m_axi1_bvalid,m_axi0_bvalid}),
    .m_axi_bready({m_axi2_bready,m_axi1_bready,m_axi0_bready}),
    .m_axi_araddr({{w_m_axi2_araddr},{w_m_axi1_araddr},{w_m_axi0_araddr}}),
    .m_axi_arprot({{m_axi2_arprot},{m_axi1_arprot},{m_axi0_arprot}}),
    .m_axi_arvalid({m_axi2_arvalid,m_axi1_arvalid,m_axi0_arvalid}),
    .m_axi_arready({m_axi2_arready,m_axi1_arready,m_axi0_arready}),
    .m_axi_rdata({{m_axi2_rdata},{m_axi1_rdata},{m_axi0_rdata}}),
    .m_axi_rresp({{m_axi2_rresp},{m_axi1_rresp},{m_axi0_rresp}}),
    .m_axi_rvalid({m_axi2_rvalid,m_axi1_rvalid,m_axi0_rvalid}),
    .m_axi_rready({m_axi2_rready,m_axi1_rready,m_axi0_rready})
  );
  
endmodule

