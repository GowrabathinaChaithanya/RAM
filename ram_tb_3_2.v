`timescale 1ns/10ps

module tb_ram_3_2;

    reg         clk;
    reg         write_en;
    reg  [7:0]  write_addr;
    reg  [31:0] write_data;
    reg         read_en;
    reg  [7:0]  read_addr;
    wire [31:0] read_data;

    integer i;
    integer error_count;
    reg [31:0] expected_data;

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
        write_en    = 0;
        write_addr  = 0;
        write_data  = 0;
        read_en     = 0;
        read_addr   = 0;
        error_count = 0;

        #20;

        
        // Step 1: Write all 256 locations via Port A
        
        for (i = 0; i < 256; i = i + 1) begin
            @(posedge clk);
            write_en   <= 1'b1;
            write_addr <= i[7:0];
            write_data <= i[31:0]; // 00000000 to 000000FF
        end

        // Finish final write
        @(posedge clk);
        write_en <= 1'b0;

        #20;

        
        // Step 2 & Step 3: Read via Port B & Check
       
        for (i = 0; i < 256; i = i + 1) begin
            // Apply read address
            @(posedge clk);
            read_en   <= 1'b1;
            read_addr <= i[7:0];

            // Wait 1 clock cycle for synchronous read output
            @(posedge clk);
            #1;

            expected_data = i[31:0];
            if (read_data !== expected_data) begin
                $display("ERROR at Address %0d (0x%02h): Expected = 0x%08h, Received = 0x%08h",
                         i, i[7:0], expected_data, read_data);
                error_count = error_count + 1;
            end
        end

        read_en <= 1'b0;
        #20;

       
        $display("----------------------------------------");
        $display("MEMORY TEST COMPLETE");
        $display("Addresses tested : 256");
        $display("Errors           : %0d", error_count);
        if (error_count == 0)
            $display("RESULT           : PASS");
        else
            $display("RESULT           : FAIL");
        $display("----------------------------------------");

        $finish;
    end

endmodule