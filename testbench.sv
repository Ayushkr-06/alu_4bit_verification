`timescale 1ns/1ps

module tb_alu_4bit;
    reg  [3:0] a;
    reg  [3:0] b;
    reg  [2:0] opcode;

    wire [3:0] result;
    wire       zero;
    wire       carry;
    wire       overflow;

    // Reference model outputs
    reg  [3:0] exp_result;
    reg        exp_zero;
    reg        exp_carry;
    reg        exp_overflow;

    // Temporary signals for reference arithmetic
    reg  [4:0] ref_add;
    reg  [4:0] ref_sub;

    integer vec_i;
    integer total_tests;
    integer mismatches;
    integer printed_errors;

    alu_4bit uut (
        .a(a),
        .b(b),
        .opcode(opcode),
        .result(result),
        .zero(zero),
        .carry(carry),
        .overflow(overflow)
    );

    task compute_expected;
        input [3:0] ra;
        input [3:0] rb;
        input [2:0] rop;
        begin
            ref_add      = {1'b0, ra} + {1'b0, rb};
            ref_sub      = {1'b0, ra} + {1'b0, ~rb} + 5'd1;
            exp_result   = 4'b0000;
            exp_carry    = 1'b0;
            exp_overflow = 1'b0;

            case (rop)
                3'b000: begin // ADD
                    exp_result   = ref_add[3:0];
                    exp_carry    = ref_add[4];
                    exp_overflow = (ra[3] == rb[3]) && (exp_result[3] != ra[3]);
                end
                3'b001: begin // SUB (two's complement)
                    exp_result   = ref_sub[3:0];
                    exp_carry    = ref_sub[4]; // 1 = no borrow, 0 = borrow
                    exp_overflow = (ra[3] != rb[3]) && (exp_result[3] != ra[3]);
                end
                3'b010: exp_result = ra & rb; // AND
                3'b011: exp_result = ra | rb; // OR
                3'b100: exp_result = ra ^ rb; // XOR
                3'b101: begin // SHL by 1
                    exp_carry  = ra[3];
                    exp_result = ra << 1;
                end
                3'b110: begin // SHR by 1
                    exp_carry  = ra[0];
                    exp_result = ra >> 1;
                end
                default: begin // 3'b111 unused / NOP
                    exp_result   = 4'b0000;
                    exp_carry    = 1'b0;
                    exp_overflow = 1'b0;
                end
            endcase

            exp_zero = (exp_result == 4'b0000);
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_alu_4bit);

        a              = 4'd0;
        b              = 4'd0;
        opcode         = 3'd0;
        total_tests    = 0;
        mismatches     = 0;
        printed_errors = 0;

        for (vec_i = 0; vec_i < 4096; vec_i = vec_i + 1) begin
            {opcode, a, b} = vec_i[10:0];
            #1; // Allow combinational settling

            compute_expected(a, b, opcode);
            total_tests = total_tests + 1;

            if ((result   !== exp_result) ||
                (zero     !== exp_zero)   ||
                (carry    !== exp_carry)  ||
                (overflow !== exp_overflow)) begin
                mismatches = mismatches + 1;

                if (printed_errors < 25) begin
                    $display("MISMATCH @ t=%0t | op=%b a=%h b=%h | GOT res=%h Z=%b C=%b V=%b | EXP res=%h Z=%b C=%b V=%b",
                             $time, opcode, a, b,
                             result, zero, carry, overflow,
                             exp_result, exp_zero, exp_carry, exp_overflow);
                    printed_errors = printed_errors + 1;
                end
            end
        end

        $display("------------------------------------------------------------");
        $display("Total vectors tested: %0d", total_tests);
        $display("Total mismatches:     %0d", mismatches);
        if (mismatches == 0 && total_tests == 4096)
            $display("PASS");
        else
            $display("FAIL");
        $display("------------------------------------------------------------");

        $finish;
    end
endmodule