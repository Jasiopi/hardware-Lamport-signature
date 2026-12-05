module signature_and_public_key(
    input enable,
    input enable_1,
    input clk,
    input reset,
    input [255:0] message,

    output wire BRAM_start_signature,

    output wire [255:0] signature,

    output wire [255:0] Public_val,

    output wire change,

    output wire work_sha



);


wire [255:0] rng;
wire [8:0] addr_in;

wire [255:0] b_r;

//assign Public_val=b_r;

wire [8:0] bram_read_addr;

reg ch_1;
wire ch_2;
assign change=ch_1||ch_2;

random r1(
    .clk(clk),
    .reset(reset),
    .rng(rng),
    .enable(enable)
);

addr_Private_key a1(
    .clk(clk),
    .reset(reset),
    .addr(addr_in),
    .enable(enable)
);

always @(posedge clk)begin
    ch_1<=0;

    if(addr_in==9'd510||addr_in==9'd3) begin
        ch_1<=1;
    end
end

BRAM B1(
    .clk(clk),
    .reset(reset),
    .addr_a(addr_in),
    .addr_b(bram_read_addr),
    .value_in(rng),
    .value_out(b_r)
);

 //make a test

 //generate signature


 addr_for_signature a2(
    .clk(clk),
    .reset(reset_addr),
    .enable(new_addr_enable),
    .addr_a(addr_a),
    .addr_b(addr_b)
 );



wire [8:0] addr_a;
wire [8:0] addr_b;
wire enable_read_addr;
wire new_addr_enable;
wire reset_addr;
wire a_or_b;


BRAM_read_for_signature a3(
    .clk(clk),
    .reset(reset),
    .enable(enable_1),
    .addr_a(addr_a),
    .addr_b(addr_b),

    .addr(bram_read_addr),
    .new_addr_enable(new_addr_enable),
    .reset_addr(reset_addr)
    //.read_bram_enable(a_or_b)
);


BRAM_value_read_and_choose a4(
    .clk(clk),
    .reset(reset),
    .choose_time(new_addr_enable),
    .enable(enable_1),
    .BRAM_value(b_r),
    .sha_message(message),


    .out_val(signature),
    .change(ch_2),
    .BRAM_start_signature(BRAM_start_signature)

);

sha256_make_public_key sha(
    .clk(clk),
    .enable(enable_1),
    .reset(reset),
    .BRAM_value(b_r),
    .out_sha_value(Public_val),
    .work_sha(work_sha)
);


/*
r_bram read(
	.clk(clk),
	.reset(reset),
	.value(b_r),
	.addr(bram_read_addr),
    .enable(enable_1)
);
*/





endmodule
