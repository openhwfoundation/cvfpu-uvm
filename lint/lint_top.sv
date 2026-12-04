// Copyright 2026, Eclipse Foundation
// SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1

// Same CVA6Cfg and port types as the cvfpu-uvm testbench (fpu_common_pkg,
// top/tb/tb_top.sv), without UVM, so that Verilator elaborates fpu_wrap in the
// verified configuration instead of its empty default.
module lint_top
  import ariane_pkg::*;
#(
    localparam config_pkg::cva6_cfg_t CVA6Cfg =
        build_config_pkg::build_config(cva6_config_pkg::cva6_cfg)
) (
    input  logic                             clk_i,
    input  logic                             rst_ni,
    input  logic                             flush_i,
    input  logic                             fpu_valid_i,
    output logic                             fpu_ready_o,
    input  logic [CVA6Cfg.XLEN-1:0]          operand_a_i,
    input  logic [CVA6Cfg.XLEN-1:0]          operand_b_i,
    input  logic [CVA6Cfg.XLEN-1:0]          imm_i,
    input  ariane_pkg::fu_t                  fu_i,
    input  ariane_pkg::fu_op                 operation_i,
    input  logic [CVA6Cfg.TRANS_ID_BITS-1:0] trans_id_i,
    input  logic [1:0]                       fpu_fmt_i,
    input  logic [2:0]                       fpu_rm_i,
    input  logic [2:0]                       fpu_frm_i,
    input  logic [6:0]                       fpu_prec_i,
    output logic [CVA6Cfg.TRANS_ID_BITS-1:0] fpu_trans_id_o,
    output logic [CVA6Cfg.FLen-1:0]          result_o,
    output logic                             fpu_valid_o,
    output logic [CVA6Cfg.XLEN-1:0]          exc_cause_o,
    output logic                             exc_valid_o,
    output logic                             fpu_early_valid_o
);

  typedef struct packed {
    ariane_pkg::fu_t                  fu;
    ariane_pkg::fu_op                 operation;
    logic [CVA6Cfg.XLEN-1:0]          operand_a;
    logic [CVA6Cfg.XLEN-1:0]          operand_b;
    logic [CVA6Cfg.XLEN-1:0]          imm;
    logic [CVA6Cfg.TRANS_ID_BITS-1:0] trans_id;
  } fu_data_t;

  typedef struct packed {
    logic [CVA6Cfg.XLEN-1:0]  cause;
    logic [CVA6Cfg.XLEN-1:0]  tval;
    logic [CVA6Cfg.GPLEN-1:0] tval2;
    logic [31:0]              tinst;
    logic                     gva;
    logic                     valid;
    logic                     timing;
  } exception_t;

  fu_data_t   fu_data;
  exception_t fpu_exception;

  assign fu_data = '{
      fu: fu_i,
      operation: operation_i,
      operand_a: operand_a_i,
      operand_b: operand_b_i,
      imm: imm_i,
      trans_id: trans_id_i
  };

  assign exc_cause_o = fpu_exception.cause;
  assign exc_valid_o = fpu_exception.valid;

  fpu_wrap #(
      .CVA6Cfg    (CVA6Cfg),
      .fu_data_t  (fu_data_t),
      .exception_t(exception_t)
  ) dut (
      .clk_i            (clk_i),
      .rst_ni           (rst_ni),
      .flush_i          (flush_i),
      .fpu_valid_i      (fpu_valid_i),
      .fpu_ready_o      (fpu_ready_o),
      .fu_data_i        (fu_data),
      .fpu_fmt_i        (fpu_fmt_i),
      .fpu_rm_i         (fpu_rm_i),
      .fpu_frm_i        (fpu_frm_i),
      .fpu_prec_i       (fpu_prec_i),
      .fpu_trans_id_o   (fpu_trans_id_o),
      .result_o         (result_o),
      .fpu_valid_o      (fpu_valid_o),
      .fpu_exception_o  (fpu_exception),
      .fpu_early_valid_o(fpu_early_valid_o)
  );

endmodule
