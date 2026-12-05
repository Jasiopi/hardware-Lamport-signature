module BRAM_value_read_and_choose (
    input clk,
    input enable,
    input reset,
    input [255:0] BRAM_value,
    input choose_time,

    input [255:0] sha_message,

    output reg [255:0] out_val,

    output reg change,
    output reg BRAM_start_signature
);

reg a_or_b;
reg [255:0] val_a;
reg [255:0] val_b;
reg [7:0] w;
reg BRAM_start_signature_one;



always @(posedge clk) begin
    if(reset)begin
        BRAM_start_signature_one<=0;
        a_or_b<=1'b0;
        val_a<=256'd0;
        val_b<=256'd0;
        w<=8'b0;
        change<=1'b0;
    end else if(enable)begin
        if(a_or_b==1'b0)begin
          a_or_b<=1'b1;
          val_a<=BRAM_value;
        end
        if(a_or_b==1'b1)begin
          a_or_b<=1'b0;
          val_b<=BRAM_value;
        end

        if(~(val_a==256'b0)&&~(val_b==256'b0))begin
            if(choose_time)begin
                w<=w+1;
                if(sha_message[w])begin
                    out_val<=val_a;
                end else begin
                    out_val<=val_b;
                end
            end
          
        end

        if(w==8'd255)begin
            w<=8'b0;
            change<=1'b1;
            BRAM_start_signature<=1'b0;
        end else begin
            change<=1'b0;
        end

        if(w==8'd1)begin
            BRAM_start_signature_one<=1'b1;
            if(BRAM_start_signature_one==1'b0)begin
                BRAM_start_signature<=1'b1;
            end
        
        end






    end
end








endmodule