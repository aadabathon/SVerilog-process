
module register (
	input [7:0] D;
	input clk;
	output [7:0] Q;
);
	FlipFlop Reg[7:0]( .D(D), .clk(clk), .Q(Q));
	
end module