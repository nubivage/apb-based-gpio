`timescale 1ns/1ps

module tb_apb;

    //------------------------------------------------------------
    // APB Signals
    //------------------------------------------------------------
    reg         PCLK;
    reg         PRESETn;
    reg         PSEL;
    reg         PENABLE;
    reg         PWRITE;

    reg  [31:0] PADDR;
    reg  [31:0] PWDATA;

    wire        PREADY;
    wire [31:0] PRDATA;

    wire        IRQ;

    //------------------------------------------------------------
    // GPIO Interface Signals
    //------------------------------------------------------------
    wire        sys_clk;
    wire        sys_rst;

    wire        gpio_we;
    wire [31:0] gpio_addr;
    wire [31:0] gpio_dat_i;

    reg  [31:0] gpio_dat_o;
    reg         gpio_inta_o;

    //------------------------------------------------------------
    // DUT
    //------------------------------------------------------------
    apb_interface dut (
        .PCLK        (PCLK),
        .PRESETn     (PRESETn),
        .PSEL        (PSEL),
        .PENABLE     (PENABLE),
        .PWRITE      (PWRITE),
        .PREADY      (PREADY),

        .PWDATA      (PWDATA),
        .PADDR       (PADDR),

        .PRDATA      (PRDATA),
        .IRQ         (IRQ),

        .sys_clk     (sys_clk),
        .sys_rst     (sys_rst),

        .gpio_we     (gpio_we),
        .gpio_addr   (gpio_addr),
        .gpio_dat_i  (gpio_dat_i),

        .gpio_dat_o  (gpio_dat_o),
        .gpio_inta_o (gpio_inta_o)
    );

    //------------------------------------------------------------
    // Clock Generation (100 MHz)
    //------------------------------------------------------------
    initial begin
        PCLK = 0;
        forever #5 PCLK = ~PCLK;
    end

    //------------------------------------------------------------
    // Monitor
    //------------------------------------------------------------
    initial begin
        $monitor(
        "T=%0t PSEL=%b PEN=%b PWRITE=%b ADDR=%h WDATA=%h RDATA=%h PREADY=%b GPIO_WE=%b IRQ=%b",
            $time,
            PSEL,
            PENABLE,
            PWRITE,
            PADDR,
            PWDATA,
            PRDATA,
            PREADY,
            gpio_we,
            IRQ
        );
    end

    //------------------------------------------------------------
    // Test Sequence
    //------------------------------------------------------------
    initial begin

        //--------------------------------------------------------
        // Initialize
        //--------------------------------------------------------
        PRESETn     = 0;

        PSEL        = 0;
        PENABLE     = 0;
        PWRITE      = 0;

        PADDR       = 32'h00000000;
        PWDATA      = 32'h00000000;

        gpio_dat_o  = 32'h12345678;
        gpio_inta_o = 1'b0;

        //--------------------------------------------------------
        // Reset
        //--------------------------------------------------------
        #20;
        PRESETn = 1;

        //--------------------------------------------------------
        // Write Transaction
        //--------------------------------------------------------
        apb_write(32'h00000004,32'hDEADBEEF);

        //--------------------------------------------------------
        // Read Transaction
        //--------------------------------------------------------
        gpio_dat_o = 32'hA5A5A5A5;
        apb_read(32'h00000004);

        //--------------------------------------------------------
        // Test IRQ
        //--------------------------------------------------------
        gpio_inta_o = 1'b1;

        #20;

        gpio_inta_o = 1'b0;

        #20;

        $display("--------------------------------");
        $display("APB Interface Test Completed");
        $display("--------------------------------");

        $stop;

    end

    //------------------------------------------------------------
    // APB WRITE TASK
    //------------------------------------------------------------
    task apb_write;

        input [31:0] addr;
        input [31:0] data;

        begin

            @(posedge PCLK);

            PSEL    <= 1'b1;
            PENABLE <= 1'b0;
            PWRITE  <= 1'b1;

            PADDR   <= addr;
            PWDATA  <= data;

            @(posedge PCLK);

            PENABLE <= 1'b1;

            @(posedge PCLK);

            PSEL    <= 1'b0;
            PENABLE <= 1'b0;
            PWRITE  <= 1'b0;

        end

    endtask

    //------------------------------------------------------------
    // APB READ TASK
    //------------------------------------------------------------
    task apb_read;

        input [31:0] addr;

        begin

            @(posedge PCLK);

            PSEL    <= 1'b1;
            PENABLE <= 1'b0;
            PWRITE  <= 1'b0;

            PADDR   <= addr;

            @(posedge PCLK);

            PENABLE <= 1'b1;

            @(posedge PCLK);

            $display(
                "READ : ADDR=%h DATA=%h",
                addr,
                PRDATA
            );

            PSEL    <= 1'b0;
            PENABLE <= 1'b0;

        end

    endtask

endmodule
