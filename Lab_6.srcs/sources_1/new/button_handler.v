module button_handler (
    input  wire clk,
    input  wire button_in,

    output reg  press_pulse = 1'b0
);

    // Synchronize the physical button to the FPGA clock.
    (* ASYNC_REG = "TRUE" *) reg button_sync1 = 1'b0;
    (* ASYNC_REG = "TRUE" *) reg button_sync2 = 1'b0;

    reg        stable_button = 1'b0;
    reg [19:0] counter = 20'd0;

    always @(posedge clk) begin
        button_sync1 <= button_in;
        button_sync2 <= button_sync1;
    end

    always @(posedge clk) begin
        // Default: no new press.
        press_pulse <= 1'b0;

        if (button_sync2 == stable_button) begin
            counter <= 20'd0;
        end
        else begin
            // Accept the new value after 10 ms of stability.
            if (counter == 20'd999999) begin
                counter       <= 20'd0;
                stable_button <= button_sync2;

                // Generate a pulse only when becoming pressed.
                if (button_sync2)
                    press_pulse <= 1'b1;
            end
            else begin
                counter <= counter + 20'd1;
            end
        end
    end

endmodule