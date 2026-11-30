`timescale 1ns/1ps

module tb_digital_clock_top;

    // Inputs
    reg clk;
    reg rst_n;

    // Outputs
    wire [3:0] hour_tens;
    wire [3:0] hour_ones;
    wire [3:0] min_tens;
    wire [3:0] min_ones;
    wire [3:0] sec_tens;
    wire [3:0] sec_ones;

    // Instantiate Digital Clock
    digital_clock_top #(
        .CLK_FREQ_HZ(4)
    ) DUT (
        .clk(clk),
        .rst_n(rst_n),

        .hour_tens(hour_tens),
        .hour_ones(hour_ones),

        .min_tens(min_tens),
        .min_ones(min_ones),

        .sec_tens(sec_tens),
        .sec_ones(sec_ones)
    );

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test sequence
    initial begin

        $dumpfile("digital_clock.vcd");
        $dumpvars(0, tb_digital_clock_top);

        $display("--------------------------------");
        $display(" DIGITAL CLOCK SIMULATION START ");
        $display("--------------------------------");

        // Apply reset
        rst_n = 0;

        repeat (5) @(negedge clk);

        // Release reset
        rst_n = 1;

        $display("Reset released at time = %0t", $time);

        // Allow clock to run for 1000 cycles
        repeat (1000) @(posedge clk);

        $display("--------------------------------");
        $display(" FINAL DIGITAL CLOCK OUTPUT");
        $display("Time = %0d%0d:%0d%0d:%0d%0d",
            hour_tens, hour_ones,
            min_tens, min_ones,
            sec_tens, sec_ones);

        $display("--------------------------------");
        $display(" SIMULATION COMPLETED");
        $display("--------------------------------");

        $finish;

    end

    // Monitor clock output
    initial begin

        $monitor("Simulation time = %0t | Clock = %0d%0d:%0d%0d:%0d%0d",
            $time,
            hour_tens, hour_ones,
            min_tens, min_ones,
            sec_tens, sec_ones);

    end

endmodule
