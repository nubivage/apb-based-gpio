module gpio_registers (
    input         sys_clk,
    input         sys_rst,
    input         gpio_we,

    input  [31:0] gpio_adr,
    input  [31:0] gpio_dat_i,

    output reg [31:0] gpio_dat_o,
    output reg        gpio_inta_o,

    input  [31:0] aux_i,

    output [31:0] out_pad_o,
    output [31:0] oen_padoen_o,

    input  [31:0] in_pad_i,
    input         gpio_eclk
);

    //------------------------------------------------------------
    // Register Address Map
    //------------------------------------------------------------
    localparam GPIO_RGPIO_IN    = 32'h0000_0000;
    localparam GPIO_RGPIO_OUT   = 32'h0000_0004;
    localparam GPIO_RGPIO_OE    = 32'h0000_0008;
    localparam GPIO_RGPIO_INTE  = 32'h0000_000C;
    localparam GPIO_RGPIO_PTRIG = 32'h0000_0010;
    localparam GPIO_RGPIO_AUX   = 32'h0000_0014;
    localparam GPIO_RGPIO_CTRL  = 32'h0000_0018;
    localparam GPIO_RGPIO_INTS  = 32'h0000_001C;
    localparam GPIO_RGPIO_ECLK  = 32'h0000_0020;
    localparam GPIO_RGPIO_NEC   = 32'h0000_0024;

    localparam CTRL_INTE = 1'b0;
    localparam CTRL_INTS = 1'b1;

    //------------------------------------------------------------
    // GPIO Registers
    //------------------------------------------------------------
    reg [31:0] rgpio_in;
    reg [31:0] rgpio_out;
    reg [31:0] rgpio_oe;
    reg [31:0] rgpio_inte;
    reg [31:0] rgpio_ptrig;
    reg [31:0] rgpio_aux;
    reg [31:0] rgpio_ints;
    reg [31:0] rgpio_eclk;
    reg [31:0] rgpio_nec;

    reg [1:0]  rgpio_ctrl;

    reg [31:0] pextc_sampled;
    reg [31:0] nextc_sampled;
    reg [31:0] in_mux;
    reg [31:0] data_reg;

    wire [31:0] w1, w2, w3, w4, w5, w6;

    //------------------------------------------------------------
    // RGPIO_OUT Register
    //------------------------------------------------------------
    always @(posedge sys_clk) begin
        if (sys_rst)
            rgpio_out <= 32'h0000_0000;
        else if (gpio_we && (gpio_adr == GPIO_RGPIO_OUT))
            rgpio_out <= gpio_dat_i;
    end

    //------------------------------------------------------------
    // RGPIO_OE Register
    //------------------------------------------------------------
    always @(posedge sys_clk) begin
        if (sys_rst)
            rgpio_oe <= 32'h0000_0000;
        else if (gpio_we && (gpio_adr == GPIO_RGPIO_OE))
            rgpio_oe <= gpio_dat_i;
    end

    //------------------------------------------------------------
    // RGPIO_INTE Register
    //------------------------------------------------------------
    always @(posedge sys_clk) begin
        if (sys_rst)
            rgpio_inte <= 32'h0000_0000;
        else if (gpio_we && (gpio_adr == GPIO_RGPIO_INTE))
            rgpio_inte <= gpio_dat_i;
    end

    //------------------------------------------------------------
    // RGPIO_PTRIG Register
    //------------------------------------------------------------
    always @(posedge sys_clk) begin
        if (sys_rst)
            rgpio_ptrig <= 32'h0000_0000;
        else if (gpio_we && (gpio_adr == GPIO_RGPIO_PTRIG))
            rgpio_ptrig <= gpio_dat_i;
    end

    //------------------------------------------------------------
    // RGPIO_AUX Register
    //------------------------------------------------------------
    always @(posedge sys_clk) begin
        if (sys_rst)
            rgpio_aux <= 32'h0000_0000;
        else if (gpio_we && (gpio_adr == GPIO_RGPIO_AUX))
            rgpio_aux <= gpio_dat_i;
    end

    //------------------------------------------------------------
    // RGPIO_ECLK Register
    //------------------------------------------------------------
    always @(posedge sys_clk) begin
        if (sys_rst)
            rgpio_eclk <= 32'h0000_0000;
        else if (gpio_we && (gpio_adr == GPIO_RGPIO_ECLK))
            rgpio_eclk <= gpio_dat_i;
    end

    //------------------------------------------------------------
    // RGPIO_NEC Register
    //------------------------------------------------------------
    always @(posedge sys_clk) begin
        if (sys_rst)
            rgpio_nec <= 32'h0000_0000;
        else if (gpio_we && (gpio_adr == GPIO_RGPIO_NEC))
            rgpio_nec <= gpio_dat_i;
    end

    //------------------------------------------------------------
    // RGPIO_CTRL Register
    //------------------------------------------------------------
    always @(posedge sys_clk) begin
        if (sys_rst)
            rgpio_ctrl <= 2'b00;

        else if (gpio_we && (gpio_adr == GPIO_RGPIO_CTRL))
            rgpio_ctrl <= gpio_dat_i[1:0];

        else if (rgpio_ctrl[CTRL_INTE])
            rgpio_ctrl <= {
                            (rgpio_ctrl[CTRL_INTS] | gpio_inta_o),
                            rgpio_ctrl[CTRL_INTE]
                          };
    end

    //------------------------------------------------------------
    // Interrupt Generation Logic
    //------------------------------------------------------------
    assign w1 = rgpio_in ^ in_mux;
    assign w2 = rgpio_ptrig ~^ in_mux;
    assign w3 = w1 & w2 & rgpio_inte;
    assign w4 = w3 | rgpio_ints;

    //------------------------------------------------------------
    // RGPIO_INTS Register
    //------------------------------------------------------------
    always @(posedge sys_clk) begin
        if (sys_rst)
            rgpio_ints <= 32'h0000_0000;

        else if (gpio_we && (gpio_adr == GPIO_RGPIO_INTS))
            rgpio_ints <= gpio_dat_i;

        else if (rgpio_ctrl[CTRL_INTE])
            rgpio_ints <= w4;
    end

    //------------------------------------------------------------
    // External Clock Sampling
    //------------------------------------------------------------
    always @(posedge gpio_eclk) begin
        if (sys_rst)
            pextc_sampled <= 32'h0000_0000;
        else
            pextc_sampled <= in_pad_i;
    end

    always @(negedge gpio_eclk) begin
        if (sys_rst)
            nextc_sampled <= 32'h0000_0000;
        else
            nextc_sampled <= in_pad_i;
    end

    //------------------------------------------------------------
    // Input Multiplexer
    //------------------------------------------------------------
    always @(*) begin

        if (&rgpio_eclk) begin

            if (rgpio_nec == 32'h0000_0000)
                in_mux = pextc_sampled;
            else
                in_mux = nextc_sampled;

        end
        else begin
            in_mux = in_pad_i;
        end

    end

    //------------------------------------------------------------
    // RGPIO_IN Register
    //------------------------------------------------------------
    always @(posedge sys_clk) begin
        if (sys_rst)
            rgpio_in <= 32'h0000_0000;
        else
            rgpio_in <= in_mux;
    end

    //------------------------------------------------------------
    // Read Data Multiplexer
    //------------------------------------------------------------
    always @(*) begin

        case (gpio_adr)

            GPIO_RGPIO_IN:
                data_reg = rgpio_in;

            GPIO_RGPIO_OUT:
                data_reg = rgpio_out;

            GPIO_RGPIO_OE:
                data_reg = rgpio_oe;

            GPIO_RGPIO_INTE:
                data_reg = rgpio_inte;

            GPIO_RGPIO_PTRIG:
                data_reg = rgpio_ptrig;

            GPIO_RGPIO_AUX:
                data_reg = rgpio_aux;

            GPIO_RGPIO_CTRL:
                data_reg = {30'b0, rgpio_ctrl};

            GPIO_RGPIO_INTS:
                data_reg = rgpio_ints;

            GPIO_RGPIO_ECLK:
                data_reg = rgpio_eclk;

            GPIO_RGPIO_NEC:
                data_reg = rgpio_nec;

            default:
                data_reg = 32'h0000_0000;

        endcase

    end

    //------------------------------------------------------------
    // Registered Read Data
    //------------------------------------------------------------
    always @(posedge sys_clk) begin

        if (sys_rst)
            gpio_dat_o <= 32'h0000_0000;
        else
            gpio_dat_o <= data_reg;

    end

    //------------------------------------------------------------
    // CPU Interrupt Output
    //------------------------------------------------------------
    always @(*) begin

        if (|rgpio_ints)
            gpio_inta_o = rgpio_ctrl[CTRL_INTE];
        else
            gpio_inta_o = 1'b0;

    end


    //------------------------------------------------------------
    // GPIO Output Logic
    //------------------------------------------------------------
    assign w5 = rgpio_out & (~rgpio_aux);
    assign w6 = rgpio_aux & aux_i;

    assign out_pad_o = w5 | w6;


    //------------------------------------------------------------
    // GPIO Output Enable
    //------------------------------------------------------------
    assign oen_padoen_o = rgpio_oe;


endmodule
