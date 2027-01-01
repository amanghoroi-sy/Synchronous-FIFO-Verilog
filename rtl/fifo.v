module fifo(clk, rst, data_in, data_out, empty, full,read_en, write_en);

input clk, rst;
input read_en, write_en;

output full, empty;
reg [4:0] count;

reg [7:0] memory [0:15];
input [7:0] data_in;
output reg [7:0] data_out;

reg [3:0] write_ptr, read_ptr;

assign empty = (count == 0);
assign full = (count == 16);

always @(posedge clk or negedge rst) begin
    if (!rst) begin
        data_out <= 0;
        read_ptr <= 0;
        write_ptr <= 0;
        count <= 0;
    end    

    else begin
        if (write_en && !full) begin
            memory[write_ptr] <= data_in;
            write_ptr <= write_ptr +1;
        end

        if (read_en && !empty) begin
            data_out <= memory[read_ptr];
            read_ptr <= read_ptr + 1;            
        end
        if (write_en && !full && !(read_en && !empty))
        count <= count + 1'b1;

        else if (read_en && !empty && !(write_en && !full))
        count <= count - 1'b1;
    end
end
    
endmodule