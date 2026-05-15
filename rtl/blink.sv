`default_nettype none

module blink(
	 input logic	  MAX10_CLK1_50,
	 input  logic [1:0] KEY,           // KEY[0] and KEY[1] buttons
    output logic [7:0] LED            // 8 Blue User LEDs
);

    reg [25:0] cntr = 0;
	 localparam SECONDS_TO_FADE_OVER	= 2;
	 localparam STEP_TIMER_MAX 		= 97656 * SECONDS_TO_FADE_OVER;

	 logic [31:0] 	step_timer	= 0;
	 logic [7:0] 	duty_cycle	= 0;
	 logic [7:0] 	pwm_cnt		= 0;
	 logic			fade_dir		= 0;

//    always @(posedge MAX10_CLK1_50) begin
//        cntr    <= cntr + (button0 ? 1 : 2) + (button1 ? 0 : 4);
//    end
	 
	 always_ff @(posedge MAX10_CLK1_50) begin
		pwm_cnt <= pwm_cnt + 1'b1;
	 end

    assign LED[0]    = (pwm_cnt < duty_cycle);
	 assign LED[1]    = (pwm_cnt < duty_cycle);
	 assign LED[2]    = (pwm_cnt < duty_cycle);
	 assign LED[3]    = (pwm_cnt < duty_cycle);
	 assign LED[4]    = !(pwm_cnt < duty_cycle);
	 assign LED[5]    = !(pwm_cnt < duty_cycle);
	 assign LED[6]    = !(pwm_cnt < duty_cycle);
	 assign LED[7]    = !(pwm_cnt < duty_cycle);
//	 assign LED[7:1] 	= 7'b1111111;
	 
	 always_ff @(posedge MAX10_CLK1_50) begin
        // When the timer reaches the max value, change brightness
        if (step_timer >= STEP_TIMER_MAX - 1) begin
            step_timer <= 0; // Reset the timer

            if (fade_dir == 1'b0) begin 
                // Fading IN
                if (duty_cycle == 8'd255) begin
                    fade_dir   <= 1'b1;             // Switch direction
                    duty_cycle <= duty_cycle - 1'b1;
                end else begin
                    duty_cycle <= duty_cycle + 1'b1; 
                end
            end else begin             
                // Fading OUT
                if (duty_cycle == 8'd0) begin
                    fade_dir   <= 1'b0;             // Switch direction
                    duty_cycle <= duty_cycle + 1'b1;
                end else begin
                    duty_cycle <= duty_cycle - 1'b1; 
                end
            end
        end else begin
            // Keep counting until it's time to change brightness again
            step_timer <= step_timer + 1'b1;
        end
    end

endmodule

// ==============================================================================
// SUB-MODULE: FADER LOGIC
// ==============================================================================
module led_fader #(
    parameter CLK_FREQ = 50_000_000 
)(
    input  logic clk,   // System clock
    input  logic rst,   // Active-high reset
    output logic led    // LED output
);

    localparam STEP_TIMER_MAX = CLK_FREQ / 512;

    logic [31:0] step_timer;
    logic [7:0]  duty_cycle;
    logic [7:0]  pwm_cnt;
    logic        fade_dir;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            pwm_cnt <= 8'd0;
        end else begin
            pwm_cnt <= pwm_cnt + 1'b1;
        end
    end

    assign led = (pwm_cnt < duty_cycle);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            step_timer <= 32'd0;
            duty_cycle <= 8'd0;
            fade_dir   <= 1'b0;
        end else begin
            if (step_timer >= STEP_TIMER_MAX - 1) begin
                step_timer <= 32'd0;

                if (fade_dir == 1'b0) begin 
                    if (duty_cycle == 8'd255) begin
                        fade_dir   <= 1'b1;             
                        duty_cycle <= duty_cycle - 1'b1;
                    end else begin
                        duty_cycle <= duty_cycle + 1'b1; 
                    end
                end else begin             
                    if (duty_cycle == 8'd0) begin
                        fade_dir   <= 1'b0;             
                        duty_cycle <= duty_cycle + 1'b1;
                    end else begin
                        duty_cycle <= duty_cycle - 1'b1; 
                    end
                end
            end else begin
                step_timer <= step_timer + 1'b1;
            end
        end
    end
endmodule
