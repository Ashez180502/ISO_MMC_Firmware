module LED(
    input  CLK_IN,
    output reg led
);

    localparam integer COUNT_MAX = 125_000_000 - 1;

    reg [31:0] counter = 0;

    always @(posedge CLK_IN) begin
        if (counter >= COUNT_MAX) begin
            counter <= 0;
            led <= ~led;
        end else begin
            counter <= counter + 1;
        end
    end

endmodule
