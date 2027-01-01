
`timescale 1ns/1ps

module fifo_self_check;

reg clk, rst;
reg write_en, read_en;
reg [7:0] data_in;

wire [7:0] data_out;
wire full, empty;

integer i;
reg [7:0] held_data;

// DUT
fifo dut (
    .clk(clk),
    .rst(rst),
    .data_in(data_in),
    .data_out(data_out),
    .empty(empty),
    .full(full),
    .read_en(read_en),
    .write_en(write_en)
);

// Clock: 10 ns period
initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

// Write task
task fifo_write;
    input [7:0] value;
    begin
        @(negedge clk);
        data_in = value;
        write_en = 1;
        read_en = 0;

        @(posedge clk);
        #1;

        @(negedge clk);
        write_en = 0;
    end
endtask

// Read and verify task
task fifo_read_check;
    input [7:0] expected;
    begin
        @(negedge clk);
        read_en = 1;
        write_en = 0;

        @(posedge clk);
        #1;

        if (data_out !== expected)
            $fatal(1, "FAIL: Expected %h, received %h",
                   expected, data_out);

        @(negedge clk);
        read_en = 0;
    end
endtask

initial begin

    $dumpfile("fifo.vcd");
    $dumpvars(0, fifo_self_check);

    rst = 0;
    write_en = 0;
    read_en = 0;
    data_in = 0;

    // TEST 1: Reset
    repeat (2) @(negedge clk);
    #1;

    if (empty !== 1 || full !== 0 || data_out !== 0)
        $fatal(1, "FAIL: Reset");

    $display("PASS: Reset");

    @(negedge clk);
    rst = 1;

    // TEST 2: Single write and read
    fifo_write(8'hA5);

    if (empty !== 0)
        $fatal(1, "FAIL: FIFO should not be empty");

    $display("PASS: Single write");

    fifo_read_check(8'hA5);

    if (empty !== 1)
        $fatal(1, "FAIL: FIFO should be empty");

    $display("PASS: Single read");

    // TEST 3: Multiple writes
    for (i = 0; i < 16; i = i + 1)
        fifo_write(i + 1);

    if (full !== 1 || empty !== 0)
        $fatal(1, "FAIL: Full detection");

    $display("PASS: FIFO full detection");

    // TEST 4: Overflow protection
    held_data = data_out;
    fifo_write(8'hEE);

    if (full !== 1)
        $fatal(1, "FAIL: Overflow protection");

    $display("PASS: Overflow protection");

    // TEST 5: Read all 16 entries in order
    for (i = 0; i < 16; i = i + 1)
        fifo_read_check(i + 1);

    if (empty !== 1)
        $fatal(1, "FAIL: Empty detection");

    $display("PASS: FIFO data ordering");
    $display("PASS: FIFO empty detection");

    // TEST 6: Underflow protection
    held_data = data_out;

    @(negedge clk);
    read_en = 1;

    @(posedge clk);
    #1;

    if (empty !== 1 || data_out !== held_data)
        $fatal(1, "FAIL: Underflow protection");

    @(negedge clk);
    read_en = 0;

    $display("PASS: Underflow protection");

    // TEST 7: Simultaneous read and write
    fifo_write(8'hA1);
    fifo_write(8'hB2);

    @(negedge clk);
    write_en = 1;
    read_en = 1;
    data_in = 8'hC3;

    @(posedge clk);
    #1;

    if (data_out !== 8'hA1)
        $fatal(1, "FAIL: Simultaneous read data");

    if (full !== 0 || empty !== 0)
        $fatal(1, "FAIL: Simultaneous read/write flags");

    @(negedge clk);
    write_en = 0;
    read_en = 0;

    fifo_read_check(8'hB2);
    fifo_read_check(8'hC3);

    $display("PASS: Simultaneous read and write");

    // TEST 8: Simultaneous read/write while empty
    @(negedge clk);
    write_en = 1;
    read_en = 1;
    data_in = 8'h55;

    @(posedge clk);
    #1;

    if (empty !== 0)
        $fatal(1, "FAIL: Empty simultaneous operation");

    @(negedge clk);
    write_en = 0;
    read_en = 0;

    fifo_read_check(8'h55);

    $display("PASS: Simultaneous operation while empty");

    // TEST 9: Simultaneous read/write while full
    for (i = 0; i < 16; i = i + 1)
        fifo_write(i + 8'h20);

    @(negedge clk);
    write_en = 1;
    read_en = 1;
    data_in = 8'hFE;

    @(posedge clk);
    #1;

    if (data_out !== 8'h20)
        $fatal(1, "FAIL: Full simultaneous read");

    if (full !== 0)
        $fatal(1, "FAIL: Full simultaneous flags");

    @(negedge clk);
    write_en = 0;
    read_en = 0;

    // New value should NOT have been written because FIFO was full.
    for (i = 0; i < 15; i = i + 1)
        fifo_read_check(i + 8'h21);

    if (empty !== 1)
        $fatal(1, "FAIL: Final empty check");

    $display("PASS: Simultaneous operation while full");

    $display("--------------------------------");
    $display("ALL FIFO TESTS PASSED");
    $display("--------------------------------");

    $finish;

end

endmodule
