
`timescale 1ns/1ps

module tb_ram_latency;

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

        // Write 100 to address 0

        @(negedge clk);
        wr_en = 1;
        wr_addr = 8'd0;
        wr_data = 32'd100;

        // Write 200 to address 1

        @(negedge clk);
        wr_addr = 8'd1;
        wr_data = 32'd200;

        // Read address 0

        @(negedge clk);
        wr_en = 0;
        rd_en = 1;
        rd_addr = 8'd0;

        @(posedge clk);
        #1;

        $display("Initial output = %0d", rd_data);

        // Change read address to 1

        @(negedge clk);
        rd_addr = 8'd1;

        $display(
            "Time=%0t Address applied=%0d",
            $time, rd_addr
        );

        // Check before positive clock edge

        #1;

        $display(
            "Time=%0t Before clock edge: Data=%0d",
            $time, rd_data
        );

        // Check after positive clock edge

        @(posedge clk);
        #1;

        $display(
            "Time=%0t After clock edge: Data=%0d",
            $time, rd_data
        );

        if (rd_data === 32'd200)
            $display("READ LATENCY TEST: PASS");
        else
            $display("READ LATENCY TEST: FAIL");

        @(negedge clk);
        rd_en = 0;

        #10;
        $finish;

    end

endmodule
