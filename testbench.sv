// Testbench for updown_counter_4twice
// File: testbench.sv

module tb;

    logic clk;
    logic rst;
    logic dir_in;
    logic [3:0] count;

    // Enum used for readable stimulus
    typedef enum logic {DOWN = 1'b0, UP = 1'b1} dir_t;

    // Device under test
    updown_counter_4twice dut (
        .clk (clk),
        .rst (rst),
        .dir_in(dir_in),
        .count (count)
    );

    // 10 ns clock
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Print the count on every clock edge (shortly after the edge)
    always @(posedge clk) begin
        #1 $display("T=%0t | rst=%b dir=%s | count=%0d",
                    $time, rst, (dir_in ? "UP " : "DOWN"), count);
    end

    // Self-check: count how many consecutive clocks "4" appears in DOWN mode
    int fours_seen;
    logic [3:0] prev;

    initial begin
        fours_seen = 0;
        prev = 4'd0;
    end

    always @(posedge clk) begin
        #2;
        if (!rst && dir_in == DOWN && count == 4'd4) fours_seen++;
        if (count == 4'd3 && prev == 4'd4 && dir_in == DOWN) begin
            if (fours_seen == 2) $display(">>> PASS: 4 was counted twice while counting down");
            else $display(">>> FAIL: 4 appeared %0d time(s)", fours_seen);
            fours_seen = 0;
        end
        prev = count;
    end

    // Stimulus
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);

        // Reset
        rst = 1'b1;
        dir_in = UP;
        #12 rst = 1'b0;

        // Count UP for 9 clocks: 0 -> 9 (UP mode, 4 appears only once)
        dir_in = UP;
        repeat (9) @(negedge clk);

        // Count DOWN for 12 clocks: 8,7,6,5,4,4,3,2,1,0,15,14 (stimulus changes on negedge to avoid races)
        dir_in = DOWN;
        repeat (12) @(negedge clk);

        // Back UP for 6 clocks
        dir_in = UP;
        repeat (6) @(negedge clk);

        // Apply reset in the middle of operation
        rst = 1'b1;
        #12 rst = 1'b0;

        // Final DOWN run from 0 (wraps to 15 and passes 4 twice again)
        dir_in = DOWN;
        repeat (16) @(negedge clk);

        #20 $display("Simulation finished");
        $finish;
    end

endmodule
