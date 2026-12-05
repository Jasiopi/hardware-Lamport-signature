module addr_for_signature(
    input clk,
    input reset,
    input enable,
    output reg [8:0] addr_a,
    output reg [8:0] addr_b
);

always @(posedge clk) begin
    if(reset) begin
        addr_a<=9'b0;
        addr_b<=9'd1; //when we want read for column b we should change value
    end else if(enable) begin
        addr_a<=addr_a+2;
        addr_b<=addr_b+2;
    end
end


endmodule