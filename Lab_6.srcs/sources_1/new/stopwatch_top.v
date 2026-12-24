module stopwatch_top (
    input  wire       clk,
    input  wire       btnC,
    input  wire       btnU,
    input  wire [9:0] sw,

    output wire [6:0] seg,
    output wire [3:0] an,
    output wire       dp
);

    wire start_press;
    wire reset_press;

    wire init_load;
    wire run_enable;
    wire tick_10ms;
    wire at_limit;

    wire [15:0] digits;

    // Center button: Start/Stop
    button_handler start_button (
        .clk         (clk),
        .button_in   (btnC),
        .press_pulse (start_press)
    );

    // Up button: Reset
    button_handler reset_button (
        .clk         (clk),
        .button_in   (btnU),
        .press_pulse (reset_press)
    );

    // Controller FSM
    controller control (
        .clk         (clk),
        .reset_press (reset_press),
        .start_press (start_press),
        .at_limit    (at_limit),
        .init_load   (init_load),
        .run_enable  (run_enable)
    );

    // Generate the 10 ms counting enable.
    tick_generator timing (
        .clk         (clk),
        .reset       (reset_press | init_load),
        .run_enable  (run_enable),
        .tick_10ms   (tick_10ms)
    );

    // Store and update the time.
    timer_datapath datapath (
        .clk         (clk),
        .init_load   (init_load),
        .run_enable  (run_enable),
        .tick_10ms   (tick_10ms),
        .mode        (sw[9:8]),
        .preset      (sw[7:0]),
        .digits      (digits),
        .at_limit    (at_limit)
    );

    // Display the time.
    seven_seg_driver display_driver (
        .clk         (clk),
        .digits      (digits),
        .seg         (seg),
        .an          (an),
        .dp          (dp)
    );

endmodule