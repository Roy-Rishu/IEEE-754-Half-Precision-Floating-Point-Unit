
module fp16_multiplier_internal (
    input sign_a, input signed [6:0] exp_a, input [13:0] mant_a,
    input sign_b, input signed [6:0] exp_b, input [13:0] mant_b,
    output sign_out, output reg signed [6:0] exp_out, output reg [13:0] mant_out
);
    wire [27:0] prod = mant_a * mant_b;
    assign sign_out = sign_a ^ sign_b;

    always @(*) begin
        exp_out = exp_a + exp_b;
        if (prod[27]) begin 
            mant_out = prod[27:14];
            exp_out = exp_out + 1;
        end else begin
            mant_out = prod[26:13];
        end
    end
endmodule
