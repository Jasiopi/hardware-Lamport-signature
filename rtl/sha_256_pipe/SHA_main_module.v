module sha256_make_public_key(
    input clk,
    input enable,
    input reset,
    input [255:0] BRAM_value,

    output reg [255:0] out_sha_value,

    output wire work_sha


);

reg [63:0] init_e;




wire [255:0] sha_result;
wire [63:0] ready;

reg enable_sha;
reg enable_sha_1;


wire [511:0] block_to_sha;

assign block_to_sha={BRAM_value,1'b1,246'b0,9'b100000000};



sha256_pipe sha_core(
    .clk(clk),
    .reset(reset),
    .block(block_to_sha),
    .result(sha_result),
    .work(work_sha),
    .enable(enable_sha)
);

always @(posedge clk)begin
    if(work_sha)begin
        out_sha_value<=sha_result;
    end

    enable_sha_1<=enable;
    enable_sha<=enable_sha_1;

end




/*
wire [63:0] hot_bit;
wire [5:0] sel
assign hot_bit=64'b1 <<sel;
*/






/* staru moduł


genvar i;

generate
    for(i=0;i<64;i=i+1) begin:sha_module_core

        sha256_core sha_core(
            .clk(clk),
            .reset_n(~reset),
            .init(init_e[i]),
            .next(1'b0),
            .mode(1'b1),
            
            .block(block_to_sha),

            .ready(ready[i]),
            .digest(sha_result[i])
            //.digest_valid()

        );

    end
endgenerate

integer g;

always @(posedge clk) begin
    if(reset)begin
        init_e<=1'b0;
        flag_change_side<=1'b0;
    end 
    
    if(enable_3 && flag_change_side==0)begin
        init_e<={init_e[62:0],init_e[63]}; //jakość opóźnić przy zmianie bo się z ready nie zgrywa
        if(init_e[63]==1'b1)begin
            flag_change_side<=1'b1; //nadal gubi jedną wartość i zatrzymuje na jeden takt, ale powiedzmy że działa wystarczająca
                                    //i tak trzeba zmienić ten modół na piplining
        end
    end else if(enable_2)begin
        init_e<=1'b1;
    end 

    for(g=0;g<64;g=g+1)begin
      if(ready[g])begin
        out_sha_value<=sha_result[g];
      end
    end

end

reg enable_1;
reg enable_2;
reg enable_3;

always @(posedge clk)begin

    enable_1<=enable;
    enable_2<=enable_1;
    enable_3<=enable_2;
end

reg change_1;


always @(posedge clk) begin

    if(flag_change_side)begin
      change_1<=1'b1;

      if(change_1)begin
        flag_change_side<=1'b0;
        change_1<=0;
      end
    end
end

*/


endmodule