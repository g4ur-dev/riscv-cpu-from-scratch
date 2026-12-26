// 32x32 register file. Testbench: tb/regfile_tb.v
//structure of 1 register bank that holds 32 bits of data we need 32 of these
module reg32_1(input [31 : 0] in,
               input en, clk, dec,
               output reg [31 : 0] out);
    always @(posedge clk)
        if((en & dec)) out <= in;
endmodule

//the decoder logic to spread the write signal into the register bank
module dec5_32(input [4:0] ws,
               output reg [31:0] we);
    always @(*)begin
        we = {32{1'b0}};
        we[ws] = 1'b1;
    end
endmodule

//now the main register bank logic
module regarray(input en,
               input [31:0] data,
               input [31:0] addr,
               input clk,
               output [1023 : 0] regout);
    assign regout[31:0] = 32'd0;
    genvar i;
    generate
        for(i = 1 ; i < 32 ; i = i + 1)begin:reg_cell
            reg32_1 u_reg(.in(data),
                          .dec(addr[i]),
                          .en(en),
                          .clk(clk),
                          .out(regout[i*32 +: 32]));
        end
    endgenerate
endmodule

//now the main module to combine all the three components
module reg_file(input [31:0] data,
                input [4:0] ws , rs1 , rs2,
                input en , clk,
                output [31:0] rd1 , rd2);
    wire [31:0] address;
    wire [1023:0] regout;
    dec5_32 regfile_dec(.ws(ws),
                        .we(address));
    regarray regfile_regarray(.en(en),
                            .data(data),
                            .addr(address),
                            .clk(clk),
                            .regout(regout));
    assign rd1 = regout[rs1*32 +: 32];
    assign rd2 = regout[rs2*32 +: 32];
endmodule