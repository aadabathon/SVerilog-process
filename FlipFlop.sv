
module FlipFlop ( 
	input D;
	input clk
	output Q;
);

logic Y, nY, nQ;

Dlatch master(.D(D), .clk(clk), .NotY(nY), .Y(Y));
Dlatch slave(.D(nY), .clk(~clk), .NotY(Q), .Y(nQ));

end module

	