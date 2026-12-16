
`timescale 1ns/1ps

module tb_ram_auto;

    parameter MEM_DEPTH = 256;
    parameter MEM_WIDTH = 32;
    parameter ADDR_WIDTH = $clog2(MEM_DEPTH);

    reg clk;
    reg rst;

    reg wr_en;
    reg [ADDR_WIDTH-1:0] wr_addr;
    reg [MEM_WIDTH-1:0] wr_data;

    reg rd_en;
    reg [ADDR_WIDTH-1:0] rd_addr;
    wire [MEM_WIDTH-1:0] rd_data;

    reg [MEM_WIDTH-1:0] expected_data;

    integer i;
    integer errors;
    integer tested;

    mem_ctrl #(
        .MEM_DEPTH(MEM_DEPTH),
        .MEM_WIDTH(MEM_WIDTH)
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

        expected_data = 0;
        errors = 0;
        tested = 0;

        #20;
        rst = 0;

        // Write all memory locations

        $display("WRITE PHASE STARTED");

        for (i = 0; i < MEM_DEPTH; i = i + 1) begin

            @(negedge clk);
            wr_en = 1;
            wr_addr = i;
            wr_data = i;

        end

        @(negedge clk);
        wr_en = 0;

        $display("WRITE PHASE COMPLETED");

        // Read and verify all memory locations

        $display("READ PHASE STARTED");

        for (i = 0; i < MEM_DEPTH; i = i + 1) begin

            @(negedge clk);
            rd_en = 1;
            rd_addr = i;
            expected_data = i;

            @(posedge clk);
            #1;

            tested = tested + 1;

            if (rd_data !== expected_data) begin

                errors = errors + 1;

                $display(
                    "ERROR: Address=%0d Expected=%h Received=%h",
                    i, expected_data, rd_data
                );

            end

        end

        @(negedge clk);
        rd_en = 0;

        // Final result

        $display("--------------------------------");
        $display("MEMORY TEST COMPLETE");
        $display("Addresses tested : %0d", tested);
        $display("Errors           : %0d", errors);

        if (errors == 0)
            $display("RESULT           : PASS");
        else
            $display("RESULT           : FAIL");

        $display("--------------------------------");

        #10;
        $finish;

    end

endmodule
