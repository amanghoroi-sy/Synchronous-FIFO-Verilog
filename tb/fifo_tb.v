module fifo_tb;

reg clk, rst, write_en, read_en;
reg [7:0] data_in;

wire [7:0] data_out;

wire full, empty;

fifo d1(.clk(clk),
        .rst(rst),
        .data_in(data_in),
        .data_out(data_out),
        .empty(empty),
        .full(full),
        .read_en(read_en),
        .write_en(write_en));

initial begin
    $dumpfile("fifo.vcd");
    $dumpvars(0, fifo_tb);

    clk = 0;
    rst = 0;
    write_en = 0;
    read_en = 0;
    data_in = 0;

    // Reset
    #12;
    rst = 1;

    // Test 1: Write four values
    @(negedge clk);
    write_en = 1;
    data_in = 8'd10;

    @(negedge clk);
    data_in = 8'd20;

    @(negedge clk);
    data_in = 8'd30;

    @(negedge clk);
    data_in = 8'd40;

    @(negedge clk);
    write_en = 0;

    // Test 2: Read two values
    read_en = 1;

    @(negedge clk);
    @(negedge clk);
    read_en = 0;

    // Test 3: Write until FIFO is full
    write_en = 1;

    repeat (14) begin
        @(negedge clk);
        data_in = data_in + 1;
    end

    @(negedge clk);
    write_en = 0;

    // Test 4: Attempt writing when full
    @(negedge clk);
    write_en = 1;
    data_in = 8'd200;

    @(negedge clk);
    write_en = 0;

    // Test 5: Read until empty
    read_en = 1;

    repeat (16) @(negedge clk);

    read_en = 0;

    // Test 6: Attempt reading when empty
    @(negedge clk);
    read_en = 1;

    @(negedge clk);
    read_en = 0;

    // Test 7: Simultaneous read and write
    @(negedge clk);
    write_en = 1;
    data_in = 8'd77;

    @(negedge clk);
    read_en = 1;
    data_in = 8'd88;

    @(negedge clk);
    data_in = 8'd99;

    @(negedge clk);
    write_en = 0;
    read_en = 0;

    #20;

    $finish;
end

always #5 clk = ~clk;
endmodule