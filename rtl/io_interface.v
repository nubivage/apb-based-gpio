module io_interface (
    input  [31:0] out_pad_o,
    input  [31:0] oen_padoen_o,

    output [31:0] in_pad_i,

    inout  [31:0] io_pad_i
);

    //------------------------------------------------------------
    // Bidirectional GPIO Pads
    //------------------------------------------------------------
    genvar i;

    generate
        for(i = 0; i < 32; i = i + 1)
        begin : GPIO_PAD

            bufif1 (
                io_pad_i[i],
                out_pad_o[i],
                oen_padoen_o[i]
            );

        end
    endgenerate

    //------------------------------------------------------------
    // Input Path
    //------------------------------------------------------------
    assign in_pad_i = io_pad_i;

endmodule
