module aes_decrypt_round(
    input  [127:0] state_in,
    input  [127:0] round_key,
    output [127:0] state_out
);

    wire [127:0] invshift_out;
    wire [127:0] invsub_out;
    wire [127:0] addkey_out;

    // Step 1: InvShiftRows
    invshiftrow isr(
        .state_in(state_in),
        .state_out(invshift_out)
    );

    // Step 2: InvSubBytes
    invsubbyte isb(
        .data_in(invshift_out),
        .data_out(invsub_out)
    );

    // Step 3: AddRoundKey
    addroundkey ark(
        .data_in(invsub_out),
        .key(round_key),
        .data_out(addkey_out)
    );

    // Step 4: InvMixColumns
    invmixcolumn imc(
        .in(addkey_out),
        .out(state_out)
    );

endmodule