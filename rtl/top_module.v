`default_nettype wire

module top(    
    input wire clk,
    
    //pins in 
    
    input wire input_in_enable,
    input wire interface_bit,
    input wire rasberry_pi_clk_in,
    //output wire signal_for_next_bits,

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

//dzielnik zegara

//wire clk;
/*
clk_divider clk_divider(////nie dział wypierdolić 
    .clk_in(clk_fpga),  ///sha zrobić inaczej z enable
    .reset(reset),
    .clk_out(clk)
);
*/

wire [255:0] signature;
wire [255:0] public_key;
wire BRAM_start_signature;

wire [8:0] signature_addr;
wire [8:0] public_key_addr;
wire work_sha_flag;

wire signal_in_interface_1;

wire signal;
wire [7:0] block;
reg [8:0] couter;

wire full;
wire full_2;
interfaces_in in(
    .reset(reset),
    .read_en(input_in_enable),
    .rasberry_pi_clk(rasberry_pi_clk_in),
    .message(interface_bit),
    .signal_in_interface(signal),
    .block_out(block)
    
);

reg b;

always @(posedge clk)begin 
    if(signal)begin
        b<=1'b1;
        if (!b)begin
            couter<=couter+4'd8;    
        end
        
    end else if(reset)begin
        couter<=1'b0;
    end else begin
      b<=1'b0;
    end
end

fifo fifo(
    //in
    .write_clk(rasberry_pi_clk_in),
    .write_enable(input_in_enable),
    .write_reset(reset),
    .block(block),
    .signal_to_write(signal),
    .full(full),

    //out
    .clk(clk),
    .read_enable(fifo_read_enable),
    .read_reset(reset),
    .signal_to_read(fifo_read_enable),
    .block_out(block_tem),
    .empty(fifo_empty),
    .full_2(full_2)

);

wire [7:0] block_tem;
reg [511:0] block_to_use;
reg fifo_read_enable;
wire fifo_empty;
reg k;

always @(posedge clk)begin
    if(reset)begin
        fifo_read_enable<=1'b0;
        block_to_use<=512'b0;
        enable_start<=1'b0;
        k<=1'b0;
    end else if(full_2 && !fifo_empty)begin
        fifo_read_enable<=1'b1;
        block_to_use<={block_to_use[503:0],block_tem};
    end

    if(fifo_empty && !k)begin
        enable_start<=1'b1;
        k<=1'b1;
    end else begin
        enable_start<=1'b0;
    end
    

    /*
    if(end_sha)begin
        k<=1'b1;
        enable_start<=1'b0;
    end
    */
end

reg enable_start;



core main(
    //in
    .clk(clk),
    .reset(reset),
    .block(block_to_use),
    .ch_1(enable_start),
    .sha_enable(enable_start),
    //out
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