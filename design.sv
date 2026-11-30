// Code your design here
`timescale 1ns / 1ps

module top #(
    parameter CLK_FREQ_HZ = 50000000
)(
    input  wire       clk,
    input  wire       rst_n,
    output wire [3:0] hour_tens,
    output wire [3:0] hour_ones,
    output wire [3:0] min_tens,
    output wire [3:0] min_ones,
    output wire [3:0] sec_tens,
    output wire [3:0] sec_ones
);

    // Internal connecting wires
    wire       tick_1s;
    wire       min_tick;
    wire       hour_tick;
    wire [5:0] sec_count;
    wire [5:0] min_count;
    wire [4:0] hour_count;

    // 1. 1-second tick generator
    practice #(
        .CLK_FREQ_HZ(CLK_FREQ_HZ)
    ) u_tick_gen (
        .clk     (clk),
        .rst_n   (rst_n),
        .tick_1s (tick_1s)
    );

    // 2. Seconds counter (0-59)
    prac2 u_sec_cnt (
        .clk       (clk),
        .rst_n     (rst_n),
        .tick_1s   (tick_1s),
        .sec_count (sec_count),
        .min_tick  (min_tick)
    );

    // 3. Minutes counter (0-59)
    minutes_counter u_min_cnt (
        .clk       (clk),
        .rst_n     (rst_n),
        .min_tick  (min_tick),
        .min_count (min_count),
        .hour_tick (hour_tick)
    );

    // 4. Hours counter (0-23)
    hours_counter u_hour_cnt (
        .clk        (clk),
        .rst_n      (rst_n),
        .hour_tick  (hour_tick),
        .hour_count (hour_count)
    );

    // 5. Binary-to-BCD display controller
    display_ctrl u_disp_ctrl (
        .hour_count (hour_count),
        .min_count  (min_count),
        .sec_count  (sec_count),
        .hour_tens  (hour_tens),
        .hour_ones  (hour_ones),
        .min_tens   (min_tens),
        .min_ones   (min_ones),
        .sec_tens   (sec_tens),
        .sec_ones   (sec_ones)
    );

endmodule


`timescale 1ns / 1ps

module practice #(
    parameter CLK_FREQ_HZ = 50000000
)(
    input  wire clk,
    input  wire rst_n,
    output wire tick_1s
);

    localparam integer MAX_COUNT = (CLK_FREQ_HZ > 0) ? (CLK_FREQ_HZ - 1) : 0;

    reg [31:0] count;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count <= 32'd0;
        end else if (count >= MAX_COUNT) begin
            count <= 32'd0;
        end else begin
            count <= count + 32'd1;
        end
    end

    assign tick_1s = (count == MAX_COUNT);

endmodule

module prac2 (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tick_1s,
    output reg  [5:0] sec_count,
    output wire       min_tick
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sec_count <= 6'd0;
        end else if (tick_1s) begin
            if (sec_count >= 6'd59) begin
                sec_count <= 6'd0;
            end else begin
                sec_count <= sec_count + 6'd1;
            end
        end
    end

    // Generates a 1-clock-cycle pulse when rolling over from 59 to 0
    assign min_tick = (sec_count == 6'd59) && tick_1s;

endmodule

module minutes_counter (
        input  wire       clk,
        input  wire       rst_n,
        input  wire       min_tick,
        output reg  [5:0] min_count,
        output reg        hour_tick
    );
    
        always @(posedge clk or negedge rst_n) begin
            if (!rst_n) begin
                min_count <= 6'd0;
                hour_tick <= 1'b0;
            end else begin
                // Default: keep hour_tick low unless a 59 -> 00 rollover occurs
                hour_tick <= 1'b0;
    
                if (min_tick) begin
                    if (min_count == 6'd59) begin
                        min_count <= 6'd0;
                        hour_tick <= 1'b1;
                    end else begin
                        min_count <= min_count + 6'd1;
                    end
                end
            end
        end
    
endmodule

module hours_counter (
    input wire clk,
    input wire rst_n,
    input wire hour_tick,
    output reg [4:0] hour_count
);

    // 24-hour modulo counter
    always @(posedge clk or negedge rst_n)
    begin
        if (rst_n == 1'b0)
        begin
            hour_count <= 5'd0;
        end
        else if (hour_tick == 1'b1)
        begin
            if (hour_count == 5'd23)
                hour_count <= 5'd0;
            else
                hour_count <= hour_count + 1'b1;
        end
    end

endmodule

module display_ctrl(
    input wire [4:0] hour_count,
    input wire [5:0] min_count,
    input wire [5:0] sec_count,

    output reg [3:0] hour_tens,
    output reg [3:0] hour_ones,

    output reg [3:0] min_tens,
    output reg [3:0] min_ones,

    output reg [3:0] sec_tens,
    output reg [3:0] sec_ones
);

// Combinational logic for binary to BCD conversion

always @(*) begin

    // Convert hours
    hour_tens = hour_count / 10;
    hour_ones = hour_count % 10;

    // Convert minutes
    min_tens = min_count / 10;
    min_ones = min_count % 10;

    // Convert seconds
    sec_tens = sec_count / 10;
    sec_ones = sec_count % 10;

end

endmodule