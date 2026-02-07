module PWM_new(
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
    
   
    parameter [31:0] Dcomm_max = 100;   //

   
    localparam bits = 12;
    parameter [31:0] DIVISOR = 8192;  
    parameter [31:0] D       = (DIVISOR >> 1);    
    parameter [31:0] PHI     = 2867;     
    parameter [31:0] DT      = 40;        
    parameter [31:0] D_shift = DT;        

    reg [31:0] counter = 32'd0;
  

    always @(posedge CLK_IN) begin

        if (counter >= DIVISOR - 1)
            counter <= 32'd0;
        else
            counter <= counter + 1'b1;

        // ===== BASE PWMs =====
        h1 <= (counter < D) ? 1'b1 : 1'b0;
        h2 <= ((counter >= PHI) && (counter < PHI + D)) ? 1'b1 : 1'b0;

        h3 <= ((counter >= D+DT) && (counter < DIVISOR - DT)) ? 1'b1 : 1'b0;
        h4 <= ((counter >= PHI-DT) && (counter < D+PHI+DT)) ? 1'b0 : 1'b1 ;
               

        h5 <= (counter < (D + Dcomm_max )) ? 1'b1 : 1'b0;
        h6 <= (counter < D) ? 1'b1 : 1'b0;

        h7 <= ((counter >= Dcomm_max) && (counter < D)) ? 1'b0 : 1'b1;
        h8 <= (counter < D) ? 1'b0 : 1'b1;

       
 


  
    end

endmodule
