module apb_interface (
    input         PCLK,
    input         PRESETn,
    input         PSEL,
    input         PENABLE,
    input         PWRITE,
    output        PREADY,

    input  [31:0] PWDATA,
    input  [31:0] PADDR,

    input  [31:0] gpio_dat_o,
    input         gpio_inta_o,

    output [31:0] PRDATA,
    output        IRQ,

    output        sys_clk,
    output        sys_rst,
    output        gpio_we,

    output [31:0] gpio_addr,
    output [31:0] gpio_dat_i
);

    //------------------------------------------------------------
    // Pass-through signals
    //------------------------------------------------------------
    assign sys_clk   = PCLK;
    assign sys_rst   = ~PRESETn;
    assign gpio_addr = PADDR;
    assign IRQ       = gpio_inta_o;

    //------------------------------------------------------------
    // APB State Machine
    //------------------------------------------------------------
    localparam IDLE   = 2'b00;
    localparam SETUP  = 2'b01;
    localparam ENABLE = 2'b10;

    reg [1:0] pr_st, nt_st;

    // State register
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn)
            pr_st <= IDLE;
        else
            pr_st <= nt_st;
    end

    // Next-state logic
    always @(*) begin
        case (pr_st)

            IDLE:
                if (PSEL && !PENABLE)
                    nt_st = SETUP;
                else
                    nt_st = IDLE;

            SETUP:
                if (PSEL && PENABLE)
                    nt_st = ENABLE;
                else if (!PSEL)
                    nt_st = IDLE;
                else
                    nt_st = SETUP;

            ENABLE:
                if (!PSEL)
                    nt_st = IDLE;
                else if (PSEL && !PENABLE)
                    nt_st = SETUP;
                else
                    nt_st = ENABLE;

            default:
                nt_st = IDLE;

        endcase
    end

    //------------------------------------------------------------
    // APB Outputs
    //------------------------------------------------------------

    // Slave ready
    assign PREADY = (pr_st == ENABLE);

    // Valid write transfer
    assign gpio_we =
        (PSEL && PENABLE && PWRITE);

    // Write data to GPIO
    assign gpio_dat_i =
        (PSEL && PENABLE && PWRITE) ?
            PWDATA : 32'h00000000;

    // Read data from GPIO
    assign PRDATA =
        (PSEL && PENABLE && !PWRITE) ?
            gpio_dat_o : 32'h00000000;

endmodule
