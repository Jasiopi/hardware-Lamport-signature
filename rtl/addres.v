module addr_Private_key(
    input clk,
    input reset,
    input enable,
    output reg [8:0] addr
);

always @(posedge clk) begin
    
    if(reset) begin
        addr<=9'd0;
    end else if(enable) begin
        addr<=addr+1;
    end

    
end


endmodule