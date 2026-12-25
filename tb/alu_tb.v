module alu_tb();
    integer errors = 0;
    localparam N = 32;
    reg[N-1 : 0] tb_a , tb_b;
    reg[3:0] tb_op;
    wire [N-1 : 0] tb_out;
    wire tb_cout , tb_zero;
    alu #(.N(32)) dut (.a(tb_a) , .b(tb_b) , .op(tb_op) , .out(tb_out) , .cout(tb_cout) , .zero(tb_zero));   
        task testing(input [3:0]x_op,
                     input [N-1 : 0]x_a , x_b,
                     input [N-1 : 0] expected,
                     input x_zero);
            begin
                tb_a = x_a;
                tb_b = x_b;
                tb_op = x_op;
                #1;
                if(tb_out !== expected || tb_zero !== x_zero)begin
                    $display("FAILED CASE:Inputs- %h and %h || opcode- %b || output- %h || expected_out- %h || zero- %b || expected zero- %b", x_a , x_b , x_op , tb_out , expected , tb_zero , x_zero);
                    errors = errors + 1;
                end
            end
        endtask
        initial begin
            // ADD
            testing(4'b0000, 32'd5,          32'd3,          32'd8,          1'b0);
            testing(4'b0000, 32'hFFFF_FFFF,  32'd1,          32'd0,          1'b1);
            testing(4'b0000, 32'h7FFF_FFFF,  32'd1,          32'h8000_0000,  1'b0);

            // SUB
            testing(4'b1000, 32'd10,         32'd4,          32'd6,          1'b0);
            testing(4'b1000, 32'd0,          32'd1,          32'hFFFF_FFFF,  1'b0);
            testing(4'b1000, 32'h8000_0000,  32'd1,          32'h7FFF_FFFF,  1'b0);
            testing(4'b1000, 32'd42,         32'd42,         32'd0,          1'b1);

            // SLTU
            testing(4'b0011, 32'd0,          32'hFFFF_FFFF,  32'd1,          1'b0);
            testing(4'b0011, 32'hFFFF_FFFF,  32'd0,          32'd0,          1'b1);
            testing(4'b0011, 32'hFFFF_FFFF,  32'd1,          32'd0,          1'b1);
            testing(4'b0011, 32'd5,          32'd5,          32'd0,          1'b1);

            // SLT
            testing(4'b0010, 32'h8000_0000,  32'd1,          32'd1,          1'b0);
            testing(4'b0010, 32'h7FFF_FFFF,  32'hFFFF_FFFF,  32'd0,          1'b1);
            testing(4'b0010, 32'hFFFF_FFFF,  32'd1,          32'd1,          1'b0);
            testing(4'b0010, 32'hFFFF_FFFF,  32'hFFFF_FFFF,  32'd0,          1'b1);

            // SLL, SRL, SRA
            testing(4'b0001, 32'h0000_0001,  32'd35,         32'h0000_0008,  1'b0);
            testing(4'b0101, 32'h8000_0000,  32'd4,          32'h0800_0000,  1'b0);
            testing(4'b1101, 32'h8000_0000,  32'd4,          32'hF800_0000,  1'b0);
            testing(4'b1101, 32'h4000_0000,  32'd4,          32'h0400_0000,  1'b0);

            // AND, OR, XOR
            testing(4'b0111, 32'hAAAA_AAAA,  32'hCCCC_CCCC,  32'h8888_8888,  1'b0);
            testing(4'b0110, 32'hAAAA_AAAA,  32'hCCCC_CCCC,  32'hEEEE_EEEE,  1'b0);
            testing(4'b0100, 32'hAAAA_AAAA,  32'hCCCC_CCCC,  32'h6666_6666,  1'b0);

            if (errors == 0)
                $display("ALL 22 TESTS PASSED!");
            else
                $display("FAILED: %0d errors found.", errors);

            $finish;
        end
endmodule