module controller (
    input  wire clk,
    input  wire reset_press,
    input  wire start_press,
    input  wire at_limit,

    output reg  init_load,
    output reg  run_enable
);

    localparam INIT = 2'b00,
               HOLD = 2'b01,
               RUN  = 2'b10,
               DONE = 2'b11;

    // Vivado uses this initial value when configuring the FPGA.
    reg [1:0] state = INIT;
    reg [1:0] next_state;

    // State register
    always @(posedge clk) begin
        if (reset_press)
            state <= INIT;
        else
            state <= next_state;
    end

    // Next-state logic and control outputs
    always @(*) begin
        // Defaults: stay in the current state and hold the time.
        next_state = state;
        init_load  = 1'b0;
        run_enable = 1'b0;

        case (state)

            INIT: begin
                init_load  = 1'b1;
                next_state = HOLD;
            end

            HOLD: begin
                if (start_press)
                    next_state = RUN;
            end

            RUN: begin
                run_enable = 1'b1;

                if (at_limit)
                    next_state = DONE;
                else if (start_press)
                    next_state = HOLD;
            end

            DONE: begin
                // Hold at the limit until Reset.
                next_state = DONE;
            end

            default: begin
                next_state = INIT;
            end

        endcase
    end

endmodule