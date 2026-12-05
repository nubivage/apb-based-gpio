module top_module (
    input         pclk,
    input         presetn,          // Active-low reset
    input         psel,
    input         penable,
    input         pwrite,
    input  [31:0] paddr,
    input  [31:0] pwdata,
    input  [31:0] aux_in,
    input         ext_clk_pad_i,

    output        pready,
    output [31:0] prdata,
    output        irq,

    inout  [31:0] io_pad
);

    //------------------------------------------------------------
    // Internal Signals
    //------------------------------------------------------------
    wire         sys_clk;
    wire         sys_rst;

    wire         gpio_we;
    wire         gpio_inta_o;

    wire [31:0]  gpio_addr;
    wire [31:0]  gpio_dat_i;
    wire [31:0]  gpio_dat_o;

    wire [31:0]  aux_i;

    wire [31:0]  out_pad_o;
    wire [31:0]  oen_padoen_o;
    wire [31:0]  in_pad_i;

    //------------------------------------------------------------
    // APB Interface
    //------------------------------------------------------------
    apb_interface APB (
        .PCLK        (pclk),
        .PRESETn     (presetn),
        .PSEL        (psel),
        .PENABLE     (penable),
        .PWRITE      (pwrite),
        .PREADY      (pready),
        .PWDATA      (pwdata),
        .PADDR       (paddr),
        .PRDATA      (prdata),
        .IRQ         (irq),

        .sys_clk     (sys_clk),
        .sys_rst     (sys_rst),

        .gpio_we     (gpio_we),
        .gpio_addr   (gpio_addr),
        .gpio_dat_i  (gpio_dat_i),
        .gpio_dat_o  (gpio_dat_o),
        .gpio_inta_o (gpio_inta_o)
    );

    //------------------------------------------------------------
    // Auxiliary Input Interface
    //------------------------------------------------------------
    aux_interface AUX (
        .sys_clk (sys_clk),
        .sys_rst (sys_rst),
        .aux_in  (aux_in),
        .aux_i   (aux_i)
    );

    //------------------------------------------------------------
    // GPIO Registers
    //------------------------------------------------------------
    gpio_registers GPIO (
        .sys_clk       (sys_clk),
        .sys_rst       (sys_rst),

        .gpio_we       (gpio_we),
        .gpio_adr      (gpio_addr),
        .gpio_dat_i    (gpio_dat_i),
        .gpio_dat_o    (gpio_dat_o),

        .gpio_inta_o   (gpio_inta_o),

        .aux_i         (aux_i),

        .out_pad_o     (out_pad_o),
        .oen_padoen_o  (oen_padoen_o),
        .in_pad_i      (in_pad_i),

        .gpio_eclk     (ext_clk_pad_i)
    );

    //------------------------------------------------------------
    // I/O Pad Interface
    //------------------------------------------------------------
    io_interface IO (
        .out_pad_o      (out_pad_o),
        .oen_padoen_o   (oen_padoen_o),
        .in_pad_i       (in_pad_i),
        .io_pad_i       (io_pad)
    );

endmodule
