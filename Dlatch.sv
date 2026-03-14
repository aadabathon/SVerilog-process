
module Dlatch (
	input D;
	input clk;
	output NotY;
	output reg Y;
	
);

always @ (D or clk) begin
	if (clk)
		Y = D;
	end
	
	not(NotY, Y);
	
end module


