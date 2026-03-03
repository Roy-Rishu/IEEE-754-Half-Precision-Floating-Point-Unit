
module fp16_adder_internal (
    input sign_a, input signed [6:0] exp_a, input [13:0] mant_a,
    input sign_b, input signed [6:0] exp_b, input [13:0] mant_b,
    output reg sign_out, output reg signed [6:0] exp_out, output reg [13:0] mant_out
);
    reg [14:0] m_a, m_b, m_sum; 
    reg signed [6:0] exp_diff;
    integer i; 

    always @(*) begin
      
        if (exp_a >= exp_b) begin
            exp_diff = exp_a - exp_b;
            m_a = {1'b0, mant_a};
            m_b = {1'b0, mant_b} >> exp_diff;
            exp_out = exp_a;
        end else begin
            exp_diff = exp_b - exp_a;
            m_a = {1'b0, mant_a} >> exp_diff;
            m_b = {1'b0, mant_b};
            exp_out = exp_b;
        end

        
        if (sign_a == sign_b) begin
            m_sum = m_a + m_b;
            sign_out = sign_a;
        end else begin
            if (m_a >= m_b) begin
                m_sum = m_a - m_b;
                sign_out = sign_a;
            end else begin
                m_sum = m_b - m_a;
                sign_out = sign_b;
            end
        end

       
        if (m_sum[14]) begin 
            mant_out = m_sum[14:1];
            exp_out = exp_out + 1;
        end else if (m_sum == 0) begin
            mant_out = 0;
            exp_out = -15;
        end else begin
            
            for (i = 0; i < 14; i = i + 1) begin
                if (!m_sum[13] && exp_out > -25) begin
                    m_sum = m_sum << 1;
                    exp_out = exp_out - 1;
                end
            end
            mant_out = m_sum[13:0];
        end
    end
endmodule
