
`timescale 1ns/1ps

module tb_ram_basic;

    reg clk;
    reg rst;

    reg wr_en;
    reg [7:0] wr_addr;
    reg [31:0] wr_data;

    reg rd_en;
    reg [7:0] rd_addr;
    wire [31:0] rd_data;

    mem_ctrl #(
        .MEM_DEPTH(256),
        .MEM_WIDTH(32)
    ) dut (
        .clk(clk),
        .rst(rst),
        .i_wr_en(wr_en),
        .i_wr_addr(wr_addr),
        .i_wr_data(wr_data),
        .i_rd_en(rd_en),
        .i_rd_addr(rd_addr),
        .o_rd_data(rd_data)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin

        rst = 1;
        wr_en = 0;
        wr_addr = 0;
        wr_data = 0;
        rd_en = 0;
        rd_addr = 0;

        #20;
        rst = 0;

        // Write address 10
        @(negedge clk);
        wr_en = 1;
        wr_addr = 8'd10;
        wr_data = 32'hAABBCCDD;

        // Read address 10
        @(negedge clk);
        wr_en = 0;
        rd_en = 1;
        rd_addr = 8'd10;

        @(posedge clk);
        #1;
        $display("Address 10 = %h", rd_data);

        // Write address 20
        @(negedge clk);
        rd_en = 0;
        wr_en = 1;
        wr_addr = 8'd20;
        wr_data = 32'h12345678;

        // Read address 20
        @(negedge clk);
        wr_en = 0;
        rd_en = 1;
        rd_addr = 8'd20;

        @(posedge clk);
        #1;
        $display("Address 20 = %h", rd_data);

        // Simultaneous write and read
        @(negedge clk);
        wr_en = 1;
        wr_addr = 8'd30;
        wr_data = 32'hDEADBEEF;

        rd_en = 1;
        rd_addr = 8'd10;

        @(posedge clk);
        #1;
        $display("Simultaneous read = %h", rd_data);

        // Read address 30
        @(negedge clk);
        wr_en = 0;
        rd_addr = 8'd30;

        @(posedge clk);
        #1;
        $display("Address 30 = %h", rd_data);

        @(negedge clk);
        rd_en = 0;

        #10;
        $finish;

    end

endmodule
