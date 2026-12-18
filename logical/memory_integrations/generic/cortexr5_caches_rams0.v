//------------------------------------------------------------------------------
// The confidential and proprietary information contained in this file may
// only be used by a person authorised under and to the extent permitted
// by a subsisting licensing agreement from ARM Limited.
//
//            (C) COPYRIGHT 2010-2012 ARM Limited.
//                ALL RIGHTS RESERVED
//
// This entire notice must be reproduced on all copies of this file
// and copies of this file may only be made by a person if such person is
// permitted to do so under the terms of a subsisting license agreement
// from ARM Limited.
//
//      SVN Information
//
//      Checked In          : $Date: 2010-10-08 17:46:22 +0100 (Fri, 08 Oct 2010) $
//
//      Revision            : $Revision: 150437 $
//
//      Release Information : Cortex-R5-AT570-r1p3-00rel0
//
//------------------------------------------------------------------------------

module cortexr5_caches_rams0
    #(
  parameter I_CACHE      = 0,
  parameter D_CACHE      = 0,
  parameter DCACHE_ERR   = 0,
  parameter ICACHE_ERR   = 0,
  parameter DDATA_RAM_W  = DCACHE_ERR == 0  ? 32 : DCACHE_ERR == 1 ? 36 : 39,
  parameter DDATA_WEN_W  = DCACHE_ERR == 0  ?  8 : DCACHE_ERR == 1 ?  8 : 10,
  parameter DDIRTY_RAM_W = DCACHE_ERR == 0  ? 12 : DCACHE_ERR == 1 ? 12 : 28,
  parameter DTAG_RAM_W   = DCACHE_ERR == 0  ? 23 : DCACHE_ERR == 1 ? 24 : 30,
  parameter IDATA_RAM_W  = ICACHE_ERR == 0  ? 32 : ICACHE_ERR == 1 ? 36 : 36,
  parameter IDATA_WEN_W  = ICACHE_ERR == 0  ?  8 : ICACHE_ERR == 1 ?  8 : 10,
  parameter ITAG_RAM_W   = ICACHE_ERR == 0  ? 23 : ICACHE_ERR == 1 ? 24 : 30
  )
  (
   se_i,
   clk,
   reset_n,

   en_random_parity_errs_i,
   dpu_icache_size_i,
   dpu_dcache_size_i,

   `ifdef ARM_HERON_RAM_CTL
   nwfipipestopped_i,
   nwfepipestopped_i,
   nclkstopped_i,
   ramcontrol_i,
   `endif
   
   ic_size_min_o,
   ic_size_max_o,
   dc_size_min_o,
   dc_size_max_o,

   ram_powered_o,
   
   dc_dataram_en_i,
   dc_dataram_strb_i,
   dc_dataram_wr_i,
   dc_dataram_wdata0_i,
   dc_dataram_wdata1_i,
   dc_dataram_wdata2_i,
   dc_dataram_wdata3_i,
   dc_dataram_addr0_i,
   dc_dataram_addr1_i,
   dc_dataram_addr2_i,
   dc_dataram_addr3_i,
   dc_dataram_rdata0_o,
   dc_dataram_rdata1_o,
   dc_dataram_rdata2_o,
   dc_dataram_rdata3_o,
   
   dc_tagram_en_i,
   dc_tagram_wr_i,
   dc_tagram_wdata_i,
   dc_tagram_addr_i,
   dc_tagram_rdata0_o,
   dc_tagram_rdata1_o,
   dc_tagram_rdata2_o,
   dc_tagram_rdata3_o,
   
   dc_dirtyram_en_i,
   dc_dirtyram_bit_en_i,
   dc_dirtyram_wr_i,
   dc_dirtyram_wdata_i,
   dc_dirtyram_addr_i,
   dc_dirtyram_rdata_o,

   ic_dataram_en_i,
   ic_dataram_strb_i,
   ic_dataram_wr_i,
   ic_dataram_wdata0_i,
   ic_dataram_wdata1_i,
   ic_dataram_wdata2_i,
   ic_dataram_wdata3_i,
   ic_dataram_addr0_i,
   ic_dataram_addr1_i,
   ic_dataram_addr2_i,
   ic_dataram_addr3_i,
   ic_dataram_rdata0_o,
   ic_dataram_rdata1_o,
   ic_dataram_rdata2_o,
   ic_dataram_rdata3_o,
   
   ic_tagram_en_i,
   ic_tagram_wr_i,
   ic_tagram_wdata_i,
   ic_tagram_addr_i,
   ic_tagram_rdata0_o,
   ic_tagram_rdata1_o,
   ic_tagram_rdata2_o,
   ic_tagram_rdata3_o
   );
  
  input                        se_i;
  input                        clk;
  input                        reset_n;         

  input   [1:0]                en_random_parity_errs_i;  
  input   [3:0]                dpu_icache_size_i;
  input   [3:0]                dpu_dcache_size_i;

  `ifdef ARM_HERON_RAM_CTL
  // signals routed for partner-specific purposes (unused logically)
  input                        nwfipipestopped_i;
  input                        nwfepipestopped_i;
  input                        nclkstopped_i;
  input  [7:0]                 ramcontrol_i;
  `endif
  
  output                       ram_powered_o;
  
  input  [7:0]                 dc_dataram_en_i;
  input  [DDATA_WEN_W-1:0]     dc_dataram_strb_i;
  input                        dc_dataram_wr_i;
  input  [2*DDATA_RAM_W-1:0]   dc_dataram_wdata0_i;
  input  [2*DDATA_RAM_W-1:0]   dc_dataram_wdata1_i;
  input  [2*DDATA_RAM_W-1:0]   dc_dataram_wdata2_i;
  input  [2*DDATA_RAM_W-1:0]   dc_dataram_wdata3_i;
  input  [10:0]                dc_dataram_addr0_i;
  input  [10:0]                dc_dataram_addr1_i;
  input  [10:0]                dc_dataram_addr2_i;
  input  [10:0]                dc_dataram_addr3_i;

  output [2*DDATA_RAM_W-1:0]   dc_dataram_rdata0_o;
  output [2*DDATA_RAM_W-1:0]   dc_dataram_rdata1_o;
  output [2*DDATA_RAM_W-1:0]   dc_dataram_rdata2_o;
  output [2*DDATA_RAM_W-1:0]   dc_dataram_rdata3_o;
  
  input  [3:0]                 dc_tagram_en_i;
  input                        dc_tagram_wr_i;
  input  [DTAG_RAM_W-1:0]      dc_tagram_wdata_i;
  input  [8:0]                 dc_tagram_addr_i;

  output [DTAG_RAM_W-1:0]      dc_tagram_rdata0_o;
  output [DTAG_RAM_W-1:0]      dc_tagram_rdata1_o;
  output [DTAG_RAM_W-1:0]      dc_tagram_rdata2_o;
  output [DTAG_RAM_W-1:0]      dc_tagram_rdata3_o;
    
  input                        dc_dirtyram_en_i;
  input  [DDIRTY_RAM_W-1:0]    dc_dirtyram_bit_en_i;
  input                        dc_dirtyram_wr_i;
  input  [DDIRTY_RAM_W-1:0]    dc_dirtyram_wdata_i;

  input  [8:0]                 dc_dirtyram_addr_i;

  output [DDIRTY_RAM_W-1:0]    dc_dirtyram_rdata_o;

  input  [7:0]                 ic_dataram_en_i;
  input  [IDATA_WEN_W-1:0]     ic_dataram_strb_i;
  input                        ic_dataram_wr_i;
  input  [2*IDATA_RAM_W-1:0]   ic_dataram_wdata0_i;
  input  [2*IDATA_RAM_W-1:0]   ic_dataram_wdata1_i;
  input  [2*IDATA_RAM_W-1:0]   ic_dataram_wdata2_i;
  input  [2*IDATA_RAM_W-1:0]   ic_dataram_wdata3_i;
  input  [10:0]                ic_dataram_addr0_i;
  input  [10:0]                ic_dataram_addr1_i;
  input  [10:0]                ic_dataram_addr2_i;
  input  [10:0]                ic_dataram_addr3_i;

  output [2*IDATA_RAM_W-1:0]   ic_dataram_rdata0_o;
  output [2*IDATA_RAM_W-1:0]   ic_dataram_rdata1_o;
  output [2*IDATA_RAM_W-1:0]   ic_dataram_rdata2_o;
  output [2*IDATA_RAM_W-1:0]   ic_dataram_rdata3_o;
  
  input  [3:0]                 ic_tagram_en_i;
  input                        ic_tagram_wr_i;
  input  [ITAG_RAM_W-1:0]      ic_tagram_wdata_i;
  input  [8:0]                 ic_tagram_addr_i;

  output [ITAG_RAM_W-1:0]      ic_tagram_rdata0_o;
  output [ITAG_RAM_W-1:0]      ic_tagram_rdata1_o;
  output [ITAG_RAM_W-1:0]      ic_tagram_rdata2_o;
  output [ITAG_RAM_W-1:0]      ic_tagram_rdata3_o;
  
  output [3:0]                 ic_size_min_o;
  output [3:0]                 ic_size_max_o;
  output [3:0]                 dc_size_min_o;
  output [3:0]                 dc_size_max_o;
   
  // Internal signals
  //
  wire                         ram_clk;
  wire [DTAG_RAM_W-1:0]        dc_tagram_rdata0_ram;
  wire [DTAG_RAM_W-1:0]        dc_tagram_rdata1_ram;
  wire [DTAG_RAM_W-1:0]        dc_tagram_rdata2_ram;
  wire [DTAG_RAM_W-1:0]        dc_tagram_rdata3_ram;
  wire [ITAG_RAM_W-1:0]        ic_tagram_rdata0_ram;
  wire [ITAG_RAM_W-1:0]        ic_tagram_rdata1_ram;
  wire [ITAG_RAM_W-1:0]        ic_tagram_rdata2_ram;
  wire [ITAG_RAM_W-1:0]        ic_tagram_rdata3_ram;

  //
  // cache size encoding (x_size_i meaning)
  //
  // 0000 :  4kB $
  // 0001 :  8kB $
  // 0011 : 16kB $
  // 0111 : 32kB $
  // 1111 : 64kB $
  //
  // For this cache RAM implementation example, the cache size can be between 
  // 4KB and 64K (4'b1111)
  //

 `ifdef I_CACHE_SMASK0
  assign ic_size_min_o = `I_CACHE_SMASK0;
  assign ic_size_max_o = `I_CACHE_SMASK0;
 `else
  assign ic_size_min_o = 4'b0000;
  assign ic_size_max_o = 4'b1111;
 `endif

 `ifdef D_CACHE_SMASK0
  assign dc_size_min_o = `D_CACHE_SMASK0;
  assign dc_size_max_o = `D_CACHE_SMASK0;
 `else
  assign dc_size_min_o = 4'b0000;
  assign dc_size_max_o = 4'b1111;
 `endif

  // ---------------
  // clock gating
  // ---------------
  //
  heron_cell_clkgate u_heron_cell_clkgate0(
    .clk_i        (clk       ),
    .clk_enable_i (1'b0      ),
    .clk_senable_i(~se_i     ), // Stop clock when SE high
    .clk_gated_o  (ram_clk   )
  ); 
    
  // Here the outputs of the tag RAMs are zero'd where unused bits are
  // redundant for sizes other than 4K.
  assign dc_tagram_rdata0_o = (dpu_dcache_size_i == 4'b0000) ? 
         {dc_tagram_rdata0_ram[DTAG_RAM_W-1:0]} :
                              (dpu_dcache_size_i == 4'b0001) ? 
         {dc_tagram_rdata0_ram[DTAG_RAM_W-1:1], 1'b0} :
                              (dpu_dcache_size_i == 4'b0011) ? 
         {dc_tagram_rdata0_ram[DTAG_RAM_W-1:2], 2'b00} :
                              (dpu_dcache_size_i == 4'b0111) ? 
         {dc_tagram_rdata0_ram[DTAG_RAM_W-1:3], 3'b000} :
         {dc_tagram_rdata0_ram[DTAG_RAM_W-1:4], 4'b0000};
  assign dc_tagram_rdata1_o = (dpu_dcache_size_i == 4'b0000) ? 
         {dc_tagram_rdata1_ram[DTAG_RAM_W-1:0]} :
                              (dpu_dcache_size_i == 4'b0001) ? 
         {dc_tagram_rdata1_ram[DTAG_RAM_W-1:1], 1'b0} :
                              (dpu_dcache_size_i == 4'b0011) ? 
         {dc_tagram_rdata1_ram[DTAG_RAM_W-1:2], 2'b00} :
                              (dpu_dcache_size_i == 4'b0111) ? 
         {dc_tagram_rdata1_ram[DTAG_RAM_W-1:3], 3'b000} :
         {dc_tagram_rdata1_ram[DTAG_RAM_W-1:4], 4'b0000};
  assign dc_tagram_rdata2_o = (dpu_dcache_size_i == 4'b0000) ? 
         {dc_tagram_rdata2_ram[DTAG_RAM_W-1:0]} :
                              (dpu_dcache_size_i == 4'b0001) ? 
         {dc_tagram_rdata2_ram[DTAG_RAM_W-1:1], 1'b0} :
                              (dpu_dcache_size_i == 4'b0011) ? 
         {dc_tagram_rdata2_ram[DTAG_RAM_W-1:2], 2'b00} :
                              (dpu_dcache_size_i == 4'b0111) ? 
         {dc_tagram_rdata2_ram[DTAG_RAM_W-1:3], 3'b000} :
         {dc_tagram_rdata2_ram[DTAG_RAM_W-1:4], 4'b0000};
  assign dc_tagram_rdata3_o = (dpu_dcache_size_i == 4'b0000) ? 
         {dc_tagram_rdata3_ram[DTAG_RAM_W-1:0]} :
                              (dpu_dcache_size_i == 4'b0001) ? 
         {dc_tagram_rdata3_ram[DTAG_RAM_W-1:1], 1'b0} :
                              (dpu_dcache_size_i == 4'b0011) ? 
         {dc_tagram_rdata3_ram[DTAG_RAM_W-1:2], 2'b00} :
                              (dpu_dcache_size_i == 4'b0111) ? 
         {dc_tagram_rdata3_ram[DTAG_RAM_W-1:3], 3'b000} :
         {dc_tagram_rdata3_ram[DTAG_RAM_W-1:4], 4'b0000};
  assign ic_tagram_rdata0_o = (dpu_icache_size_i == 4'b0000) ? 
         {ic_tagram_rdata0_ram[ITAG_RAM_W-1:0]} :
                              (dpu_icache_size_i == 4'b0001) ? 
         {ic_tagram_rdata0_ram[ITAG_RAM_W-1:1], 1'b0} :
                              (dpu_icache_size_i == 4'b0011) ? 
         {ic_tagram_rdata0_ram[ITAG_RAM_W-1:2], 2'b00} :
                              (dpu_icache_size_i == 4'b0111) ? 
         {ic_tagram_rdata0_ram[ITAG_RAM_W-1:3], 3'b000} :
         {ic_tagram_rdata0_ram[ITAG_RAM_W-1:4], 4'b0000};
  assign ic_tagram_rdata1_o = (dpu_icache_size_i == 4'b0000) ? 
         {ic_tagram_rdata1_ram[ITAG_RAM_W-1:0]} :
                              (dpu_icache_size_i == 4'b0001) ? 
         {ic_tagram_rdata1_ram[ITAG_RAM_W-1:1], 1'b0} :
                              (dpu_icache_size_i == 4'b0011) ? 
         {ic_tagram_rdata1_ram[ITAG_RAM_W-1:2], 2'b00} :
                              (dpu_icache_size_i == 4'b0111) ? 
         {ic_tagram_rdata1_ram[ITAG_RAM_W-1:3], 3'b000} :
         {ic_tagram_rdata1_ram[ITAG_RAM_W-1:4], 4'b0000};
  assign ic_tagram_rdata2_o = (dpu_icache_size_i == 4'b0000) ? 
         {ic_tagram_rdata2_ram[ITAG_RAM_W-1:0]} :
                              (dpu_icache_size_i == 4'b0001) ? 
         {ic_tagram_rdata2_ram[ITAG_RAM_W-1:1], 1'b0} :
                              (dpu_icache_size_i == 4'b0011) ? 
         {ic_tagram_rdata2_ram[ITAG_RAM_W-1:2], 2'b00} :
                              (dpu_icache_size_i == 4'b0111) ? 
         {ic_tagram_rdata2_ram[ITAG_RAM_W-1:3], 3'b000} :
         {ic_tagram_rdata2_ram[ITAG_RAM_W-1:4], 4'b0000};
  assign ic_tagram_rdata3_o = (dpu_icache_size_i == 4'b0000) ? 
         {ic_tagram_rdata3_ram[ITAG_RAM_W-1:0]} :
                              (dpu_icache_size_i == 4'b0001) ? 
         {ic_tagram_rdata3_ram[ITAG_RAM_W-1:1], 1'b0} :
                              (dpu_icache_size_i == 4'b0011) ? 
         {ic_tagram_rdata3_ram[ITAG_RAM_W-1:2], 2'b00} :
                              (dpu_icache_size_i == 4'b0111) ? 
         {ic_tagram_rdata3_ram[ITAG_RAM_W-1:3], 3'b000} :
         {ic_tagram_rdata3_ram[ITAG_RAM_W-1:4], 4'b0000};

  assign ram_powered_o = 1'b1;


  // -------------------
  // Address masking
  // -------------------
  // The requirement on RAM integration is that if the size of RAM block used is larger than
  // the configured size (on dpu_icache_size and dpu_dcache_size), then the upper address bits
  // to tha RAMs must be tied to 0
  wire [ 8:0]                  dc_addr_mask  = {dpu_dcache_size_i, {5{1'b1}}};
  wire [ 8:0]                  ic_addr_mask  = {dpu_icache_size_i, {5{1'b1}}};
  wire [10:0]                  dc_daddr_mask = {dpu_dcache_size_i, {7{1'b1}}};
  wire [10:0]                  ic_daddr_mask = {dpu_icache_size_i, {7{1'b1}}};

  wire [ 8:0]                  dc_tagram_addr_m    = dc_tagram_addr_i   & dc_addr_mask;
  wire [10:0]                  dc_dataram_addr0_m  = dc_dataram_addr0_i & dc_daddr_mask;
  wire [10:0]                  dc_dataram_addr1_m  = dc_dataram_addr1_i & dc_daddr_mask;
  wire [10:0]                  dc_dataram_addr2_m  = dc_dataram_addr2_i & dc_daddr_mask;
  wire [10:0]                  dc_dataram_addr3_m  = dc_dataram_addr3_i & dc_daddr_mask;
  wire [ 8:0]                  dc_dirtyram_addr_m  = dc_dirtyram_addr_i & dc_addr_mask;

  wire [ 8:0]                  ic_tagram_addr_m    = ic_tagram_addr_i   & ic_addr_mask;
  wire [10:0]                  ic_dataram_addr0_m  = ic_dataram_addr0_i & ic_daddr_mask;
  wire [10:0]                  ic_dataram_addr1_m  = ic_dataram_addr1_i & ic_daddr_mask;
  wire [10:0]                  ic_dataram_addr2_m  = ic_dataram_addr2_i & ic_daddr_mask;
  wire [10:0]                  ic_dataram_addr3_m  = ic_dataram_addr3_i & ic_daddr_mask;
  
  // -------------------
  // RAMs INSTANTIATION
  // -------------------
  //
  // NOTE: The behavioural RAMs instantiated below all use active high chip enables 
  // and write enables.
  //
generate if (D_CACHE != 0 && DCACHE_ERR == 0) begin : gen_d_no_err
  // D$ Data RAM
  //  
  byte_ram #(11,4,0) u_ddata_bank0_lower
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr0_m[10:0]),
     .rd_o   (dc_dataram_rdata0_o[31:0]),
     .wd_i   (dc_dataram_wdata0_i[31:0]),
     .cs_i   (dc_dataram_en_i[0]),
     .we_i   ({dc_dataram_strb_i[3],
               dc_dataram_strb_i[2],
               dc_dataram_strb_i[1],
               dc_dataram_strb_i[0]})
     );

  byte_ram #(11,4,0) u_ddata_bank0_upper
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr0_m[10:0]),
     .rd_o   (dc_dataram_rdata0_o[63:32]),
     .wd_i   (dc_dataram_wdata0_i[63:32]),
     .cs_i   (dc_dataram_en_i[1]),
     .we_i   ({dc_dataram_strb_i[7],
               dc_dataram_strb_i[6],
               dc_dataram_strb_i[5],
               dc_dataram_strb_i[4]})
     );

  byte_ram #(11,4,0) u_ddata_bank1_lower
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr1_m[10:0]),
     .rd_o   (dc_dataram_rdata1_o[31:0]),
     .wd_i   (dc_dataram_wdata1_i[31:0]),
     .cs_i   (dc_dataram_en_i[2]),
     .we_i   ({dc_dataram_strb_i[3],
               dc_dataram_strb_i[2],
               dc_dataram_strb_i[1],
               dc_dataram_strb_i[0]})
     );

  byte_ram #(11,4,0) u_ddata_bank1_upper
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr1_m[10:0]),
     .rd_o   (dc_dataram_rdata1_o[63:32]),
     .wd_i   (dc_dataram_wdata1_i[63:32]),
     .cs_i   (dc_dataram_en_i[3]),
     .we_i   ({dc_dataram_strb_i[7],
               dc_dataram_strb_i[6],
               dc_dataram_strb_i[5],
               dc_dataram_strb_i[4]})
     );

  byte_ram #(11,4,0) u_ddata_bank2_lower
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr2_m[10:0]),
     .rd_o   (dc_dataram_rdata2_o[31:0]),
     .wd_i   (dc_dataram_wdata2_i[31:0]),
     .cs_i   (dc_dataram_en_i[4]),
     .we_i   ({dc_dataram_strb_i[3],
               dc_dataram_strb_i[2],
               dc_dataram_strb_i[1],
               dc_dataram_strb_i[0]})
     );

  byte_ram #(11,4,0) u_ddata_bank2_upper
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr2_m[10:0]),
     .rd_o   (dc_dataram_rdata2_o[63:32]),
     .wd_i   (dc_dataram_wdata2_i[63:32]),
     .cs_i   (dc_dataram_en_i[5]),
     .we_i   ({dc_dataram_strb_i[7],
               dc_dataram_strb_i[6],
               dc_dataram_strb_i[5],
               dc_dataram_strb_i[4]})
     );

  byte_ram #(11,4,0) u_ddata_bank3_lower
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr3_m[10:0]),
     .rd_o   (dc_dataram_rdata3_o[31:0]),
     .wd_i   (dc_dataram_wdata3_i[31:0]),
     .cs_i   (dc_dataram_en_i[6]),
     .we_i   ({dc_dataram_strb_i[3],
               dc_dataram_strb_i[2],
               dc_dataram_strb_i[1],
               dc_dataram_strb_i[0]})
     );

  byte_ram #(11,4,0) u_ddata_bank3_upper
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr3_m[10:0]),
     .rd_o   (dc_dataram_rdata3_o[63:32]),
     .wd_i   (dc_dataram_wdata3_i[63:32]),
     .cs_i   (dc_dataram_en_i[7]),
     .we_i   ({dc_dataram_strb_i[7],
               dc_dataram_strb_i[6],
               dc_dataram_strb_i[5],
               dc_dataram_strb_i[4]})
     );

  // D$ Tag RAM
  //
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(DTAG_RAM_W)) u_dtag_ram0 
    (.clk    (ram_clk),
     .addr_i (dc_tagram_addr_m[8:0]),
     .rd_o   (dc_tagram_rdata0_ram),
     .wd_i   (dc_tagram_wdata_i),
     .cs_i   (dc_tagram_en_i[0] ),
     .we_i   ({DTAG_RAM_W{dc_tagram_wr_i}})
     );                

  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(DTAG_RAM_W)) u_dtag_ram1
    (.clk    (ram_clk),
     .addr_i (dc_tagram_addr_m[8:0]),
     .rd_o   (dc_tagram_rdata1_ram),
     .wd_i   (dc_tagram_wdata_i),
     .cs_i   (dc_tagram_en_i[1] ),
     .we_i   ({DTAG_RAM_W{dc_tagram_wr_i}})
     );                       
  
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(DTAG_RAM_W)) u_dtag_ram2
    (.clk    (ram_clk),
     .addr_i (dc_tagram_addr_m[8:0]),
     .rd_o   (dc_tagram_rdata2_ram),
     .wd_i   (dc_tagram_wdata_i),
     .cs_i   (dc_tagram_en_i[2] ),
     .we_i   ({DTAG_RAM_W{dc_tagram_wr_i}})
     );   
  
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(DTAG_RAM_W)) u_dtag_ram3
    (.clk    (ram_clk),
     .addr_i (dc_tagram_addr_m[8:0]),
     .rd_o   (dc_tagram_rdata3_ram),
     .wd_i   (dc_tagram_wdata_i),
     .cs_i   (dc_tagram_en_i[3] ),
     .we_i   ({DTAG_RAM_W{dc_tagram_wr_i}})
     );

  
  // D$ Dirty RAM
  //
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(DDIRTY_RAM_W)) u_ddirty_ram
    (
     .clk    (ram_clk),
     .addr_i (dc_dirtyram_addr_m[8:0]),
     .rd_o   (dc_dirtyram_rdata_o),
     .wd_i   (dc_dirtyram_wdata_i),
     .cs_i   (dc_dirtyram_en_i),
     .we_i   (dc_dirtyram_bit_en_i & {DDIRTY_RAM_W{dc_dirtyram_wr_i}})
     );


end endgenerate

generate if (D_CACHE != 0 && DCACHE_ERR == 1) begin : gen_d_with_par
  // D$ Data RAM
  //  
  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(36)) u_ddata_bank0_lower
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr0_m[10:0]),
     .rd_o   ({dc_dataram_rdata0_o[35], dc_dataram_rdata0_o[31:24],  
               dc_dataram_rdata0_o[34], dc_dataram_rdata0_o[23:16],
               dc_dataram_rdata0_o[33], dc_dataram_rdata0_o[15:8],
               dc_dataram_rdata0_o[32], dc_dataram_rdata0_o[7:0]}),
     .wd_i   ({dc_dataram_wdata0_i[35], dc_dataram_wdata0_i[31:24],
               dc_dataram_wdata0_i[34], dc_dataram_wdata0_i[23:16],
               dc_dataram_wdata0_i[33], dc_dataram_wdata0_i[15:8],
               dc_dataram_wdata0_i[32], dc_dataram_wdata0_i[7:0]}),
     .cs_i   (dc_dataram_en_i[0]),
     .we_i   ({{9{(dc_dataram_strb_i[3])}},
               {9{(dc_dataram_strb_i[2])}},
               {9{(dc_dataram_strb_i[1])}},
               {9{(dc_dataram_strb_i[0])}}})
     );

  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(36)) u_ddata_bank0_upper
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr0_m[10:0]),
     .rd_o   ({dc_dataram_rdata0_o[71], dc_dataram_rdata0_o[67:60],  
               dc_dataram_rdata0_o[70], dc_dataram_rdata0_o[59:52],
               dc_dataram_rdata0_o[69], dc_dataram_rdata0_o[51:44],
               dc_dataram_rdata0_o[68], dc_dataram_rdata0_o[43:36]}),
     .wd_i   ({dc_dataram_wdata0_i[71], dc_dataram_wdata0_i[67:60],
               dc_dataram_wdata0_i[70], dc_dataram_wdata0_i[59:52],
               dc_dataram_wdata0_i[69], dc_dataram_wdata0_i[51:44],
               dc_dataram_wdata0_i[68], dc_dataram_wdata0_i[43:36]}),
     .cs_i   (dc_dataram_en_i[1]),
     .we_i   ({{9{(dc_dataram_strb_i[7])}},
               {9{(dc_dataram_strb_i[6])}},
               {9{(dc_dataram_strb_i[5])}},
               {9{(dc_dataram_strb_i[4])}}})
     );

  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(36)) u_ddata_bank1_lower
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr1_m[10:0]),
     .rd_o   ({dc_dataram_rdata1_o[35], dc_dataram_rdata1_o[31:24],  
               dc_dataram_rdata1_o[34], dc_dataram_rdata1_o[23:16],
               dc_dataram_rdata1_o[33], dc_dataram_rdata1_o[15:8],
               dc_dataram_rdata1_o[32], dc_dataram_rdata1_o[7:0]}),
     .wd_i   ({dc_dataram_wdata1_i[35], dc_dataram_wdata1_i[31:24],
               dc_dataram_wdata1_i[34], dc_dataram_wdata1_i[23:16],
               dc_dataram_wdata1_i[33], dc_dataram_wdata1_i[15:8],
               dc_dataram_wdata1_i[32], dc_dataram_wdata1_i[7:0]}),
     .cs_i   (dc_dataram_en_i[2]),
     .we_i   ({{9{(dc_dataram_strb_i[3])}},
               {9{(dc_dataram_strb_i[2])}},
               {9{(dc_dataram_strb_i[1])}},
               {9{(dc_dataram_strb_i[0])}}})
     );

  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(36)) u_ddata_bank1_upper
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr1_m[10:0]),
     .rd_o   ({dc_dataram_rdata1_o[71], dc_dataram_rdata1_o[67:60],  
               dc_dataram_rdata1_o[70], dc_dataram_rdata1_o[59:52],
               dc_dataram_rdata1_o[69], dc_dataram_rdata1_o[51:44],
               dc_dataram_rdata1_o[68], dc_dataram_rdata1_o[43:36]}),
     .wd_i   ({dc_dataram_wdata1_i[71], dc_dataram_wdata1_i[67:60],
               dc_dataram_wdata1_i[70], dc_dataram_wdata1_i[59:52],
               dc_dataram_wdata1_i[69], dc_dataram_wdata1_i[51:44],
               dc_dataram_wdata1_i[68], dc_dataram_wdata1_i[43:36]}),
     .cs_i   (dc_dataram_en_i[3]),
     .we_i   ({{9{(dc_dataram_strb_i[7])}},
               {9{(dc_dataram_strb_i[6])}},
               {9{(dc_dataram_strb_i[5])}},
               {9{(dc_dataram_strb_i[4])}}})
     );

  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(36)) u_ddata_bank2_lower
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr2_m[10:0]),
     .rd_o   ({dc_dataram_rdata2_o[35], dc_dataram_rdata2_o[31:24],  
               dc_dataram_rdata2_o[34], dc_dataram_rdata2_o[23:16],
               dc_dataram_rdata2_o[33], dc_dataram_rdata2_o[15:8],
               dc_dataram_rdata2_o[32], dc_dataram_rdata2_o[7:0]}),
     .wd_i   ({dc_dataram_wdata2_i[35], dc_dataram_wdata2_i[31:24],
               dc_dataram_wdata2_i[34], dc_dataram_wdata2_i[23:16],
               dc_dataram_wdata2_i[33], dc_dataram_wdata2_i[15:8],
               dc_dataram_wdata2_i[32], dc_dataram_wdata2_i[7:0]}),
     .cs_i   (dc_dataram_en_i[4]),
     .we_i   ({{9{(dc_dataram_strb_i[3])}},
               {9{(dc_dataram_strb_i[2])}},
               {9{(dc_dataram_strb_i[1])}},
               {9{(dc_dataram_strb_i[0])}}})
     );

  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(36)) u_ddata_bank2_upper
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr2_m[10:0]),
     .rd_o   ({dc_dataram_rdata2_o[71], dc_dataram_rdata2_o[67:60],  
               dc_dataram_rdata2_o[70], dc_dataram_rdata2_o[59:52],
               dc_dataram_rdata2_o[69], dc_dataram_rdata2_o[51:44],
               dc_dataram_rdata2_o[68], dc_dataram_rdata2_o[43:36]}),
     .wd_i   ({dc_dataram_wdata2_i[71], dc_dataram_wdata2_i[67:60],
               dc_dataram_wdata2_i[70], dc_dataram_wdata2_i[59:52],
               dc_dataram_wdata2_i[69], dc_dataram_wdata2_i[51:44],
               dc_dataram_wdata2_i[68], dc_dataram_wdata2_i[43:36]}),
     .cs_i   (dc_dataram_en_i[5]),
     .we_i   ({{9{(dc_dataram_strb_i[7])}},
               {9{(dc_dataram_strb_i[6])}},
               {9{(dc_dataram_strb_i[5])}},
               {9{(dc_dataram_strb_i[4])}}})
     );

  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(36)) u_ddata_bank3_lower
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr3_m[10:0]),
     .rd_o   ({dc_dataram_rdata3_o[35], dc_dataram_rdata3_o[31:24],  
               dc_dataram_rdata3_o[34], dc_dataram_rdata3_o[23:16],
               dc_dataram_rdata3_o[33], dc_dataram_rdata3_o[15:8],
               dc_dataram_rdata3_o[32], dc_dataram_rdata3_o[7:0]}),
     .wd_i   ({dc_dataram_wdata3_i[35], dc_dataram_wdata3_i[31:24],
               dc_dataram_wdata3_i[34], dc_dataram_wdata3_i[23:16],
               dc_dataram_wdata3_i[33], dc_dataram_wdata3_i[15:8],
               dc_dataram_wdata3_i[32], dc_dataram_wdata3_i[7:0]}),
     .cs_i   (dc_dataram_en_i[6]),
     .we_i   ({{9{(dc_dataram_strb_i[3])}},
               {9{(dc_dataram_strb_i[2])}},
               {9{(dc_dataram_strb_i[1])}},
               {9{(dc_dataram_strb_i[0])}}})
     );

  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(36)) u_ddata_bank3_upper
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr3_m[10:0]),
     .rd_o   ({dc_dataram_rdata3_o[71], dc_dataram_rdata3_o[67:60],  
               dc_dataram_rdata3_o[70], dc_dataram_rdata3_o[59:52],
               dc_dataram_rdata3_o[69], dc_dataram_rdata3_o[51:44],
               dc_dataram_rdata3_o[68], dc_dataram_rdata3_o[43:36]}),
     .wd_i   ({dc_dataram_wdata3_i[71], dc_dataram_wdata3_i[67:60],
               dc_dataram_wdata3_i[70], dc_dataram_wdata3_i[59:52],
               dc_dataram_wdata3_i[69], dc_dataram_wdata3_i[51:44],
               dc_dataram_wdata3_i[68], dc_dataram_wdata3_i[43:36]}),
     .cs_i   (dc_dataram_en_i[7]),
     .we_i   ({{9{(dc_dataram_strb_i[7])}},
               {9{(dc_dataram_strb_i[6])}},
               {9{(dc_dataram_strb_i[5])}},
               {9{(dc_dataram_strb_i[4])}}})
     );

  // D$ Tag RAM
  //
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(DTAG_RAM_W)) u_dtag_ram0 
    (.clk    (ram_clk),
     .addr_i (dc_tagram_addr_m[8:0]),
     .rd_o   (dc_tagram_rdata0_ram),
     .wd_i   (dc_tagram_wdata_i),
     .cs_i   (dc_tagram_en_i[0] ),
     .we_i   ({DTAG_RAM_W{dc_tagram_wr_i}})
     );                

  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(DTAG_RAM_W)) u_dtag_ram1
    (.clk    (ram_clk),
     .addr_i (dc_tagram_addr_m[8:0]),
     .rd_o   (dc_tagram_rdata1_ram),
     .wd_i   (dc_tagram_wdata_i),
     .cs_i   (dc_tagram_en_i[1] ),
     .we_i   ({DTAG_RAM_W{dc_tagram_wr_i}})
     );                       
  
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(DTAG_RAM_W)) u_dtag_ram2
    (.clk    (ram_clk),
     .addr_i (dc_tagram_addr_m[8:0]),
     .rd_o   (dc_tagram_rdata2_ram),
     .wd_i   (dc_tagram_wdata_i),
     .cs_i   (dc_tagram_en_i[2] ),
     .we_i   ({DTAG_RAM_W{dc_tagram_wr_i}})
     );   
  
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(DTAG_RAM_W)) u_dtag_ram3
    (.clk    (ram_clk),
     .addr_i (dc_tagram_addr_m[8:0]),
     .rd_o   (dc_tagram_rdata3_ram),
     .wd_i   (dc_tagram_wdata_i),
     .cs_i   (dc_tagram_en_i[3] ),
     .we_i   ({DTAG_RAM_W{dc_tagram_wr_i}})
     );

  // D$ Dirty RAM
  //
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(DDIRTY_RAM_W)) u_ddirty_ram
    (
     .clk    (ram_clk),
     .addr_i (dc_dirtyram_addr_m[8:0]),
     .rd_o   (dc_dirtyram_rdata_o),
     .wd_i   (dc_dirtyram_wdata_i[DDIRTY_RAM_W-1:0]),
     .cs_i   (dc_dirtyram_en_i),
     .we_i   (dc_dirtyram_bit_en_i & {DDIRTY_RAM_W{dc_dirtyram_wr_i}})
     );


end endgenerate

generate if (D_CACHE != 0 && DCACHE_ERR == 2) begin : gen_d_with_err
  // D$ Data RAM
  //  
  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(39)) u_ddata_bank0_lower
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr0_m[10:0]),
     .rd_o   (dc_dataram_rdata0_o[38:0]),
     .wd_i   (dc_dataram_wdata0_i[38:0]),
     .cs_i   (dc_dataram_en_i[0]),
     .we_i   ({{7{(dc_dataram_strb_i[8])}},
               {8{(dc_dataram_strb_i[3])}},
               {8{(dc_dataram_strb_i[2])}},
               {8{(dc_dataram_strb_i[1])}},
               {8{(dc_dataram_strb_i[0])}}})
     );

  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(39)) u_ddata_bank0_upper
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr0_m[10:0]),
     .rd_o   (dc_dataram_rdata0_o[77:39]),
     .wd_i   (dc_dataram_wdata0_i[77:39]),
     .cs_i   (dc_dataram_en_i[1]),
     .we_i   ({{7{(dc_dataram_strb_i[9])}},
               {8{(dc_dataram_strb_i[7])}},
               {8{(dc_dataram_strb_i[6])}},
               {8{(dc_dataram_strb_i[5])}},
               {8{(dc_dataram_strb_i[4])}}})
     );

  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(39)) u_ddata_bank1_lower
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr1_m[10:0]),
     .rd_o   (dc_dataram_rdata1_o[38:0]),
     .wd_i   (dc_dataram_wdata1_i[38:0]),
     .cs_i   (dc_dataram_en_i[2]),
     .we_i   ({{7{(dc_dataram_strb_i[8])}},
               {8{(dc_dataram_strb_i[3])}},
               {8{(dc_dataram_strb_i[2])}},
               {8{(dc_dataram_strb_i[1])}},
               {8{(dc_dataram_strb_i[0])}}})
     );

  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(39)) u_ddata_bank1_upper
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr1_m[10:0]),
     .rd_o   (dc_dataram_rdata1_o[77:39]),
     .wd_i   (dc_dataram_wdata1_i[77:39]),
     .cs_i   (dc_dataram_en_i[3]),
     .we_i   ({{7{(dc_dataram_strb_i[9])}},
               {8{(dc_dataram_strb_i[7])}},
               {8{(dc_dataram_strb_i[6])}},
               {8{(dc_dataram_strb_i[5])}},
               {8{(dc_dataram_strb_i[4])}}})
     );

  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(39)) u_ddata_bank2_lower
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr2_m[10:0]),
     .rd_o   (dc_dataram_rdata2_o[38:0]),
     .wd_i   (dc_dataram_wdata2_i[38:0]),
     .cs_i   (dc_dataram_en_i[4]),
     .we_i   ({{7{(dc_dataram_strb_i[8])}},
               {8{(dc_dataram_strb_i[3])}},
               {8{(dc_dataram_strb_i[2])}},
               {8{(dc_dataram_strb_i[1])}},
               {8{(dc_dataram_strb_i[0])}}})
     );

  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(39)) u_ddata_bank2_upper
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr2_m[10:0]),
     .rd_o   (dc_dataram_rdata2_o[77:39]),
     .wd_i   (dc_dataram_wdata2_i[77:39]),
     .cs_i   (dc_dataram_en_i[5]),
     .we_i   ({{7{(dc_dataram_strb_i[9])}},
               {8{(dc_dataram_strb_i[7])}},
               {8{(dc_dataram_strb_i[6])}},
               {8{(dc_dataram_strb_i[5])}},
               {8{(dc_dataram_strb_i[4])}}})
     );

  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(39)) u_ddata_bank3_lower
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr3_m[10:0]),
     .rd_o   (dc_dataram_rdata3_o[38:0]),
     .wd_i   (dc_dataram_wdata3_i[38:0]),
     .cs_i   (dc_dataram_en_i[6]),
     .we_i   ({{7{(dc_dataram_strb_i[8])}},
               {8{(dc_dataram_strb_i[3])}},
               {8{(dc_dataram_strb_i[2])}},
               {8{(dc_dataram_strb_i[1])}},
               {8{(dc_dataram_strb_i[0])}}})
     );

  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(39)) u_ddata_bank3_upper
    (.clk    (ram_clk),
     .addr_i (dc_dataram_addr3_m[10:0]),
     .rd_o   (dc_dataram_rdata3_o[77:39]),
     .wd_i   (dc_dataram_wdata3_i[77:39]),
     .cs_i   (dc_dataram_en_i[7]),
     .we_i   ({{7{(dc_dataram_strb_i[9])}},
               {8{(dc_dataram_strb_i[7])}},
               {8{(dc_dataram_strb_i[6])}},
               {8{(dc_dataram_strb_i[5])}},
               {8{(dc_dataram_strb_i[4])}}})
     );

  // D$ Tag RAM
  //
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(DTAG_RAM_W)) u_dtag_ram0 
    (.clk    (ram_clk),
     .addr_i (dc_tagram_addr_m[8:0]),
     .rd_o   (dc_tagram_rdata0_ram),
     .wd_i   (dc_tagram_wdata_i),
     .cs_i   (dc_tagram_en_i[0] ),
     .we_i   ({DTAG_RAM_W{dc_tagram_wr_i}})
     );                

  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(DTAG_RAM_W)) u_dtag_ram1
    (.clk    (ram_clk),
     .addr_i (dc_tagram_addr_m[8:0]),
     .rd_o   (dc_tagram_rdata1_ram),
     .wd_i   (dc_tagram_wdata_i),
     .cs_i   (dc_tagram_en_i[1] ),
     .we_i   ({DTAG_RAM_W{dc_tagram_wr_i}})
     );                       
  
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(DTAG_RAM_W)) u_dtag_ram2
    (.clk    (ram_clk),
     .addr_i (dc_tagram_addr_m[8:0]),
     .rd_o   (dc_tagram_rdata2_ram),
     .wd_i   (dc_tagram_wdata_i),
     .cs_i   (dc_tagram_en_i[2] ),
     .we_i   ({DTAG_RAM_W{dc_tagram_wr_i}})
     );   
  
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(DTAG_RAM_W)) u_dtag_ram3
    (.clk    (ram_clk),
     .addr_i (dc_tagram_addr_m[8:0]),
     .rd_o   (dc_tagram_rdata3_ram),
     .wd_i   (dc_tagram_wdata_i),
     .cs_i   (dc_tagram_en_i[3] ),
     .we_i   ({DTAG_RAM_W{dc_tagram_wr_i}})
     );

  
  // D$ Dirty RAM
  //
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(DDIRTY_RAM_W)) u_ddirty_ram
    (
     .clk    (ram_clk),
     .addr_i (dc_dirtyram_addr_m[8:0]),
     .rd_o   (dc_dirtyram_rdata_o),
     .wd_i   (dc_dirtyram_wdata_i[DDIRTY_RAM_W-1:0]),
     .cs_i   (dc_dirtyram_en_i),
     .we_i   (dc_dirtyram_bit_en_i & {DDIRTY_RAM_W{dc_dirtyram_wr_i}})
     );


end endgenerate

generate if (D_CACHE == 0) begin    : gen_no_d

   assign dc_dirtyram_rdata_o = 12'b000000000000;
   assign dc_tagram_rdata0_o = 23'b00000000000000000000000;
   assign dc_tagram_rdata1_o = 23'b00000000000000000000000;
   assign dc_tagram_rdata2_o = 23'b00000000000000000000000;
   assign dc_tagram_rdata3_o = 23'b00000000000000000000000;
   assign dc_dataram_rdata0_o = 64'b0000000000000000000000000000000000000000000000000000000000000000;
   assign dc_dataram_rdata1_o = 64'b0000000000000000000000000000000000000000000000000000000000000000;
   assign dc_dataram_rdata2_o = 64'b0000000000000000000000000000000000000000000000000000000000000000;
   assign dc_dataram_rdata3_o = 64'b0000000000000000000000000000000000000000000000000000000000000000;
end endgenerate


generate if (I_CACHE != 0 && ICACHE_ERR == 0) begin : gen_i_no_err
  // I$ Data RAM
  //
    byte_ram #(11,8,0) u_idata_bank0
      (.clk    (ram_clk),
       .addr_i (ic_dataram_addr0_m[10:0]),
       .rd_o   (ic_dataram_rdata0_o[63:0]),
       .wd_i   (ic_dataram_wdata0_i[63:0]),
       .cs_i   (ic_dataram_en_i[0]),
       .we_i   ({8{ic_dataram_wr_i}})
       );
  
    byte_ram #(11,8,0) u_idata_bank1
      (.clk    (ram_clk),
       .addr_i (ic_dataram_addr1_m[10:0]),
       .rd_o   (ic_dataram_rdata1_o[63:0]),
       .wd_i   (ic_dataram_wdata1_i[63:0]),
       .cs_i   (ic_dataram_en_i[2]),
       .we_i   ({8{ic_dataram_wr_i}})
       );

    byte_ram #(11,8,0) u_idata_bank2
      (.clk    (ram_clk),
       .addr_i (ic_dataram_addr2_m[10:0]),
       .rd_o   (ic_dataram_rdata2_o[63:0]),
       .wd_i   (ic_dataram_wdata2_i[63:0]),
       .cs_i   (ic_dataram_en_i[4]),
       .we_i   ({8{ic_dataram_wr_i}})
       );

    byte_ram #(11,8,0) u_idata_bank3
      (.clk    (ram_clk),
       .addr_i (ic_dataram_addr3_i[10:0]),
       .rd_o   (ic_dataram_rdata3_o[63:0]),
       .wd_i   (ic_dataram_wdata3_i[63:0]),
       .cs_i   (ic_dataram_en_i[6]),
       .we_i   ({8{ic_dataram_wr_i}})
       );

  // I$ Tag RAM
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(ITAG_RAM_W)) u_itag_ram0 
    (.clk    (ram_clk),
     .addr_i (ic_tagram_addr_m[8:0]),
     .rd_o   (ic_tagram_rdata0_ram),
     .wd_i   (ic_tagram_wdata_i),
     .cs_i   (ic_tagram_en_i[0] ),
     .we_i   ({ITAG_RAM_W{ic_tagram_wr_i}})
     );                
  
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(ITAG_RAM_W)) u_itag_ram1 
    (.clk    (ram_clk),
     .addr_i (ic_tagram_addr_m[8:0]),
     .rd_o   (ic_tagram_rdata1_ram),
     .wd_i   (ic_tagram_wdata_i),
     .cs_i   (ic_tagram_en_i[1] ),
     .we_i   ({ITAG_RAM_W{ic_tagram_wr_i}})
     );                
  
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(ITAG_RAM_W)) u_itag_ram2 
    (.clk    (ram_clk),
     .addr_i (ic_tagram_addr_m[8:0]),
     .rd_o   (ic_tagram_rdata2_ram),
     .wd_i   (ic_tagram_wdata_i),
     .cs_i   (ic_tagram_en_i[2] ),
     .we_i   ({ITAG_RAM_W{ic_tagram_wr_i}})
     );                
  
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(ITAG_RAM_W)) u_itag_ram3 
    (.clk    (ram_clk),
     .addr_i (ic_tagram_addr_m[8:0]),
     .rd_o   (ic_tagram_rdata3_ram),
     .wd_i   (ic_tagram_wdata_i),
     .cs_i   (ic_tagram_en_i[3] ),
     .we_i   ({ITAG_RAM_W{ic_tagram_wr_i}})
     );                


end endgenerate

generate if (I_CACHE != 0 && ICACHE_ERR == 1) begin : gen_i_with_par
  // I$ Data RAM
  //
  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(72)) u_idata_bank0
      (.clk    (ram_clk),
       .addr_i (ic_dataram_addr0_m[10:0]),
     .rd_o   ({ic_dataram_rdata0_o[71], ic_dataram_rdata0_o[67:60],
               ic_dataram_rdata0_o[70], ic_dataram_rdata0_o[59:52],
               ic_dataram_rdata0_o[69], ic_dataram_rdata0_o[51:44],
               ic_dataram_rdata0_o[68], ic_dataram_rdata0_o[43:36],
               ic_dataram_rdata0_o[35], ic_dataram_rdata0_o[31:24],
               ic_dataram_rdata0_o[34], ic_dataram_rdata0_o[23:16],
               ic_dataram_rdata0_o[33], ic_dataram_rdata0_o[15: 8],
               ic_dataram_rdata0_o[32], ic_dataram_rdata0_o[ 7: 0]}),
     .wd_i   ({ic_dataram_wdata0_i[71], ic_dataram_wdata0_i[67:60],
               ic_dataram_wdata0_i[70], ic_dataram_wdata0_i[59:52],
               ic_dataram_wdata0_i[69], ic_dataram_wdata0_i[51:44],
               ic_dataram_wdata0_i[68], ic_dataram_wdata0_i[43:36],
               ic_dataram_wdata0_i[35], ic_dataram_wdata0_i[31:24],
               ic_dataram_wdata0_i[34], ic_dataram_wdata0_i[23:16],
               ic_dataram_wdata0_i[33], ic_dataram_wdata0_i[15: 8],
               ic_dataram_wdata0_i[32], ic_dataram_wdata0_i[ 7: 0]}),
       .cs_i   (ic_dataram_en_i[0]),
       .we_i   ({72{ic_dataram_wr_i}})
       );

  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(72)) u_idata_bank1
      (.clk    (ram_clk),
       .addr_i (ic_dataram_addr1_m[10:0]),
     .rd_o   ({ic_dataram_rdata1_o[71], ic_dataram_rdata1_o[67:60],
               ic_dataram_rdata1_o[70], ic_dataram_rdata1_o[59:52],
               ic_dataram_rdata1_o[69], ic_dataram_rdata1_o[51:44],
               ic_dataram_rdata1_o[68], ic_dataram_rdata1_o[43:36],
               ic_dataram_rdata1_o[35], ic_dataram_rdata1_o[31:24],
               ic_dataram_rdata1_o[34], ic_dataram_rdata1_o[23:16],
               ic_dataram_rdata1_o[33], ic_dataram_rdata1_o[15: 8],
               ic_dataram_rdata1_o[32], ic_dataram_rdata1_o[ 7: 0]}),
     .wd_i   ({ic_dataram_wdata1_i[71], ic_dataram_wdata1_i[67:60],
               ic_dataram_wdata1_i[70], ic_dataram_wdata1_i[59:52],
               ic_dataram_wdata1_i[69], ic_dataram_wdata1_i[51:44],
               ic_dataram_wdata1_i[68], ic_dataram_wdata1_i[43:36],
               ic_dataram_wdata1_i[35], ic_dataram_wdata1_i[31:24],
               ic_dataram_wdata1_i[34], ic_dataram_wdata1_i[23:16],
               ic_dataram_wdata1_i[33], ic_dataram_wdata1_i[15: 8],
               ic_dataram_wdata1_i[32], ic_dataram_wdata1_i[ 7: 0]}),
       .cs_i   (ic_dataram_en_i[2]),
       .we_i   ({72{ic_dataram_wr_i}})
       );

  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(72)) u_idata_bank2
    (.clk    (ram_clk),
     .addr_i (ic_dataram_addr2_m[10:0]),
     .rd_o   ({ic_dataram_rdata2_o[71], ic_dataram_rdata2_o[67:60],
               ic_dataram_rdata2_o[70], ic_dataram_rdata2_o[59:52],
               ic_dataram_rdata2_o[69], ic_dataram_rdata2_o[51:44],
               ic_dataram_rdata2_o[68], ic_dataram_rdata2_o[43:36],
               ic_dataram_rdata2_o[35], ic_dataram_rdata2_o[31:24],
               ic_dataram_rdata2_o[34], ic_dataram_rdata2_o[23:16],
               ic_dataram_rdata2_o[33], ic_dataram_rdata2_o[15: 8],
               ic_dataram_rdata2_o[32], ic_dataram_rdata2_o[ 7: 0]}),
     .wd_i   ({ic_dataram_wdata2_i[71], ic_dataram_wdata2_i[67:60],
               ic_dataram_wdata2_i[70], ic_dataram_wdata2_i[59:52],
               ic_dataram_wdata2_i[69], ic_dataram_wdata2_i[51:44],
               ic_dataram_wdata2_i[68], ic_dataram_wdata2_i[43:36],
               ic_dataram_wdata2_i[35], ic_dataram_wdata2_i[31:24],
               ic_dataram_wdata2_i[34], ic_dataram_wdata2_i[23:16],
               ic_dataram_wdata2_i[33], ic_dataram_wdata2_i[15: 8],
               ic_dataram_wdata2_i[32], ic_dataram_wdata2_i[ 7: 0]}),
     .cs_i   (ic_dataram_en_i[4]),
     .we_i   ({72{ic_dataram_wr_i}})
     );

  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(72)) u_idata_bank3
    (.clk    (ram_clk),
     .addr_i (ic_dataram_addr3_m[10:0]),
     .rd_o   ({ic_dataram_rdata3_o[71], ic_dataram_rdata3_o[67:60],
               ic_dataram_rdata3_o[70], ic_dataram_rdata3_o[59:52],
               ic_dataram_rdata3_o[69], ic_dataram_rdata3_o[51:44],
               ic_dataram_rdata3_o[68], ic_dataram_rdata3_o[43:36],
               ic_dataram_rdata3_o[35], ic_dataram_rdata3_o[31:24],
               ic_dataram_rdata3_o[34], ic_dataram_rdata3_o[23:16],
               ic_dataram_rdata3_o[33], ic_dataram_rdata3_o[15: 8],
               ic_dataram_rdata3_o[32], ic_dataram_rdata3_o[ 7: 0]}),
     .wd_i   ({ic_dataram_wdata3_i[71], ic_dataram_wdata3_i[67:60],
               ic_dataram_wdata3_i[70], ic_dataram_wdata3_i[59:52],
               ic_dataram_wdata3_i[69], ic_dataram_wdata3_i[51:44],
               ic_dataram_wdata3_i[68], ic_dataram_wdata3_i[43:36],
               ic_dataram_wdata3_i[35], ic_dataram_wdata3_i[31:24],
               ic_dataram_wdata3_i[34], ic_dataram_wdata3_i[23:16],
               ic_dataram_wdata3_i[33], ic_dataram_wdata3_i[15: 8],
               ic_dataram_wdata3_i[32], ic_dataram_wdata3_i[ 7: 0]}),
     .cs_i   (ic_dataram_en_i[6]),
     .we_i   ({72{ic_dataram_wr_i}})
     );

   // I$ Tag RAM
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(ITAG_RAM_W)) u_itag_ram0 
    (.clk    (ram_clk),
     .addr_i (ic_tagram_addr_m[8:0]),
     .rd_o   (ic_tagram_rdata0_ram),
     .wd_i   (ic_tagram_wdata_i),
     .cs_i   (ic_tagram_en_i[0] ),
     .we_i   ({ITAG_RAM_W{ic_tagram_wr_i}})
     );                
  
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(ITAG_RAM_W)) u_itag_ram1 
    (.clk    (ram_clk),
     .addr_i (ic_tagram_addr_m[8:0]),
     .rd_o   (ic_tagram_rdata1_ram),
     .wd_i   (ic_tagram_wdata_i),
     .cs_i   (ic_tagram_en_i[1] ),
     .we_i   ({ITAG_RAM_W{ic_tagram_wr_i}})
     );                
  
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(ITAG_RAM_W)) u_itag_ram2 
    (.clk    (ram_clk),
     .addr_i (ic_tagram_addr_m[8:0]),
     .rd_o   (ic_tagram_rdata2_ram),
     .wd_i   (ic_tagram_wdata_i),
     .cs_i   (ic_tagram_en_i[2] ),
     .we_i   ({ITAG_RAM_W{ic_tagram_wr_i}})
     );                
  
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(ITAG_RAM_W)) u_itag_ram3 
    (.clk    (ram_clk),
     .addr_i (ic_tagram_addr_m[8:0]),
     .rd_o   (ic_tagram_rdata3_ram),
     .wd_i   (ic_tagram_wdata_i),
     .cs_i   (ic_tagram_en_i[3] ),
     .we_i   ({ITAG_RAM_W{ic_tagram_wr_i}})
     );                


end endgenerate

generate if (I_CACHE != 0 && ICACHE_ERR == 2) begin : gen_i_with_err
  // I$ Data RAM
  //
  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(72)) u_idata_bank0
      (.clk    (ram_clk),
       .addr_i (ic_dataram_addr0_m[10:0]),
       .rd_o   (ic_dataram_rdata0_o[71:0]),
       .wd_i   (ic_dataram_wdata0_i[71:0]),
       .cs_i   (ic_dataram_en_i[0]),
       .we_i   ({72{ic_dataram_wr_i}})
       );

  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(72)) u_idata_bank1_lower
    (.clk    (ram_clk),
     .addr_i (ic_dataram_addr1_m[10:0]),
     .rd_o   (ic_dataram_rdata1_o[71:0]),
     .wd_i   (ic_dataram_wdata1_i[71:0]),
     .cs_i   (ic_dataram_en_i[2]),
     .we_i   ({72{ic_dataram_wr_i}})
     );

  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(72)) u_idata_bank2_lower
    (.clk    (ram_clk),
     .addr_i (ic_dataram_addr2_m[10:0]),
     .rd_o   (ic_dataram_rdata2_o[71:0]),
     .wd_i   (ic_dataram_wdata2_i[71:0]),
     .cs_i   (ic_dataram_en_i[4]),
     .we_i   ({72{ic_dataram_wr_i}})
     );

  spram_we #(.ADDR_WIDTH(11),.DATA_WIDTH(72)) u_idata_bank3
    (.clk    (ram_clk),
     .addr_i (ic_dataram_addr3_m[10:0]),
     .rd_o   (ic_dataram_rdata3_o[71:0]),
     .wd_i   (ic_dataram_wdata3_i[71:0]),
     .cs_i   (ic_dataram_en_i[6]),
     .we_i   ({72{ic_dataram_wr_i}})
     );

  // I$ Tag RAM
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(ITAG_RAM_W)) u_itag_ram0 
    (.clk    (ram_clk),
     .addr_i (ic_tagram_addr_m[8:0]),
     .rd_o   (ic_tagram_rdata0_ram),
     .wd_i   (ic_tagram_wdata_i),
     .cs_i   (ic_tagram_en_i[0] ),
     .we_i   ({ITAG_RAM_W{ic_tagram_wr_i}})
     );                
  
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(ITAG_RAM_W)) u_itag_ram1 
    (.clk    (ram_clk),
     .addr_i (ic_tagram_addr_m[8:0]),
     .rd_o   (ic_tagram_rdata1_ram),
     .wd_i   (ic_tagram_wdata_i),
     .cs_i   (ic_tagram_en_i[1] ),
     .we_i   ({ITAG_RAM_W{ic_tagram_wr_i}})
     );                
  
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(ITAG_RAM_W)) u_itag_ram2 
    (.clk    (ram_clk),
     .addr_i (ic_tagram_addr_m[8:0]),
     .rd_o   (ic_tagram_rdata2_ram),
     .wd_i   (ic_tagram_wdata_i),
     .cs_i   (ic_tagram_en_i[2] ),
     .we_i   ({ITAG_RAM_W{ic_tagram_wr_i}})
     );                
  
  spram_we #(.ADDR_WIDTH(9), .DATA_WIDTH(ITAG_RAM_W)) u_itag_ram3 
    (.clk    (ram_clk),
     .addr_i (ic_tagram_addr_m[8:0]),
     .rd_o   (ic_tagram_rdata3_ram),
     .wd_i   (ic_tagram_wdata_i),
     .cs_i   (ic_tagram_en_i[3] ),
     .we_i   ({ITAG_RAM_W{ic_tagram_wr_i}})
     );                


end endgenerate

generate if (I_CACHE == 0) begin : gen_no_i
   assign ic_tagram_rdata0_o = 23'b00000000000000000000000;
   assign ic_tagram_rdata1_o = 23'b00000000000000000000000;
   assign ic_tagram_rdata2_o = 23'b00000000000000000000000;
   assign ic_tagram_rdata3_o = 23'b00000000000000000000000;
   assign ic_dataram_rdata0_o = 64'b0000000000000000000000000000000000000000000000000000000000000000;
   assign ic_dataram_rdata1_o = 64'b0000000000000000000000000000000000000000000000000000000000000000;
   assign ic_dataram_rdata2_o = 64'b0000000000000000000000000000000000000000000000000000000000000000;
   assign ic_dataram_rdata3_o = 64'b0000000000000000000000000000000000000000000000000000000000000000;
end endgenerate
  
endmodule
