`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/22/2025 12:47:45 PM
// Design Name: 
// Module Name: sobel_rgb_axis_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


`timescale 1ns / 1ps

module sobel_rgb_axis_tb;

  // Clock and reset
  reg ap_clk;
  reg ap_rst_n;

  // Control signals
  reg ap_start;
  wire ap_done;
  wire ap_idle;
  wire ap_ready;

  // AXIS input
  reg  [23:0] in_axis_TDATA;
  reg         in_axis_TVALID;
  wire        in_axis_TREADY;
  reg  [2:0]  in_axis_TKEEP;
  reg  [2:0]  in_axis_TSTRB;
  reg  [0:0]  in_axis_TUSER;
  reg  [0:0]  in_axis_TLAST;
  reg  [0:0]  in_axis_TID;
  reg  [0:0]  in_axis_TDEST;

  // AXIS output
  wire [23:0] out_axis_TDATA;
  wire        out_axis_TVALID;
  reg         out_axis_TREADY;
  wire [2:0]  out_axis_TKEEP;
  wire [2:0]  out_axis_TSTRB;
  wire [0:0]  out_axis_TUSER;
  wire [0:0]  out_axis_TLAST;
  wire [0:0]  out_axis_TID;
  wire [0:0]  out_axis_TDEST;

  // Parameters
  reg [31:0] width;
  reg [31:0] height;

  // Clock generation (100 MHz)
  initial begin
    ap_clk = 0;
    forever #5 ap_clk = ~ap_clk; // 10 ns period
  end

  // DUT instantiation
  sobel_rgb_axis dut (
    .ap_clk(ap_clk),
    .ap_rst_n(ap_rst_n),
    .ap_start(ap_start),
    .ap_done(ap_done),
    .ap_idle(ap_idle),
    .ap_ready(ap_ready),

    .in_axis_TDATA(in_axis_TDATA),
    .in_axis_TVALID(in_axis_TVALID),
    .in_axis_TREADY(in_axis_TREADY),
    .in_axis_TKEEP(in_axis_TKEEP),
    .in_axis_TSTRB(in_axis_TSTRB),
    .in_axis_TUSER(in_axis_TUSER),
    .in_axis_TLAST(in_axis_TLAST),
    .in_axis_TID(in_axis_TID),
    .in_axis_TDEST(in_axis_TDEST),

    .out_axis_TDATA(out_axis_TDATA),
    .out_axis_TVALID(out_axis_TVALID),
    .out_axis_TREADY(out_axis_TREADY),
    .out_axis_TKEEP(out_axis_TKEEP),
    .out_axis_TSTRB(out_axis_TSTRB),
    .out_axis_TUSER(out_axis_TUSER),
    .out_axis_TLAST(out_axis_TLAST),
    .out_axis_TID(out_axis_TID),
    .out_axis_TDEST(out_axis_TDEST),

    .width(width),
    .height(height)
  );

  // Stimulus
  integer i;
  initial begin
    // Initialize signals
    ap_rst_n = 0;
    ap_start = 0;
    in_axis_TVALID = 0;
    in_axis_TDATA = 0;
    in_axis_TKEEP = 3'b111;
    in_axis_TSTRB = 3'b111;
    in_axis_TUSER = 0;
    in_axis_TLAST = 0;
    in_axis_TID   = 0;
    in_axis_TDEST = 0;
    out_axis_TREADY = 1;
    width = 8;
    height = 8;

    // Apply reset
    #50;
    ap_rst_n = 1;
    #50;
    ap_start = 1;
    #20;
    ap_start = 0;

    // Send 8x8 pixel data (simple gradient)
    for (i = 0; i < width*height; i = i + 1) begin
      @(posedge ap_clk);
      in_axis_TDATA = { (i[7:0]), (i[7:0] >> 1), (i[7:0] >> 2) };
      in_axis_TVALID = 1;
      in_axis_TLAST = (i == width*height-1);
      wait (in_axis_TREADY);
    end

    // End of frame
    @(posedge ap_clk);
    in_axis_TVALID = 0;
    in_axis_TLAST = 0;

    // Wait for processing to complete
    wait (ap_done);
    #100;

    $display("Simulation completed");
    $finish;
  end

  // Monitor outputs
  always @(posedge ap_clk) begin
    if (out_axis_TVALID && out_axis_TREADY)
      $display("[%0t] Output pixel: %h", $time, out_axis_TDATA);
  end

endmodule

