`timescale 100ns/100ps


module test_sha;

reg clk;
reg reset;
reg enable;
reg [511:0] block;


sha256_normal sha(
    .clk(clk),
    .reset(reset),
    .enable(enable),
    .block(block)

);

initial begin
    clk=0;
    forever begin
        #5 clk=~clk;
    end
end

initial begin
    $dumpfile("test_sha.vcd");
    $dumpvars(0,test_sha);
    #5
    block= {8'b01100001, 1'b1, 499'b0, 4'b1000};
    reset=1'b0;
    enable=1'b0;
    #5
    reset=1'b1;
    #15
    reset=1'b0;
    #5
    enable=1'b1;
    #1000

    $finish;



end

endmodule