`timescale 1ns/10ps

module tb_ram_3_1;

    reg         clk;
    reg         write_en;
    reg  [7:0]  write_addr;
    reg  [31:0] write_data;
    reg         read_en;
    reg  [7:0]  read_addr;
    wire [31:0] read_data;

    // Instantiate the 32-bit x 256-location True Dual-Port RAM
    ram_dp #(
        .DataWidth(32),
        .DataDepth(256),
        .AddrWidth(8),
        .MaskEnable(0),
        .VendorImpl("")
    ) uut (
        .write_clk(clk),
        .write_en(write_en),
        .write_addr(write_addr),
        .write_data(write_data),
        .write_mask(32'd0),
        .read_clk(clk),
        .read_en(read_en),
        .read_addr(read_addr),
        .read_data(read_data)
    );

    // 100 MHz Clock (10 ns period)
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        // Initialize signals
        write_en   = 0;
        write_addr = 0;
        write_data = 0;
        read_en    = 0;
        read_addr  = 0;

        #20;

        // 1. Write data to one address using Port A (Addr 0x10 <- 0xDEADBEEF)
        @(posedge clk);
        write_en   <= 1'b1;
        write_addr <= 8'h10;
        write_data <= 32'hDEADBEEF;

        @(posedge clk);
        write_en   <= 1'b0;

        #20;

        // 2. Read that address using Port B (Addr 0x10)
        @(posedge clk);
        read_en   <= 1'b1;
        read_addr <= 8'h10;

        @(posedge clk);
        read_en   <= 1'b0;

        #20;

        // 3. Write different data to another address and read it back (Addr 0x25 <- 0xCAFEBABE)
        @(posedge clk);
        write_en   <= 1'b1;
        write_addr <= 8'h25;
        write_data <= 32'hCAFEBABE;

        @(posedge clk);
        write_en   <= 1'b0;
        read_en    <= 1'b1;
        read_addr  <= 8'h25;

        @(posedge clk);
        read_en    <= 1'b0;

        #20;

        // 4. Access different addresses through both ports simultaneously
        // Write 0x12345678 to Addr 0x50 (Port A) while reading Addr 0x10 (Port B)
        @(posedge clk);
        write_en   <= 1'b1;
        write_addr <= 8'h50;
        write_data <= 32'h12345678;
        read_en    <= 1'b1;
        read_addr  <= 8'h10;

        @(posedge clk);
        write_en   <= 1'b0;
        read_en    <= 1'b0;

        #30;
        $finish;
    end

endmodule