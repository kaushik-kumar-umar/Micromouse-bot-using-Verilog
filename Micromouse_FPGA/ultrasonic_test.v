module ultrasonic_test (
    input  wire clk,
    input  wire rst_n,

    // Sensor Pins
    output reg  trig1, input wire echo1,
    output reg  trig2, input wire echo2,
    output reg  trig3, input wire echo3,

    // Distance Outputs (Raw clock counts)
    output reg [31:0] dist1,
    output reg [31:0] dist2,
    output reg [31:0] dist3,

    // LEDs (debug)
    output reg led1,
    output reg led2,
    output reg led3
);


    localparam integer TRIG_PULSE  = 500;
    localparam integer MEASURE_GAP = 3_000_000;
    localparam integer DIST_THRESH = 2000;

    reg [31:0] trig_counter;
    reg [31:0] echo_cnt1, echo_cnt2, echo_cnt3;
    reg echo1_prev, echo2_prev, echo3_prev;

    // Trigger Generation
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            trig_counter <= 0;
            trig1 <= 0; trig2 <= 0; trig3 <= 0;
        end else begin
            trig_counter <= (trig_counter >= MEASURE_GAP) ? 0 : trig_counter + 1;
            trig1 <= (trig_counter < TRIG_PULSE);
            trig2 <= (trig_counter < TRIG_PULSE);
            trig3 <= (trig_counter < TRIG_PULSE);
        end
    end

    // Echo Measurement
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            echo_cnt1 <= 0; echo_cnt2 <= 0; echo_cnt3 <= 0;
            dist1 <= 0; dist2 <= 0; dist3 <= 0;
            echo1_prev <= 0; echo2_prev <= 0; echo3_prev <= 0;
        end else begin
            echo1_prev <= echo1;
            echo2_prev <= echo2;
            echo3_prev <= echo3;

            if (echo1) echo_cnt1 <= echo_cnt1 + 1;
            else if (echo1_prev) begin dist1 <= echo_cnt1; echo_cnt1 <= 0; end

            if (echo2) echo_cnt2 <= echo_cnt2 + 1;
            else if (echo2_prev) begin dist2 <= echo_cnt2; echo_cnt2 <= 0; end

            if (echo3) echo_cnt3 <= echo_cnt3 + 1;
            else if (echo3_prev) begin dist3 <= echo_cnt3; echo_cnt3 <= 0; end

            led1 <= (dist1 > DIST_THRESH);
            led2 <= (dist2 > DIST_THRESH);
            led3 <= (dist3 > DIST_THRESH);
        end
    end
endmodule
