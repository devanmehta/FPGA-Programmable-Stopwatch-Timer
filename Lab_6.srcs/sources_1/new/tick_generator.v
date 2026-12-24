module tick_generator (
    input  wire clk,
    input  wire reset,
    input  wire run_enable,

    output wire tick_10ms
);

    // 20 bits can hold values up to 1,048,575.
    reg [19:0] counter = 20'd0;

    // High for one clock cycle at the end of each 10 ms interval.
    assign tick_10ms = run_enable
                    && !reset
                    && (counter == 20'd999999);

    always @(posedge clk) begin
        if (reset) begin
            counter <= 20'd0;
        end
        else if (run_enable) begin
            if (counter == 20'd999999)
                counter <= 20'd0;
            else
                counter <= counter + 20'd1;
        end
        // While paused, hold the counter.
    end

endmodule