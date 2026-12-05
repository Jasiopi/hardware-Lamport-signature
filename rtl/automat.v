module automat(
    input clk,
    input change,
    input reset,
    input sha_normal_end,

    output reg enable,
    output reg enable_1,
    output reg enable_normal_sha,


    output reg [2:0] current_state


);

localparam IDLE = 3'b000;
localparam SHA = 3'b001;
localparam STATE_0 = 3'b011;
localparam STATE_both = 3'b010;
localparam STATE_1 =3'b110;

reg sha_done;
reg latency;

reg enable_couter;
reg [9:0] couter;

always @(posedge clk) begin
    if(reset)begin
        current_state<=IDLE;
        sha_done<=0;
        enable_couter<=0;
    end else begin
        case (current_state)
            IDLE:begin
                if(change) begin
                    current_state <= SHA;
                    enable_normal_sha<=1;
                    
                end
                enable<=0;
                enable_1<=1'b0;
                enable_couter<=0;
                
            end
            SHA:begin
                if(sha_normal_end) begin
                    current_state <= STATE_0;
                end
                
            end
            STATE_0:begin
                if(change) begin
                    current_state <= STATE_both;
                    
                end
                enable<=1;
                enable_couter<=1'b1;
                enable_normal_sha<=0;
            end
            STATE_both:begin
                if(change) begin
                    current_state <= STATE_1;
                    
                end
                enable_1<=1;
            end
            STATE_1:begin
                if(change)begin
                    current_state<=IDLE;
                end
                enable<=0;
            end
            default: current_state<=IDLE;
        endcase    
    end

end

always @(posedge clk)begin
    if(reset)begin
        couter<=0;
    end else if(enable_couter)begin
        couter<=couter+1'b1;
    end
end

endmodule