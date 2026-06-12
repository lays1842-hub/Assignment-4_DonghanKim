`timescale 1ns / 1ps
module mips_tb;
    reg         clk;               // clock
    reg         rst_n;             // reset
    wire [31:0] pc_out;            // PC value
    wire [31:0] alu_result;        // ALU output
    
    mips uut (                     // unit under test
        .clk(clk),
        .rst_n(rst_n),
        .pc_out(pc_out),
        .alu_result(alu_result)
    );
    
    initial begin
        clk = 0;
        forever #5 clk = ~clk;     // 10ns period
    end
    
    initial begin
        $dumpfile("mips.vcd");     // waveform
        $dumpvars(0, mips_tb);
    end
    
    initial begin
        rst_n = 0;                 // apply reset
        #10;
        rst_n = 1;                 // release reset
        
        $display("=====================================================");
        $display("   Assignment: Early Branch Resolution + BNE Test    ");
        $display("=====================================================");
        $display("Program:");
        $display("  2008000A   addi $t0, $zero, 10");
        $display("  20090005   addi $t1, $zero, 5");
        $display("  1509FFFD   bne  $t0, $t1, -3");
        $display("  200A0099   addi $t2, $zero, 0x99  (canary)");
        
        repeat (40) begin
            @(negedge clk);        // wait for clock
            #1;
            $display("PC: 0x%h | ALU Result: 0x%h | $t0=%0d $t1=%0d $t2=0x%h",
                     pc_out,
                     alu_result,
                     uut.u_datapath.u_reg_file.rf[8],
                     uut.u_datapath.u_reg_file.rf[9],
                     uut.u_datapath.u_reg_file.rf[10]);

            if (uut.u_datapath.u_reg_file.rf[10] === 32'h00000099) begin
                $display("FAIL: $t2 reached 0x99, so the canary instruction executed.");
                $finish;
            end
        end
        
        $display("=====================================================");
        $display("PASS: $t2 never reached 0x99.");
        $display("=====================================================");
        $finish;
    end
endmodule
