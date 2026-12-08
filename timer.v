//Timer: Mod-60 downcounter with synchronous load
module timer(
    input clk,
    input rst,
    input en,               //Enables or Disables clock
    input load,             //If load=1, load the counter with "load_value"
    input [5:0] load_value, //Value to load into counter register. Counter will then start counting from this value
    output [5:0] state     //6-bits to represent the highest number 59
);
    wire [5:0] next_state;
    wire [5:0] to_load;
    wire [5:0] dff_input;

    // down-counter
    // each bit flips when all lower bits are 0
    assign next_state[0] = ~state[0];
    assign next_state[1] = state[1] ^ ~state[0];
    assign next_state[2] = state[2] ^ (~state[0] & ~state[1]);
    assign next_state[3] = state[3] ^ (~state[0] & ~state[1] & ~state[2]);
    assign next_state[4] = state[4] ^ (~state[0] & ~state[1] & ~state[2] & ~state[3]);
    assign next_state[5] = state[5] ^ (~state[0] & ~state[1] & ~state[2] & ~state[3] & ~state[4]);

    // stop at 0 instead of wrapping to 63
    wire at_zero = ~(state[0] | state[1] | state[2] | state[3] | state[4] | state[5]);

    // count or hold (en)
    mux run_mux(.sel(en & ~at_zero), .A(state), .B(next_state), .y(to_load));
    // load wins over counting
    mux load_mux(.sel(load), .A(to_load), .B(load_value), .y(dff_input));
    
    dff state_bit0(.clk(clk), .reset(rst), .D(dff_input[0]), .Q(state[0]));
    dff state_bit1(.clk(clk), .reset(rst), .D(dff_input[1]), .Q(state[1]));
    dff state_bit2(.clk(clk), .reset(rst), .D(dff_input[2]), .Q(state[2]));
    dff state_bit3(.clk(clk), .reset(rst), .D(dff_input[3]), .Q(state[3]));
    dff state_bit4(.clk(clk), .reset(rst), .D(dff_input[4]), .Q(state[4]));
    dff state_bit5(.clk(clk), .reset(rst), .D(dff_input[5]), .Q(state[5]));

endmodule
