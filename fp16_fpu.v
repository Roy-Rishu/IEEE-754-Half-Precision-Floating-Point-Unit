
module fp16_fpu (
    input [15:0] a,
    input [15:0] b,
    input op_sel,          
    input [1:0] round_mode,
    output [15:0] result
);
   
    wire sign_a, sign_b;
    wire signed [6:0] exp_a, exp_b;
    wire [13:0] mant_a, mant_b; 

    
    wire a_nan, a_inf, a_zero, b_nan, b_inf, b_zero;

    
    wire sign_res;
    wire signed [6:0] exp_res;
    wire [13:0] mant_res;

    
    fp16_detect det_a (.f(a), .z(a_zero), .i(a_inf), .n(a_nan));
    fp16_detect det_b (.f(b), .z(b_zero), .i(b_inf), .n(b_nan));

    
    fp16_unpack unpack_a (a, a_zero, sign_a, exp_a, mant_a);
    fp16_unpack unpack_b (b, b_zero, sign_b, exp_b, mant_b);

    
    wire sign_add, sign_mul;
    wire signed [6:0] exp_add, exp_mul;
    wire [13:0] mant_add, mant_mul;

    fp16_adder_internal adder (sign_a, exp_a, mant_a, sign_b, exp_b, mant_b, sign_add, exp_add, mant_add);
    fp16_multiplier_internal mult (sign_a, exp_a, mant_a, sign_b, exp_b, mant_b, sign_mul, exp_mul, mant_mul);

    
    assign sign_res = op_sel ? sign_mul : sign_add;
    assign exp_res  = op_sel ? exp_mul : exp_add;
    assign mant_res = op_sel ? mant_mul : mant_add;

    
    fp16_pack final_pack (
        sign_res, exp_res, mant_res, round_mode,
        a_nan, a_inf, a_zero, b_nan, b_inf, b_zero, op_sel, a, b,
        result
    );
endmodule

module fp16_detect (
    input [15:0] f, 
    output z, i, n 
);
    assign z = (f[14:0] == 15'b0);                                 
    assign i = (f[14:10] == 5'b11111) && (f[9:0] == 10'b0);        
    assign n = (f[14:10] == 5'b11111) && (f[9:0] != 10'b0);         
endmodule
