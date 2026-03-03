
module fp16_unpack (
    input [15:0] f, input is_zero,
    output sign, output signed [6:0] exp, output [13:0] mant
);
    wire [4:0] raw_exp = f[14:10];
    wire [9:0] raw_mant = f[9:0];
    wire [3:0] lzc;

    assign sign = f[15];
    leading_zero_counter lzc_inst(raw_mant, lzc);

    
    assign exp = (raw_exp == 0) ? (is_zero ? -15 : -14 - lzc) : (raw_exp - 15);
    assign mant = (raw_exp == 0) ? ({raw_mant, 4'b0} << lzc) : {1'b1, raw_mant, 3'b0};
endmodule

module leading_zero_counter (input [9:0] m, output reg [3:0] c);
    always @(*) begin
        casex(m)
            10'b1xxxxxxxxx: c=0; 10'b01xxxxxxxx: c=1; 10'b001xxxxxxx: c=2;
            10'b0001xxxxxx: c=3; 10'b00001xxxxx: c=4; 10'b000001xxxx: c=5;
            10'b0000001xxx: c=6; 10'b00000001xx: c=7; 10'b000000001x: c=8;
            10'b0000000001: c=9; default: c=10;
        endcase
    end
endmodule
