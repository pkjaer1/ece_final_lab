// 6-bit 2-to-1 mux
// y = A when sel = 0
// y = B when sel = 1
module mux(
    input sel,
    input [5:0] A,
    input [5:0] B,
    output [5:0] y
);
    assign y = sel ? B : A;
endmodule
