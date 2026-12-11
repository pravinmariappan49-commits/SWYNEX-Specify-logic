// ctrl_logic.v - Task 01 "Specify logic" (SYNTHETIC practice design)
// Function : y = ~reset & enable & input_a & input_b
// Decisions: see README.md section 3 (clock/reset assumptions)

// ---- Combinational reference: this is the truth table ----
module ctrl_comb (
    input  reset, enable, input_a, input_b,
    output y
);
    // Fail-safe decision D4: if any input is X or Z (unknown / floating), output 0.
    wire any_unknown = ((^{reset, enable, input_a, input_b}) === 1'bx);
    assign y = any_unknown ? 1'b0 : (~reset & enable & input_a & input_b);
endmodule

// ---- Registered version: single clock, rising edge, synchronous active-high reset ----
module ctrl_reg (
    input      clk,
    input      reset, enable, input_a, input_b,
    output reg y
);
    wire y_next;
    ctrl_comb u_logic (.reset(reset), .enable(enable),
                       .input_a(input_a), .input_b(input_b), .y(y_next));

    always @(posedge clk) begin
        if (reset) y <= 1'b0;      // reset has priority over everything
        else       y <= y_next;
    end
endmodule
