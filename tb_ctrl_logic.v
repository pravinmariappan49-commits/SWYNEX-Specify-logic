`timescale 1ns/1ps
// Testbench: reads vectors generated from inputs/practice-data.csv ($readmemb)
module tb_ctrl_logic;
    reg clk = 0;
    always #5 clk = ~clk;                 // 10 ns period (arbitrary, see README A1)

    reg  reset, enable, a, b;
    wire yc, yr;
    ctrl_comb dut_c (.reset(reset), .enable(enable), .input_a(a), .input_b(b), .y(yc));
    ctrl_reg  dut_r (.clk(clk), .reset(reset), .enable(enable), .input_a(a), .input_b(b), .y(yr));

    reg [4:0] vec [0:15];                 // {reset,enable,a,b,expected}
    reg [4:0] v;
    integer i, pass_c, pass_r;

    task apply(input r, input e, input x, input z);   // drive on falling edge
        begin @(negedge clk); reset = r; enable = e; a = x; b = z; end
    endtask

    initial begin
        $readmemb("outputs/vectors.mem", vec);
        pass_c = 0; pass_r = 0;
        reset = 1; enable = 0; a = 0; b = 0;          // assumption A5: reset at power-up
        @(posedge clk);

        // ---- exhaustive: all 16 rows from practice-data.csv ----
        for (i = 0; i < 16; i = i + 1) begin
            v = vec[i];
            apply(v[4], v[3], v[2], v[1]);
            #1;
            if (yc === v[0]) pass_c = pass_c + 1;
            else $display("MISMATCH comb T%02d exp=%b obs=%b", i+1, v[0], yc);
            if (i == 7)  $display("RESULT,T01_comb_T08,1,%b,reset=0 enable=1 a=1 b=1", yc);
            if (i == 15) $display("RESULT,V06_comb_T16,0,%b,reset=1 enable=1 a=1 b=1", yc);
            @(posedge clk); #1;
            if (yr === v[0]) pass_r = pass_r + 1;
            else $display("MISMATCH reg  T%02d exp=%b obs=%b", i+1, v[0], yr);
            if (i == 7)  $display("RESULT,T01_reg_T08,1,%b,registered output after rising edge", yr);
            if (i == 15) $display("RESULT,V06_reg_T16,0,%b,registered output after rising edge", yr);
        end
        $display("RESULT,V04_comb_all16,16,%0d,combinational matches vs practice-data.csv", pass_c);
        $display("RESULT,V05_reg_all16,16,%0d,registered matches vs practice-data.csv", pass_r);

        // ---- T02: missing input = floating (Z) on input_b ----
        apply(1'b0, 1'b1, 1'b1, 1'bz); #1;
        $display("RESULT,T02_comb_Z,0,%b,input_b floating (Z)", yc);
        @(posedge clk); #1;
        $display("RESULT,T02_reg_Z,0,%b,input_b floating (Z), after edge", yr);

        // ---- T03: constraint violation = unknown (X) on input_a / reset ----
        apply(1'b0, 1'b1, 1'bx, 1'b1); #1;
        $display("RESULT,T03_comb_Xa,0,%b,input_a = X", yc);
        apply(1'bx, 1'b1, 1'b1, 1'b1); #1;
        $display("RESULT,T03_comb_Xreset,0,%b,reset = X", yc);
        @(posedge clk); #1;
        $display("RESULT,T03_reg_Xreset,0,%b,reset = X, after edge", yr);

        // ---- V07: synchronous reset timing ----
        apply(1'b0, 1'b1, 1'b1, 1'b1);  @(posedge clk); #1;
        $display("RESULT,V07_before_reset,1,%b,output high after normal edge", yr);
        apply(1'b1, 1'b1, 1'b1, 1'b1);  #1;
        $display("RESULT,V07_reset_asserted_no_edge_yet,1,%b,sync reset: output holds until edge", yr);
        @(posedge clk); #1;
        $display("RESULT,V07_after_edge,0,%b,sync reset: output cleared at next rising edge", yr);

        $finish;
    end
endmodule
