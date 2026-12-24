module seven_seg_driver (
    input  wire        clk,
    input  wire [15:0] digits,

    output reg  [6:0]  seg,
    output reg  [3:0]  an,
    output reg         dp
);

    reg [17:0] refresh_counter = 18'd0;
    reg [3:0] selected_digit;

    always @(posedge clk) begin
        refresh_counter <= refresh_counter + 18'd1;
    end

    // Select which display digit is currently active.
    always @(*) begin
        selected_digit = 4'd0;
        an = 4'b1111;
        dp = 1'b1;

        case (refresh_counter[17:16])

            2'b00: begin
                selected_digit = digits[3:0];
                an = 4'b1110;  // Rightmost: hundredths
            end

            2'b01: begin
                selected_digit = digits[7:4];
                an = 4'b1101;  // Tenths
            end

            2'b10: begin
                selected_digit = digits[11:8];
                an = 4'b1011;  // Ones of seconds
                dp = 1'b0;    // Decimal point after seconds
            end

            2'b11: begin
                selected_digit = digits[15:12];
                an = 4'b0111;  // Leftmost: tens of seconds
            end

        endcase
    end

    // Convert BCD into active-low segment patterns.
    // seg[6:0] = {g, f, e, d, c, b, a}
    always @(*) begin
        case (selected_digit)
            4'd0: seg = 7'b1000000;
            4'd1: seg = 7'b1111001;
            4'd2: seg = 7'b0100100;
            4'd3: seg = 7'b0110000;
            4'd4: seg = 7'b0011001;
            4'd5: seg = 7'b0010010;
            4'd6: seg = 7'b0000010;
            4'd7: seg = 7'b1111000;
            4'd8: seg = 7'b0000000;
            4'd9: seg = 7'b0010000;

            default: seg = 7'b1111111; // Blank
        endcase
    end

endmodule