module pwm_gen #(
    parameter integer CLK_FREQ = 50_000_000,
    parameter integer PWM_FREQ = 10_000
)(
    input  wire        clk,
    input  wire        rst,
    input  wire [12:0] duty,
    output reg         pwm_out
);

    localparam integer PWM_MAX = CLK_FREQ / PWM_FREQ; // 5000

    reg [12:0] pwm_counter;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            pwm_counter <= 0;
            pwm_out     <= 0;
        end else begin
            if (pwm_counter >= PWM_MAX - 1)
                pwm_counter <= 0;
            else
                pwm_counter <= pwm_counter + 1;

            pwm_out <= (pwm_counter < duty);
        end
    end

endmodule