module regfile_tb();
    integer errors = 0;
    integer i = 1;
    reg [31:0] data;
    reg [4:0] ws , rs1 , rs2;
    reg en, clk = 0;
    wire [31:0] rd1 , rd2; 
    reg_file dut(.data(data) , .ws(ws) , .rs1(rs1) , .rs2(rs2) , .en(en) , .clk(clk) , .rd1(rd1) , .rd2(rd2));
        always #5 clk = ~clk;
        initial begin
            //case 1 -"checking if the zeroth adress is hardwired to zero"
            @(negedge clk);
                en = 1'b1;
                ws = 0;
                data = 32'd69;
                rs1 = 0;
                rs2 = 0;
            @(posedge clk);
                #1;
                if(rd1 !== 0 | rd2 !== 0)begin
                    errors = errors + 1;
                    $display("Error-'zeroth adress is not fixed to zero'");
                end

            //writing cells 1-5 to prepare for next cases
            for(i = 1; i <= 5; i = i+1)begin
                @(negedge clk);
                    en = 1'b1;
                    ws = i;
                    data = i;
            end
            @(posedge clk);
                #1;
                en = 0;
                for(i = 1; i <= 5; i= i + 1)begin
                    rs1 = i; rs2 = i;
                    #1;
                    if(rd1 !== i || rd2 !== i )begin
                        errors = errors + 1;
                        $display("Error-'Error in writing the values in cells 1-5'");
                    end
                end

            //case 2-"checking 2 separate read 1 separate write"
            @(negedge clk);
                en = 1;
                data = 103;
                ws = 3;
                rs1 = 1;
                rs2 = 2;
            @(posedge clk);
                #1;
                if(rd1 !== 1 || rd2 !== 2)begin
                    errors = errors + 1;
                    $display("Error - 'Error in case reading 2 separate and writing 1 separate(error while reading)");
                end
                rs1 = 3;
                #1;
                if(rd1 !== 103)begin
                    errors = errors + 1;
                    $display("Error - 'Error in case reading 2 separate and writing 1 separate(Error in writing)'");
                end
        
            //case 3-"checking 2 separate read 1 same write"
            @(negedge clk);
                en = 1;
                data = 101;
                rs1 = 1; rs2 = 2;
                ws = rs1;
                #1;
                if(rd1 !== 1 || rd2 !== 2)begin
                    errors = errors + 1;
                    $display("Error - 'Error in 2 separate read and 1 same write(Data leaked while reading)'");
                end
            @(posedge clk);
                #1;
                en = 0;
                if(rd1 !== 101 || rd2 !== 2)begin
                    errors = errors + 1;
                    $display("Error - ' Error in 2 separate read and 1 same write case(wrong read or wrong write)'");
                end

            //case 4-"checking 2 same read 1 separate write"
            @(negedge clk);
                en = 1;
                ws = 4;
                rs1 = 2; rs2 = 2;
                data = 104;
                #1;
            @(posedge clk);
                #1;
                en = 0;
                if(rd1 !== 2 || rd2 !== 2)begin
                    errors = errors + 1;
                    $display("Error - 'Error in case 2 same read 1 separate write(did not read correct value)'");
                end
                rs1 = 4;
                #1;
                if(rd1 !== 104)begin
                    errors = errors + 1;
                    $display("Error - 'Error in case 2 same read 1 separate write(did not write correct value)'");
                end
            
            //case 5-"checking 2 same read and 1 same write"
            @(negedge clk);
                en = 1;
                ws = 5;
                rs1 = 5;
                rs2 = 5;
                data = 105;
                #1;
                if(rd1 !== 5 || rd2 !== 5)begin
                    errors = errors + 1;
                    $display("Error - 'Error in 2 same read 1 same write case(new write value leaked before clk edge')");
                end
            @(posedge clk);
                #1;
                en = 0;
                if(rd1 !== 105 || rd2 !== 105)begin
                    errors = errors + 1;
                    $display("Error- 'Error in case 2 same read 1 same write(Value did not write)'");
                end

            //case 6-"enable gating"
            @(negedge clk);
                en = 0;
                ws = 5;
                data = 32'd69;
                rs1 = 5;
                #1;
                if(rd1 !== 105)begin
                    errors = errors + 1;
                    $display("Error - 'Error in case enable gating(Value not stuck to previous value)'");
                end
            @(posedge clk);
                #1;
                if(rd1 !== 105)begin
                    errors = errors + 1;
                    $display("Error - Error in case enable gating(Value changed even after en = 0)'");
                end

            if(errors == 0)
                $display("Passed with zero errors");
            else
                $display("Code has %d errors", errors);
            $finish;
        end
        
endmodule