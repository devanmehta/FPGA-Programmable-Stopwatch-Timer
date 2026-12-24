module timer_datapath (
    input  wire        clk,
    input  wire        init_load,
    input  wire        run_enable,
    input  wire        tick_10ms,
    input  wire [1:0]  mode,
    input  wire [7:0]  preset,

    output reg  [15:0] digits = 16'h0000,
    output wire        at_limit
);

    // Capture the mode when loading the initial time.
    reg [1:0] active_mode = 2'b00;

    // Modes 00 and 10 count up.
    // Modes 01 and 11 count down.
    wire count_down;
    assign count_down = active_mode[0];

    assign at_limit = count_down
                    ? (digits == 16'h0000)
                    : (digits == 16'h9999);

    always @(posedge clk) begin

        // Loading has priority over counting.
        if (init_load) begin
            active_mode <= mode;

            case (mode)
                2'b00: digits <= 16'h0000;
                2'b01: digits <= 16'h9999;
                2'b10: digits <= {preset, 8'h00};
                2'b11: digits <= {preset, 8'h00};
            endcase
        end

        else if (run_enable && tick_10ms && !at_limit) begin

            if (!count_down) begin
                // Count UP by one hundredth.
                if (digits[3:0] != 4'd9) begin
                    digits[3:0] <= digits[3:0] + 4'd1;
                end
                else begin
                    digits[3:0] <= 4'd0;

                    if (digits[7:4] != 4'd9) begin
                        digits[7:4] <= digits[7:4] + 4'd1;
                    end
                    else begin
                        digits[7:4] <= 4'd0;

                        if (digits[11:8] != 4'd9) begin
                            digits[11:8] <= digits[11:8] + 4'd1;
                        end
                        else begin
                            digits[11:8] <= 4'd0;
                            digits[15:12] <= digits[15:12] + 4'd1;
                        end
                    end
                end
            end

            else begin
                // Count DOWN by one hundredth.
                if (digits[3:0] != 4'd0) begin
                    digits[3:0] <= digits[3:0] - 4'd1;
                end
                else begin
                    digits[3:0] <= 4'd9;

                    if (digits[7:4] != 4'd0) begin
                        digits[7:4] <= digits[7:4] - 4'd1;
                    end
                    else begin
                        digits[7:4] <= 4'd9;

                        if (digits[11:8] != 4'd0) begin
                            digits[11:8] <= digits[11:8] - 4'd1;
                        end
                        else begin
                            digits[11:8] <= 4'd9;
                            digits[15:12] <= digits[15:12] - 4'd1;
                        end
                    end
                end
            end
        end
    end

endmodule