module aes_decrypt_iterative(
    input         clk,
    input         reset,
    input         start,

    input  [127:0] ciphertext,
    input  [127:0] key,

    output reg [127:0] plaintext,
    output reg         done,
    output reg         busy
);

    // ------------------------------------------------
    // AES-128 expanded round keys
    // ------------------------------------------------

    wire [1407:0] round_keys;

    keyexpansion ke(
        .key(key),
        .round_keys(round_keys)
    );

    // Extract individual round keys
    wire [127:0] rk [0:10];

    genvar k;

    generate
        for (k = 0; k < 11; k = k + 1) begin : extract_keys

            assign rk[k] = round_keys[1407-k*128 -: 128];

        end
    endgenerate


    // ------------------------------------------------
    // State register
    // ------------------------------------------------

    reg [127:0] state;


    // ------------------------------------------------
    // Round counter
    //
    // 9 -> 8 -> 7 -> ... -> 1
    // ------------------------------------------------

    reg [3:0] round;


    // ------------------------------------------------
    // FSM states
    // ------------------------------------------------

    parameter IDLE        = 3'b000;
    parameter INIT        = 3'b001;
    parameter ROUND       = 3'b010;
    parameter FINAL_ROUND = 3'b011;
    parameter DONE_STATE  = 3'b100;

    reg [2:0] current_state;


    // ------------------------------------------------
    // Normal decryption round
    // ------------------------------------------------

    wire [127:0] round_out;

    aes_decrypt_round decrypt_round(
        .state_in(state),
        .round_key(rk[round]),
        .state_out(round_out)
    );


    // ------------------------------------------------
    // Final decryption round
    // ------------------------------------------------

    wire [127:0] final_round_out;

    aes_decrypt_final_round final_round(
        .state_in(state),
        .round_key(rk[0]),
        .state_out(final_round_out)
    );


    // ------------------------------------------------
    // Sequential controller
    // ------------------------------------------------

    always @(posedge clk or posedge reset) begin

        if (reset) begin

            state         <= 128'b0;
            plaintext     <= 128'b0;
            round         <= 4'b0;

            current_state <= IDLE;

            done          <= 1'b0;
            busy          <= 1'b0;

        end

        else begin

            case (current_state)


                // ------------------------------------
                // IDLE
                // ------------------------------------

                IDLE: begin

                    done <= 1'b0;
                    busy <= 1'b0;

                    if (start) begin

                        busy <= 1'b1;

                        current_state <= INIT;

                    end

                end


                // ------------------------------------
                // INITIAL ADDROUNDKEY
                //
                // Ciphertext XOR Round Key 10
                // ------------------------------------

                INIT: begin

                    state <= ciphertext ^ rk[10];

                    round <= 4'd9;

                    current_state <= ROUND;

                end


                // ------------------------------------
                // NORMAL ROUNDS
                //
                // 9 -> 8 -> ... -> 1
                // ------------------------------------

                ROUND: begin

                    state <= round_out;

                    if (round == 4'd1) begin

                        current_state <= FINAL_ROUND;

                    end

                    else begin

                        round <= round - 1'b1;

                    end

                end


                // ------------------------------------
                // FINAL ROUND
                //
                // InvShiftRows
                // InvSubBytes
                // AddRoundKey(0)
                //
                // NO InvMixColumns
                // ------------------------------------

                FINAL_ROUND: begin

                    plaintext <= final_round_out;

                    state <= final_round_out;

                    current_state <= DONE_STATE;

                end


                // ------------------------------------
                // DONE
                // ------------------------------------

                DONE_STATE: begin

                    done <= 1'b1;
                    busy <= 1'b0;

                    current_state <= IDLE;

                end


                // ------------------------------------
                // DEFAULT
                // ------------------------------------

                default: begin

                    current_state <= IDLE;

                    done <= 1'b0;
                    busy <= 1'b0;

                end

            endcase

        end

    end

endmodule