
module random(
    input clk,
    input reset,
    input enable,

    output reg [255:0] rng
);
//use now LFSR, after change to TRNG

    localparam seed =256'd1;
    wire feedback;
    assign feedback=rng[0];

    always @(posedge clk) begin
        
        if(reset ||(rng==256'b0)||(rng[255]==1'b1))begin
            rng<=seed;
        end
        else if(enable) begin
            rng <= {rng[254:0],feedback};
        end

    end


endmodule

