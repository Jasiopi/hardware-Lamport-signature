module core(
    input wire clk,
    input wire reset,
    input wire [511:0] block,
    input wire ch_1,
    input wire sha_enable,
    output reg [255:0] public_key,
    
    output wire [255:0] signature,
    output wire enable_1,

    output wire BRAM_start_signature,

    output wire work_sha


);
    localparam r=1'b0;
    wire change;
    wire enable;
    
    wire ch_2;
    wire [255:0] Public_val;
    
    wire [2:0] auto_state;



    assign change=ch_1|ch_2;

    automat a1(
        .clk(clk),
        .change(change),
        .reset(reset),
        .enable(enable),
        .enable_1(enable_1),
        .current_state(auto_state),
        .enable_normal_sha(enable_normal_sha),
        .sha_normal_end(sha_normal_end)

    );


    //wire [511:0] mess_block;
    
    //assign mess_block={block,1'b1,191'b0,64'd256};

    wire enable_normal_sha;
    wire sha_normal_end;

    wire [255:0] message;

    //assign init_sha=inite && sha_enable;


    clk_divider clk_divider( 
    .clk_in(clk),  
    .reset(reset),
    .clk_out(clk_sha)
    );

    wire clk_sha;

    sha256_normal sha_mess(
        //input
        .clk(clk),
        .clock_enable(clk_sha),
        .reset(reset),
        .enable(enable_normal_sha),
        .block(block),
        //output
        .result(message),
        .work(sha_normal_end)
    );




    signature_and_public_key s1(
        .clk(clk),
        .enable(enable),
        .enable_1(enable_1),
        .reset(reset),
        .message(message),
        .change(ch_2),
        .signature(signature),
        .Public_val(Public_val),
        .BRAM_start_signature(BRAM_start_signature),
        .work_sha(work_sha)
    );

    always @(*)begin
      public_key<=Public_val;
    end




    /*
    clk_divider clk_divider(////nie dział wypierdolić 
    .clk_in(clk),  ///sha zrobić inaczej z enable
    .reset(reset),
    .clk_out(clk_sha)
    );
    reg sha_enable;
    reg o;

    always @(posedge clk_sha or posedge reset)begin  //sklejone jak tretytka
        if(reset)begin
            o<=1'b0;
            sha_enable_1<=1'b0;
        end else if(sha_enable && !o)begin
            o<=1'b1;
            sha_enable_1<=1'b1;
        end else begin
            sha_enable_1<=1'b0;
        end
        
    end

wire clk_sha;

    sha256_core sha_mess( //trzeba zmienić core sha na własny z piplinem, ale to potem
        .clk(clk),
        .reset_n(~reset),   //koniecznie trzeba zmienić
        .init(init_sha),
        .next(1'b0),
        .block(block),
        .ready(sha_ready),
        .digest(message),
        .mode(1'b0)
    );
*/





/*
    BRAM B3(
        .clk(clk),
        .reset(reset),
        .addr_a(),
        .value_in(signature)
    );

*/
    
endmodule


