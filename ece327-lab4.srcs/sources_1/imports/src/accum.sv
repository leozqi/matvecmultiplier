/***************************************************/
/* ECE 327: Digital Hardware Systems - Spring 2025 */
/* Lab 4                                           */
/* Accumulator Module                              */
/***************************************************/

module accum # (
    parameter DATAW = 32,
    parameter ACCUMW = 32
)(
    input  clk,
    input  rst,
    input  signed [DATAW-1:0] data,
    input  ivalid,
    input  first,
    input  last,
    output signed [ACCUMW-1:0] result,
    output ovalid
);

/******* Your code starts here *******/
logic signed [ACCUMW-1:0] accum_reg;
logic o_valid_reg;

always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
        accum_reg <= 'd0;
        o_valid_reg <= 'd0;
    end else if (ivalid == 'd1) begin
        if (first == 'd1) begin
            accum_reg <= data;
        end else begin
            accum_reg <= accum_reg + data;
        end
    end
    
    o_valid_reg <= (last) ? 'd1 : 'd0;
end

assign o_valid = o_valid_reg;
assign result = accum_reg;

/******* Your code ends here ********/

endmodule