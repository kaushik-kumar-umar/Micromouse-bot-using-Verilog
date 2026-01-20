module motor_tests (
    input  wire clk,      // 50 MHz
    input  wire rst_n,

    // IR sensors
    input  wire ir_left,
    input  wire ir_right,

    // Motor driver (L298N)
    output wire ENA,
    output reg  IN1,
    output reg  IN2,
    output wire ENB,
    output reg  IN3,
    output reg  IN4
);

    // =====================================================
    // 2-second startup delay
    // =====================================================
    localparam integer DELAY_COUNT = 100_000_000; // 2 sec @ 50 MHz
    reg [26:0] delay_counter;
    reg delay_done;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            delay_counter <= 0;
            delay_done <= 0;
        end else begin
            if (delay_counter < DELAY_COUNT) begin
                delay_counter <= delay_counter + 1;
                delay_done <= 0;
            end else begin
                delay_done <= 1;
            end
        end
    end

    // =====================================================
    // PWM
    // =====================================================
    reg [12:0] duty_left;
    reg [12:0] duty_right;

    pwm_gen pwm_left (
        .clk(clk),
        .rst(~rst_n),
        .duty(duty_left),
        .pwm_out(ENA)
    );

    pwm_gen pwm_right (
        .clk(clk),
        .rst(~rst_n),
        .duty(duty_right),
        .pwm_out(ENB)
    );

    // =====================================================
    // Speed parameters
    // =====================================================
    localparam integer BASE_SPEED_LEFT  = 13'd4620;
    localparam integer BASE_SPEED_RIGHT = 13'd4480;
    localparam integer CORRECTION_STEP  = 13'd2000;

    // =====================================================
    // Motor control logic (IR based)
    // =====================================================
    always @(*) begin
        // Defaults
        IN1 = 0; IN2 = 0;
        IN3 = 0; IN4 = 0;
        duty_left  = 0;
        duty_right = 0;

        if (!delay_done) begin
            // Motors OFF during startup delay
            duty_left  = 0;
            duty_right = 0;
        end else begin
            // Forward direction
            IN1 = 0; IN2 = 1;
            IN3 = 1; IN4 = 0;

            // Base speed
            duty_left  = BASE_SPEED_LEFT;
            duty_right = BASE_SPEED_RIGHT;

            // ---------------- IR CORRECTION ----------------
            if (ir_right && !ir_left) begin
                // Too close to RIGHT wall → push LEFT
                duty_right = BASE_SPEED_RIGHT + CORRECTION_STEP;
            end
            else if (ir_left && !ir_right) begin
                // Too close to LEFT wall → push RIGHT
                duty_left = BASE_SPEED_LEFT + CORRECTION_STEP;
            end
            // If both IR = 0 → straight
            // If both IR = 1 → no correction (rare / tight spot)

            // ---------------- Clamp PWM ----------------
            if (duty_left > 13'd5000)  duty_left = 13'd5000;
            if (duty_left < 13'd2000)  duty_left = 13'd2000;

            if (duty_right > 13'd5000) duty_right = 13'd5000;
            if (duty_right < 13'd2000) duty_right = 13'd2000;
        end
    end

endmodule
