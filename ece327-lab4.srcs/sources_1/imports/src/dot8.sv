/***************************************************/
/* ECE 327: Digital Hardware Systems - Spring 2025 */
/* Lab 4                                           */
/* 8-Lane Dot Product Module                       */
/***************************************************/

module dot8 # (
    parameter IWIDTH = 8,
    parameter OWIDTH = 32
)(
    input clk,
    input rst,
    input signed [8*IWIDTH-1:0] vec0,
    input signed [8*IWIDTH-1:0] vec1,
    input ivalid,
    output signed [OWIDTH-1:0] result,
    output ovalid
);

/******* Your code starts here *******/


logic signed [IWIDTH-1:0] vec0_reg [0:7];
logic signed [IWIDTH-1:0] vec1_reg [0:7];

logic signed [IWIDTH*2-1:0] product_reg [0:7];
logic signed [IWIDTH*2:0] sum1_reg [0:3];
logic signed [IWIDTH*2+1:0] sum2_reg [0:1];
logic signed [OWIDTH-1:0] result_reg;

logic [4:0] ovalid_reg;

always_ff @(posedge clk) begin
  if (rst) begin
    vec0_reg <= '{default: '0};
    vec1_reg <= '{default: '0};
    product_reg <= '{default: '0};
    sum1_reg <= '{default: '0};
    sum2_reg <= '{default: '0};
    result_reg <= '{default: '0};
  end else begin
    for (integer i=0; i < 8; i=i+1) begin
      vec0_reg[i] <= vec0[i*IWIDTH +: IWIDTH];
      vec1_reg[i] <= vec1[i*IWIDTH +: IWIDTH];

      product_reg[i] <= vec0_reg[i] * vec1_reg[i];
      if (i < 4) begin
        sum1_reg[i] <= product_reg[i*2] + product_reg[i*2 + 1];
      end
      if (i < 2) begin
        sum2_reg[i] <= sum1_reg[i*2] + sum1_reg[i*2 + 1];
      end
    end
    result_reg <= sum2_reg[0] + sum2_reg[1];
    ovalid_reg <= {ovalid_reg[3:0], ivalid};
  end
end

assign result = result_reg;
assign ovalid = ovalid_reg[4];

/******* Your code ends here ********/

endmodule
