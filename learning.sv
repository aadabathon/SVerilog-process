default_nettype none

module signExtender(
	input logic [3:0] A,
	output logic [15:0] ext
);

	logic MSB;
	assign MSB = A[3];
	
	assign ext = {{12{msb}, A};
end module





module concat(
	input logic A,
	input logic B,
	output logic [1:0] AB
);

	assign AB = {A, B};
endmodule


module tripConcat(
	input logic Ain,
	input logic Bin,
	input logic Cin,
	output logic [2:0] ABC
};
	
	logic [1:0] ABout
	concat concat1(.A(Ain), .B(Bin), .AB(ABout)); 
	assign ABC = {ABout, Cin};
endmodule

//all of this above is normal verilog minus the logic instantiations of course, time to get into system verilog.

module complexGate(
	input logic A,
	input logic B,
	output logic S
);

	logic notA, notB. xorRes
	
	not invA(notA, A); // invA is the name of the gate.
	not invB(notB, B);
	xor xorAB(xorRes, notA, notB);
	not sOut(S, xorRes);
endmodule

module fiveInputAnd(
	input logic A;
	input logic B;
	input logic C;
	input logic D;
	input logic E;
	output logic F;
	output logic F2
);
	and and5(F, A, B, C, D, E); // In this case it is permissible to have these 5 inputs mapped to as many signals as we want for input, but if I had used F for both outputs, that would be contention.
	or or5(A, B, C, D, E);
endmodule



//Vectors:

logic [31:0] data;
assign data = 32'hDEADBBEE;

logic MSB, LSB;
assign MSB = data[31];
assign LSB = data[0];

logic [15:0] beef;
assign beef = data[15:0];



module fullAdder(
	input logic A, B, Cin,
	output logic S, Cout
);
	logic d, e, f;
	xor g1(d, A, B);
	xor g2(e, d, Cin);
	and g3(f, A, B);
	or g5(Cout, e, f);	
end module

module RCA32(
	input logic [31:0] A,B
	input logic Cin
	output logic [31:0] S,
	output logic Cout
);
	logic [30:0] carries;
	fullAdder fa1(.A(A) , .B(B) , .Cin({carries[30:0] , Cin) , .S(S), .Cout(Carries));
assign Cout = carries[31];
endmodule
default_nettype wire

