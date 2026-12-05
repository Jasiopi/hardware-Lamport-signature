`default_nettype wire

module top_old(    
    input wire clk,
    
    //pins in 
    
    input wire input_in_enable,
    input wire interface_bit,
    input wire rasberry_pi_clk_in,
    output wire signal_for_next_bits,

    //led
    output wire led_signal_end_work,

    //pins out
    input wire out_reset,
    input wire output_out_enable,
    
    input wire rasberry_pi_clk_out,
    output wire send_data,
    
    //pins menage
    
    input wire reset,
    input wire signature_or_public_key //for send data
    
    );


wire [255:0] signature;
wire [255:0] public_key;
wire BRAM_start_signature;

wire [8:0] signature_addr;
wire [8:0] public_key_addr;
wire work_sha_flag;

wire signal_in_interface_1;

interfaces_in in(
    .block_1(incoming_bits),
    .reset(reset),//teoretycznie działa
    .read_en(input_in_enable),
    .rasberry_pi_clk(rasberry_pi_clk_in),
    .message(interface_bit),
    .signal_in_interface(signal_in_interface_1)

);

assign signal_for_next_bits=signal_in_interface_1;




reg [6:0] in_block_counter;
reg [511:0] block;
wire [7:0] incoming_bits;
reg start;
reg save_to_block_latency;
reg enable_t;
reg sha_start;

wire check_1;

always @(posedge rasberry_pi_clk_in or posedge reset)begin
    if(reset)begin
        in_block_counter<=7'b0;
        block<=512'b0;
        enable_t<=1'b0;
    end else if(~enable_t) begin
        
        if(signal_in_interface_1)begin
            block<={block[503:0],incoming_bits};
            in_block_counter<=in_block_counter+1'b1;
        end
        
        if( in_block_counter==7'd63)begin
            start<=1'b1;
            sha_start<=1'b1;
            enable_t<=1'b1;
        end 
    end else begin
        start<=1'b0;
    end 
end

reg ff1;
reg ff2;

always @(posedge clk or posedge reset)begin
  if(reset)begin
    ff1<=1'b0;
    ff2<=1'b0;
  end else begin
    ff1<=start;
    ff2<=ff1;
  end
end


assign check_1=start;



core main(
    .clk(clk),
    .reset(reset),
    .block(block),
    .ch_1(start),
    .sha_enable(start),
    .signature(signature),
    .public_key(public_key),
    .BRAM_start_signature(BRAM_start_signature),
    .work_sha(work_sha_flag)
);


assign led_signal_end_work=(~work_sha_flag)&&(~input_in_enable);

//signature BRAM

addr_Private_key addr_signature(
    .clk(clk),
    .reset(reset),
    .enable(BRAM_start_signature),
    .addr(signature_addr)
);


BRAM BRAM_signature(
    .clk(clk),
    .reset(reset),
    .addr_a(signature_addr),
    .addr_b(out_addr_signature),
    .value_in(signature),
    .value_out(value_out_signature)//make connect with interface
);

//public key BRAM

reg g_1;
reg g_2;
reg g_3;

always @(posedge clk) begin
    g_1<=work_sha_flag;
    g_2<=g_1;
    g_3<=g_2;
    
end

addr_Private_key addr_public_key(
    .clk(clk),
    .reset(reset),
    .enable(g_2),
    .addr(public_key_addr)
);


BRAM BRAM_public_key(
    .clk(clk),
    .reset(reset),
    .addr_a(public_key_addr),
    .addr_b(out_addr_public_key),
    .value_in(public_key),
    .value_out(value_out_public_key)//make connect with interface
);


    wire [255:0] value_out_signature;
    wire [255:0] value_out_public_key;

    wire [8:0] out_addr_signature;
    wire [8:0] out_addr_public_key;                      

interfaces_out out(// pamiętać że wysyła lustrzanie
    .reset(out_reset),
    .enable(output_out_enable),
    .signature_or_public_key(signature_or_public_key),
    .rasberry_pi_clk_out(rasberry_pi_clk_out),

    .data_send_sig_1(send_data),


    .value_public_key_to_send(value_out_public_key),
    .value_signature_to_send(value_out_signature),
    .addr_signature(out_addr_signature),
    .addr_public_key(out_addr_public_key)
    





    
);



endmodule