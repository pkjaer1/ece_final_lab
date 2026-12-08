module top 
(
    input clk,           // 100 MHz
    input btnC,          // reset
    input [15:0] sw,     // switches
    output [15:0] led,    //LEDs
    output [3:0] an,     //Outputs for 7-segment display
    output [6:0] seg     //Outputs for 7-segment display
);

/******** DO NOT MODIFY ********/
wire clk_1Hz;       //Generate Internal 1Hz Clock
wire btnC_1Hz;     //Stretch load signal

//If running simulation, output clock frequency is 100MHz, else 1Hz
`ifndef SYNTHESIS
    assign clk_1Hz = clk;
`else
    clk_div #(.INPUT_FREQ(100_000_000), .OUTPUT_FREQ(1)) clk_div_1Hz 
    (.iclk(clk) , .rst(btnC) , .oclk(clk_1Hz));
`endif

// Check stopwatch/timer frequency
initial begin
`ifndef SYNTHESIS
    $display("Stopwatch/Timer Frequency set to 100MHz");
`else
    $display("Stopwatch/Timer Frequency set to 1Hz");
`endif
end

//Seven Segment Display Interface
seven_segment_inf seven_segment_inf_inst (.clk(clk), .rst(btnC), .count(count) , .anode(an), .segs(seg));
/********************************/

/******** UNCOMMENT & UPDATE THIS SECTION ********/
//wire "count" feeds in count value to seven segment display. This should be a 6-bit value
//This will decide if seven segment display shows stopwatch count or timer count
wire [5:0] count;

/******** UPDATE THIS SECTION ********/
/******* INITIALIZE STOPWATCH AND TIMER MODULE ***********/
// Control signals
wire mode   = sw[0];        // 0 = stopwatch, 1= timer
wire run    = sw[1];        // 0 = pause (circuit holds it state), 1 = run (counter increments/decrements)
wire load   = sw[2];        // 1 = load value from load_value into timer counter, 0 = do nothing
wire [5:0] load_value = sw[15:10];      //Set Timer Value (Value to load in timer)

wire [5:0] stpwtch_out;
wire [5:0] timer_out;

// stupid clock was misfiring and the bits for the stopwatch were fighting out of turn
wire clk_1Hz_g;
BUFG clk_1Hz_bufg(.I(clk_1Hz), .O(clk_1Hz_g));

//Stopwatch Module Instance
//Use "clk_1Hz" as clock signal to stopwatch and timer modules
stopwatch stpwtch(.clk(clk_1Hz_g), .rst(btnC), .en(run & ~mode), .state(stpwtch_out));

//Timer Module Instance
//Use "clk_1Hz" as clock signal to stopwatch and timer modules
timer tmr(.clk(clk_1Hz), .rst(btnC), .en(run & mode), .load(load), .load_value(load_value), .state(timer_out));

assign led[8:3] = stpwtch_out;
assign led[15:10] = timer_out;

// ensure the unused LEDs are disabled
assign led[9]   = 1'b0;
assign led[2:0] = 3'b000;

//Seven segment shows stopwatch when mode = 0, timer when mode = 1
mux tosev(.sel(mode), .A(stpwtch_out), .B(timer_out), .y(count));

endmodule
