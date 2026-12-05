module BRAM_read_for_signature(
    input clk,
    input reset,
    input enable,

    input [8:0] addr_a,
    input [8:0] addr_b,

    output reg [8:0] addr,
    output reg new_addr_enable,
    output reg reset_addr
    //output reg read_bram_enable

);

reg i;


always @(posedge clk) begin
    reset_addr<=1'b0;
    
    if(reset)begin
        reset_addr<=1'b1;
        new_addr_enable<=1'b0;
        i<=0;
    end else if(enable) begin

        if(i==0)begin
            i<=1;
            addr<=addr_a;
            new_addr_enable<=1;    
        end else if(i==1)begin
            i<=0;
            addr<=addr_b;
            new_addr_enable<=0;
            
        end
    end


end
/*
always @(posedge clk)begin
    if(reset)begin
        read_bram_enable<=0;
    end else if(enable)begin
        if(new_addr_enable)begin
            read_bram_enable<=1;
        end else begin
            read_bram_enable<=0;
        end
    end else begin
        read_bram_enable<=0;
    end
    
end
*/



endmodule