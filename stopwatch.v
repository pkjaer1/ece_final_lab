//StopWatch: Modulo-60 Counter
module stopwatch(
    input clk,
    input rst,
    input en,
    output [5:0] state     //6-bits to represent the highest number 59
);
    
    wire [5:0] count_plus_one;
    wire carry_bit0;
    wire carry_bit1;
    wire carry_bit2;
    wire carry_bit3;
    wire carry_bit4;

    // count + 1
    // i changed .B(0) -> .B(1'b0) because we dont want to use a floating point number here
    full_adder adder_bit0(.A(state[0]), .B(1'b0), .carry_in(en), .sum(count_plus_one[0]), .carry_out(carry_bit0));
    full_adder adder_bit1(.A(state[1]), .B(1'b0), .carry_in(carry_bit0), .sum(count_plus_one[1]), .carry_out(carry_bit1));
    full_adder adder_bit2(.A(state[2]), .B(1'b0), .carry_in(carry_bit1), .sum(count_plus_one[2]), .carry_out(carry_bit2));
    full_adder adder_bit3(.A(state[3]), .B(1'b0), .carry_in(carry_bit2), .sum(count_plus_one[3]), .carry_out(carry_bit3));
    full_adder adder_bit4(.A(state[4]), .B(1'b0), .carry_in(carry_bit3), .sum(count_plus_one[4]), .carry_out(carry_bit4));
    full_adder adder_bit5(.A(state[5]), .B(1'b0), .carry_in(carry_bit4), .sum(count_plus_one[5]), .carry_out());

    // check if count + 1 is 60 (111100)
    wire reached_sixty;
    assign reached_sixty = count_plus_one[5] &count_plus_one[4] &count_plus_one[3] & count_plus_one[2] & ~count_plus_one[1] & ~count_plus_one[0];

    // go back to 0 if we hit 60
    wire [5:0] next_count;
    assign next_count[0] = count_plus_one[0] & ~reached_sixty;
    assign next_count[1] = count_plus_one[1] & ~reached_sixty;
    assign next_count[2] = count_plus_one[2] & ~reached_sixty;
    assign next_count[3] = count_plus_one[3] & ~reached_sixty;
    assign next_count[4] = count_plus_one[4] & ~reached_sixty;
    assign next_count[5] = count_plus_one[5] & ~reached_sixty;

    dff count_bit0(.clk(clk), .reset(rst), .D(next_count[0]), .Q(state[0]));
    dff count_bit1(.clk(clk), .reset(rst), .D(next_count[1]), .Q(state[1]));
    dff count_bit2(.clk(clk), .reset(rst), .D(next_count[2]), .Q(state[2]));
    dff count_bit3(.clk(clk), .reset(rst), .D(next_count[3]), .Q(state[3]));
    dff count_bit4(.clk(clk), .reset(rst), .D(next_count[4]), .Q(state[4]));
    dff count_bit5(.clk(clk), .reset(rst), .D(next_count[5]), .Q(state[5]));

    // flip the output every time we hit 60
    // dff output_flipflop(.clk(clk), .reset(rst), .D(divided_clock ^ reached_sixty), .Q(divided_clock));
    // we dont be doing that in this project 
    // if we hit 60 we do NOT flip
endmodule




