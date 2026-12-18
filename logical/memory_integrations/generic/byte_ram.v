//------------------------------------------------------------------------------
// The confidential and proprietary information contained in this file may
// only be used by a person authorised under and to the extent permitted
// by a subsisting licensing agreement from ARM Limited.
//
//            (C) COPYRIGHT 2004-2012 ARM Limited.
//                ALL RIGHTS RESERVED
//
// This entire notice must be reproduced on all copies of this file
// and copies of this file may only be made by a person if such person is
// permitted to do so under the terms of a subsisting license agreement
// from ARM Limited.
//
//      SVN Information
//
//      Checked In          : $Date: 2010-06-15 20:04:56 +0100 (Tue, 15 Jun 2010) $
//
//      Revision            : $Revision: 140688 $
//
//      Release Information : Cortex-R5-AT570-r1p3-00rel0
//
//------------------------------------------------------------------------------


//-----------------------------------------------------------------------------
// Abstract :  byte-writable ram. Possibility to reset the full ram or
//             load from a file
//-----------------------------------------------------------------------------

module byte_ram
  #(
    // Memory array size
    parameter addr_bits  = 4,
    parameter data_bytes = 8,
  
    // Reset the ram when reset is 1
    parameter reset   = 0
   )
  (
   clk,
   addr_i,
   rd_o,
   wd_i,
   cs_i,
   we_i
   );
  
  
  input                     clk;
  input [addr_bits-1:0]     addr_i;
  output [8*data_bytes-1:0] rd_o;
  input [8*data_bytes-1:0]  wd_i;
  input                     cs_i;
  input [data_bytes-1:0]    we_i;
  
  reg [8*data_bytes-1:0]    bit_en;
  
  //
  // Memory array
  // ------------
  
  reg [8*data_bytes-1:0]    Mem[(1<<addr_bits)-1:0];
  integer                   i, bits;
  
  reg [8*data_bytes-1:0]    rdata_reg;  
  
  initial
    if (reset)
      for (i = 0; i < (1<<addr_bits); i = i+1)
        Mem[i] = {8*data_bytes{1'b0}};
  
  //
  // Write process
  // -------------
  
  // Bit enable
  always @ (we_i)
    for (bits = 0; bits < 8*data_bytes; bits = bits + 1)
      bit_en[bits] = we_i[bits>>3];
  
  // Keep addr and write data
  always @ (posedge clk)
    if (cs_i)
      Mem[addr_i] <= (~bit_en & Mem[addr_i]) | ( bit_en & wd_i);
  
  //
  // Read process
  // ------------
  
  
  always @ (posedge clk)
    if (cs_i & (we_i == {data_bytes{1'b0}}))
      rdata_reg <= Mem[addr_i];
    else
      rdata_reg <= {data_bytes{8'bXXXXXXXX}};
  
  assign                    rd_o = rdata_reg;
  
endmodule
