module fp16_pack (
    input sign, 
    input signed [6:0] exp, 
    input [13:0] mant, 
    input [1:0] rm,
    input a_nan, a_inf, a_zero, b_nan, b_inf, b_zero, op_sel,
    input [15:0] a, b,
    output reg [15:0] out
);
    wire [10:0] rounded_mant;
    wire exp_inc;
    
    reg signed [7:0] final_exp; 
    reg [10:0] shifted_mant; 

    
    fp16_rounder rnd (
        .m_in(mant[13:3]), 
        .g(mant[2]), 
        .r(mant[1]), 
        .s(mant[0]), 
        .sign(sign), 
        .rm(rm), 
        .m_out(rounded_mant), 
        .e_inc(exp_inc)
    );

    always @(*) begin
        // 1. Special Cases: NaN and Infinity
        if (a_nan || b_nan) begin
            out = 16'h7E00; // NaN
        end
        else if (a_inf || b_inf) begin
            if (op_sel && (a_zero || b_zero)) out = 16'h7E00; // Multiplied by zero = NaN
            else out = {sign, 5'b11111, 10'b0}; // Infinity
        end
        // 2. Normal and Subnormal Logic
        else begin
            final_exp = exp + $signed({7'b0, exp_inc}); 
            
            if (final_exp > 15) begin
                out = {sign, 5'b11111, 10'b0}; // Overflow
            end 
            else if (final_exp < -14) begin
                
                // Pre-calculating the shift to avoid complex expressions inside concatenation
                shifted_mant = rounded_mant >> (-14 - final_exp);
                out = {sign, 5'b00000, shifted_mant[9:0]};
            end 
            else begin
                // Normal packing: bias the exponent by 15
                out = {sign, (final_exp[4:0] + 5'd15), rounded_mant[9:0]};
            end
        end
    end
endmodule


module fp16_rounder (
    input [10:0] m_in, 
    input g, r, s, 
    input sign, 
    input [1:0] rm,
    output [10:0] m_out, 
    output e_inc
);
    reg up;
    always @(*) begin
        case(rm)
            2'b00: up = g && (r | s | m_in[0]); // Round to nearest even
            2'b10: up = !sign && (g | r | s);   // Round toward +inf
            2'b11: up = sign && (g | r | s);    // Round toward -inf
            default: up = 0;                    // Round toward zero (truncation)
        endcase
    end
    
    wire [11:0] res = m_in + up;
    assign e_inc = res[11]; // Carry out if mantissa overflows (e.g. 0.111... + 1)
    assign m_out = e_inc ? 11'b10000000000 : res[10:0];
endmodule
