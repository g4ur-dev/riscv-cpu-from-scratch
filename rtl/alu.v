module alu #(parameter N = 32)
            (input [N-1 : 0] a , b ,
             input [3 : 0] op ,
             output reg [N-1 : 0] out,
             output cout,
             output zero);
    wire [N-1 : 0] addout , orout , andout , xorout , bfinal , sltu , slt , srl , sll , sra;
    wire sub = (op == 4'b1000) || (op == 4'b0010) || (op == 4'b0011);
    assign bfinal = sub ? ~b : b;
    assign {cout , addout} = a + bfinal + sub;
    assign orout = a | b;
    assign xorout = a ^ b;
    assign andout = a & b;
    assign sltu = {{(N-1){1'b0}} , ~cout};
    wire overflow = (a[N-1] == bfinal[N-1]) & (a[N-1] != addout[N-1]);
    assign slt = {{(N-1){1'b0}} , (overflow ? ~addout[N-1] : addout[N-1])};
    assign srl = a >> b[4:0];
    assign sll = a << b[4:0];
    assign sra = $signed(a) >>> b[4:0];
    always @(*)
        case(op)
            4'b0000 : out = addout;
            4'b1000 : out = addout;
            4'b0001 : out = sll;
            4'b0010 : out = slt;
            4'b0011 : out = sltu;
            4'b0100 : out = xorout;
            4'b0101 : out = srl;
            4'b1101 : out = sra;
            4'b0110 : out = orout;
            4'b0111 : out = andout;
            default : out = {(N){1'b0}};
        endcase
        assign zero = (out == {N{1'b0}});
endmodule

