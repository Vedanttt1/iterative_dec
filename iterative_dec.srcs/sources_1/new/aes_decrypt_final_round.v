module aes_decrypt_final_round(
    input  [127:0] state_in,
    input  [127:0] round_key,
    output [127:0] state_out
);

    wire [127:0] invshift_out;
    wire [127:0] invsub_out;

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
    // No InvMixColumns in the final round
    addroundkey ark(
        .data_in(invsub_out),
        .key(round_key),
        .data_out(state_out)
    );

endmodule