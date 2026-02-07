module top(
    input  CLK_IN,
    output h1,
    output h2,
    output h3,
    output h4,
    output h5,
    output h6,
    output h7,
    output h8,
    output led
);

    wire clk_125mhz;

    Gowin_rPLL pll_inst (
        .clkin(CLK_IN),
        .clkout(clk_125mhz)
    );

    PWM pwm_inst (
        .CLK_IN(clk_125mhz),
        .h1(h1),
        .h2(h2),
        .h3(h3),
        .h4(h4),
        .h5(h5),
        .h6(h6),
        .h7(h7),
        .h8(h8)
    );

    LED led_inst (
        .CLK_IN(clk_125mhz),
        .led(led)
    );

endmodule
