/***************************************************/
/* ECE 327: Digital Hardware Systems - Spring 2025 */
/* Lab 4                                           */
/* Matrix Vector Multiplication (MVM) Module       */
/***************************************************/

module mvm # (
    parameter IWIDTH = 8,
    parameter OWIDTH = 32,
    parameter MEM_DATAW = IWIDTH * 8,
    parameter VEC_MEM_DEPTH = 256,
    parameter VEC_ADDRW = $clog2(VEC_MEM_DEPTH),
    parameter MAT_MEM_DEPTH = 512,
    parameter MAT_ADDRW = $clog2(MAT_MEM_DEPTH),
    parameter NUM_OLANES = 8
)(
    input clk,
    input rst,
    input [MEM_DATAW-1:0] i_vec_wdata,
    input [VEC_ADDRW-1:0] i_vec_waddr,
    input i_vec_wen,
    input [MEM_DATAW-1:0] i_mat_wdata,
    input [MAT_ADDRW-1:0] i_mat_waddr,
    input [NUM_OLANES-1:0] i_mat_wen,
    input i_start,
    input [VEC_ADDRW-1:0] i_vec_start_addr,
    input [VEC_ADDRW:0] i_vec_num_words,
    input [MAT_ADDRW-1:0] i_mat_start_addr,
    input [MAT_ADDRW:0] i_mat_num_rows_per_olane,
    output o_busy,
    output [OWIDTH-1:0] o_result [0:NUM_OLANES-1],
    output o_valid
);

/******* Your code starts here *******/

logic [VEC_ADDRW-1:0] vec_raddr;
logic [MEM_DATAW-1:0] vec_rdata;

mem #(.DATAW(MEM_DATAW), .DEPTH(VEC_MEM_DEPTH)) vector_mem(
    .clk(clk),
    .wdata(i_vec_wdata),
    .waddr(i_vec_waddr),
    .wen(i_vec_wen),
    .raddr(vec_raddr), //addrw
    .rdata(vec_rdata)  //dataw
);


logic ctrl_ivalid;
logic ctrl_first;
logic ctrl_last;

logic [MAT_ADDRW-1:0] mat_raddr;
logic [MEM_DATAW-1:0] mat_rdata [0:NUM_OLANES-1];

ctrl #(.VEC_ADDRW(VEC_ADDRW), .MAT_ADDRW(MAT_ADDRW)) ctrl_inst(
    .clk(clk),
    .rst(rst),
    .start(i_start),
    .vec_start_addr(i_vec_start_addr),
    .vec_num_words(i_vec_num_words),
    .mat_start_addr(i_mat_start_addr),
    .mat_num_rows_per_olane(i_mat_num_rows_per_olane),
    .vec_raddr(vec_raddr),
    .mat_raddr(mat_raddr),
    .accum_first(ctrl_first),
    .accum_last(ctrl_last),
    .ovalid(ctrl_ivalid),
    .busy(o_busy)
);

logic dot_ovalid [0:NUM_OLANES-1];
logic signed [IWIDTH*2+3-1:0] dot_result [0:NUM_OLANES-1];

genvar i;
generate
for (i = 0; i < NUM_OLANES; i = i+1)
begin: gen_matrix_mem
mem #(.DATAW(MEM_DATAW), .DEPTH(MAT_MEM_DEPTH)) matrix_mem_inst(
    .clk(clk),
    .wdata(i_mat_wdata),
    .waddr(i_mat_waddr),
    .wen(i_mat_wen[i]),
    .raddr(mat_raddr),
    .rdata(mat_rdata[i])
);

dot8 #(.IWIDTH(IWIDTH), .OWIDTH(IWIDTH*2+3)) dot_inst(
    .clk(clk),
    .rst(rst),
    .vec0(vec_rdata),
    .vec1(mat_rdata[i]),
    .ivalid(ctrl_ivalid),
    .ovalid(dot_ovalid[i]),
    .result(dot_result[i])
);

if (i == 0) begin
    accum #(.DATAW(IWIDTH*2+3), .ACCUMW(OWIDTH)) accum_inst(
        .clk(clk),
        .rst(rst),
        .data(dot_result[i]),
        .ivalid(dot_ovalid[i]),
        .first(ctrl_first),
        .last(ctrl_last),
        .result(o_result[i]),
        .ovalid(o_valid)
    );
end else begin
    accum #(.DATAW(IWIDTH*2+3), .ACCUMW(OWIDTH)) accum_inst(
        .clk(clk),
        .rst(rst),
        .data(dot_result[i]),
        .ivalid(dot_ovalid[i]),
        .first(ctrl_first),
        .last(ctrl_last),
        .result(o_result[i]),
        .ovalid()
    );
end

end
endgenerate

/******* Your code ends here ********/

endmodule