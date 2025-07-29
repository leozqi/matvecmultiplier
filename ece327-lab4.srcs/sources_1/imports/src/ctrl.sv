/***************************************************/
/* ECE 327: Digital Hardware Systems - Spring 2025 */
/* Lab 4                                           */
/* MVM Control FSM                                 */
/***************************************************/

module ctrl # (
    parameter VEC_ADDRW = 8,
    parameter MAT_ADDRW = 9,
    parameter VEC_SIZEW = VEC_ADDRW + 1,
    parameter MAT_SIZEW = MAT_ADDRW + 1
    
)(
    input  clk,
    input  rst,
    input  start,
    input  [VEC_ADDRW-1:0] vec_start_addr,
    input  [VEC_SIZEW-1:0] vec_num_words,
    input  [MAT_ADDRW-1:0] mat_start_addr,
    input  [MAT_SIZEW-1:0] mat_num_rows_per_olane,
    output [VEC_ADDRW-1:0] vec_raddr,
    output [MAT_ADDRW-1:0] mat_raddr,
    output accum_first,
    output accum_last,
    output ovalid,
    output busy
);

/******* Your code starts here *******/

enum bit {IDLE, COMPUTE} state;

logic [VEC_ADDRW-1:0] vec_start_addr_reg;
logic [VEC_SIZEW-1:0] vec_num_words_reg;
logic [MAT_ADDRW-1:0] mat_start_addr_reg;
logic [MAT_SIZEW-1:0] mat_num_rows_per_olane_reg;
logic [VEC_ADDRW-1:0] vec_raddr_reg;
logic [MAT_ADDRW-1:0] mat_raddr_reg;

logic accum_first_reg;
logic accum_last_reg;
logic ovalid_reg;
logic busy_reg;

logic [MAT_SIZEW-1:0] cycle_cnt; // There are NUM ROWS PER OLANE cycles

enum {START, READ1, READ2, DOT1, DOT2, DOT3, DOT4, DOT5, ACCUM1, ACCUM2, DONE} per_cycle;

always_ff @(posedge clk) begin
  if (rst) begin
    state <= IDLE;
  end else begin
    case (state)
      IDLE: begin
        vec_start_addr_reg <= vec_start_addr;
        vec_num_words_reg <= vec_num_words;
        mat_start_addr_reg <= mat_start_addr;
        mat_num_rows_per_olane_reg <= mat_num_rows_per_olane;
        state <= (start) ? COMPUTE : IDLE;
        cycle_cnt <= 0;
        per_cycle <= START;
      end
      COMPUTE: begin
        per_cycle <= per_cycle.next();
      end
    endcase        
  end
end

always_comb begin: out_decoder
  case (state)
    IDLE: begin
      ovalid_reg <= 'd0;
      accum_first_reg <= 'd0;
      accum_last_reg <= 'd0;
      busy_reg <= 'd0;
      vec_raddr_reg <= 'd0;
      mat_raddr_reg <= 'd0;
    end
    COMPUTE: begin
      busy_reg <= 'd1;
      case (per_cycle)
        START: begin
          accum_last_reg <= 'd0;
          vec_raddr_reg <= vec_start_addr_reg + (cycle_cnt % vec_num_words_reg);
          mat_raddr_reg <= mat_start_addr_reg + cycle_cnt;
        end
        DOT1: begin
          ovalid_reg <= 'd1;
          accum_first_reg <= (cycle_cnt % vec_num_words_reg == 0) ? 'd1 : 'd0;
        end
        DOT2: begin
          ovalid_reg <= 'd0;
          accum_first_reg <= 'd0;
        end
        DONE: begin
          cycle_cnt <= cycle_cnt + 1;
          accum_last_reg <= (cycle_cnt % vec_num_words_reg == vec_num_words_reg - 'd1) ? 'd1 : 'd0;
        end
      endcase
    end
  endcase
end

assign accum_first = accum_first_reg;
assign accum_last = accum_last_reg;
assign ovalid = ovalid_reg;
assign busy = busy_reg;
assign vec_raddr = vec_raddr_reg;
assign mat_raddr = mat_raddr_reg;

/******* Your code ends here ********/

endmodule