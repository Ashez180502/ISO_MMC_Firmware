module PWM(
    input  CLK_IN,     
    output reg h1,
    output reg h2,
    output reg h3,
    output reg h4,
    output reg h5,
    output reg h6,
    output reg h7,
    output reg h8
);
    
   
    // ===== DERIVED COMMUTATION PARAMETERS =====
    parameter [31:0] Dcomm     = 0;    //150
    parameter [31:0] Dcomm_max = 100;   //

    // ===== PWM TIMING PARAMETERS =====
    localparam bits = 12;
    parameter [31:0] DIVISOR = 8192;   //12500 for 10kHz, 6250 for 20kHz
    parameter [31:0] D       = (DIVISOR >> 1);    
    parameter [31:0] PHI     = 2867;      // 3125 for 10kHz (0.25), 1563 for 20kHz
    parameter [31:0] DT      = 40;        
    parameter [31:0] D_shift = DT;        

    // ===== INTERNAL SIGNALS =====
    reg [31:0] counter = 32'd0;
    reg base_pwm_h1, base_pwm_h2;
    reg [31:0] dt_counter_h1 = 0;
    reg [31:0] dt_counter_h2 = 0;
    reg h1_en = 0;
    reg h2_en = 0;

    // ===== MAIN COUNTER =====
    always @(posedge CLK_IN) begin

          // h5<= 1;
          // h6<= 0;
          // h7<= 1;
          // h8<= 0;



        if (counter >= DIVISOR - 1)
            counter <= 32'd0;
        else
            counter <= counter + 1'b1;

        // ===== BASE PWMs =====
        base_pwm_h1 <= (counter < D) ? 1'b1 : 1'b0;

        // ===== h5, h6 generation (shifted by D_shift) =====
         h5 <= ((counter >= D_shift) && (counter < (D + Dcomm_max + D_shift))) ? 1'b1 : 1'b0;
         h6 <= ((counter >= D_shift) && (counter < (D + D_shift ))) ? 1'b1 : 1'b0;
        // h6 <= h1;
        // h8 <=~h1;

        // ===== h7: 180° shifted version of h5 (phase shifted by DIVISOR/2) =====
        if ((counter >= ((DIVISOR >> 1) + D_shift)) && (counter < ((DIVISOR >> 1) + D + Dcomm_max + D_shift)))
            h7 <= 1'b1;
      else if ((counter < ((DIVISOR >> 1) + D_shift)) && ((counter + DIVISOR) < ((DIVISOR >> 1) + D + Dcomm_max + D_shift)))
           h7 <= 1'b1;
        else
            h7 <= 1'b0;

 if ((counter >= ((DIVISOR >> 1) + D_shift)) && (counter < ((DIVISOR >> 1) + D + Dcomm_max + D_shift)))
            h8 <= 1'b1;
        else if ((counter < ((DIVISOR >> 1) + D_shift)) && ((counter + DIVISOR) < ((DIVISOR >> 1) + D + Dcomm_max + D_shift)))
           h8 <= 1'b1;
        else
            h8 <= 1'b0;



        // ===== base_pwm_h2 (phase shifted by PHI) =====
        if ((counter >= PHI) && (counter < PHI + D))
            base_pwm_h2 <= 1'b1;
        else
            base_pwm_h2 <= 1'b0;
    end

    // ===== DEADTIME HANDLING =====
    always @(posedge CLK_IN) begin
        // ---------- Pair (h1, h3) ----------
        if (base_pwm_h1 != h1_en) begin
            dt_counter_h1 <= 0;
            h1_en <= base_pwm_h1;
            h1 <= 1'b0;
            h3 <= 1'b0;
        end 
        else if (dt_counter_h1 < DT) begin
            dt_counter_h1 <= dt_counter_h1 + 1;
            h1 <= 1'b0;
            h3 <= 1'b0;
        end 
        else begin
            h1 <= h1_en;
            h3 <= ~h1_en;
        end

        // ---------- Pair (h2, h4) ----------
        if (base_pwm_h2 != h2_en) begin
            dt_counter_h2 <= 0;
            h2_en <= base_pwm_h2;
            h2 <= 1'b0;
            h4 <= 1'b0;
        end 
        else if (dt_counter_h2 < DT) begin
            dt_counter_h2 <= dt_counter_h2 + 1;
            h2 <= 1'b0;
            h4 <= 1'b0;
        end 
        else begin
            h2 <= h2_en;
            h4 <= ~h2_en;
        end
    end

endmodule
