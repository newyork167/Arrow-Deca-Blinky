`default_nettype none

module blink(
	 input  logic	  		MAX10_CLK1_50,
	 input  logic [1:0] 	KEY,           // KEY[0] and KEY[1] buttons
	 input  logic [9:0] 	SW,
    output logic [9:0] 	LEDR,            // 8 Blue User LEDs
	 output logic [7:0] 	HEX0,
	 output logic [7:0] 	HEX1,
	 output logic [7:0] 	HEX2,
	 output logic [7:0] 	HEX3,
	 output logic [7:0] 	HEX4,
	 output logic [7:0] 	HEX5
);

    reg [25:0] cntr = 0;
	 localparam SECONDS_TO_FADE_OVER	= 2;
	 localparam STEP_TIMER_MAX 		= 97656 * SECONDS_TO_FADE_OVER;

	 logic [31:0] 	step_timer	= 0;
	 logic [7:0] 	duty_cycle	= 0;
	 logic [7:0]	hex_counter	= 0;
	 logic [7:0] 	pwm_cnt		= 0;
	 logic			skip_cycle	= 0;
	 logic			fade_dir		= 0;

//    always @(posedge MAX10_CLK1_50) begin
//        cntr    <= cntr + (button0 ? 1 : 2) + (button1 ? 0 : 4);
//    end
	 
	 always_ff @(posedge MAX10_CLK1_50) begin
		pwm_cnt <= pwm_cnt + 1'b1;
	 end

    assign LEDR[0]    = (pwm_cnt < duty_cycle);
	 assign LEDR[1]    = (pwm_cnt < duty_cycle);
	 assign LEDR[2]    = (pwm_cnt < duty_cycle);
	 assign LEDR[3]    = (pwm_cnt < duty_cycle);
	 assign LEDR[4]    = (pwm_cnt < duty_cycle);
	 assign LEDR[5]    = !(pwm_cnt < duty_cycle) || SW[0];
	 assign LEDR[6]    = !(pwm_cnt < duty_cycle);
	 assign LEDR[7]    = !(pwm_cnt < duty_cycle);
	 assign LEDR[8]    = !(pwm_cnt < duty_cycle);
	 assign LEDR[9]    = !(pwm_cnt < duty_cycle);
//	 assign LED[7:1] 	= 7'b1111111;

	 assign HEX0[0] = SW[0];
	 assign HEX0[1] = SW[1];
	 assign HEX0[2] = SW[2];
	 assign HEX0[3] = SW[3];
	 assign HEX0[4] = SW[4];
	 assign HEX0[5] = SW[5];
	 assign HEX0[6] = SW[6];
	 assign HEX0[7] = SW[7];
	 
	 assign HEX1[0] = hex_counter[0];
	 assign HEX1[1] = hex_counter[1];
	 assign HEX1[2] = hex_counter[2];
	 assign HEX1[3] = hex_counter[3];
	 assign HEX1[4] = hex_counter[4];
	 assign HEX1[5] = hex_counter[5];
	 assign HEX1[6] = hex_counter[6];
	 assign HEX1[7] = hex_counter[7];
	 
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
					 hex_counter <= hex_counter + (KEY[0] ? 1'b0 : (step_timer % 100 == 0 ? 1'b1 : 1'b0));
            end else begin             
                // Fading OUT
                if (duty_cycle == 8'd0) begin
                    fade_dir   <= 1'b0;             // Switch direction
                    duty_cycle <= duty_cycle + 1'b1;
                end else begin
                    duty_cycle <= duty_cycle - 1'b1; 
                end
					 hex_counter <= hex_counter - (KEY[0] ? 1'b0 : (step_timer % 100 == 0 ? 1'b1 : 1'b0));
            end
        end else begin
            // Keep counting until it's time to change brightness again
            step_timer <= step_timer + 1'b1;
        end
		  
//		  skip_cycle <= skip_cycle + 1'b1;
//		  skip_cycle <= (skip_cycle > 102400 ? 0 : skip_cycle);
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
