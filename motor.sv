Intro to Verilog
 Version 1
 About
 • Who: Made by Aaron Cohen- Class of 2022
 • What: An introduction to Verilog and System Verilog
 • Where: UW-Madison
 • When: Spring 2021
 Aaron Cohen
 Created: 05/12/21
 • Why: I wish I had a quick, concise, readable guide when I began working with Verilog. I didn’t have
 one. Now you do. Although this guide is rather long, I have tried to keep each topic to at most two
 pages while also including examples. My hope is that you, the reader, can implement your own ideas
 after picking up the syntax and quirks of Verilog and System Verilog.
 • Agreement: Please do not use this document in an academically dishonest or otherwise unethical
 way. I have tried to keep examples here vague, so that you will still need to come up with original
 answers to your homework.
 • Disclaimer: I am not liable for any out of date or otherwise incorrect information in this document.
 This document is a culmination of what I have learned across three ECE courses and as such, may
 pertain to a different standard than what another individual may expect. The Verilog code snippets
 have not been tested and may contain errors or typos. Make sure you understand everything when
 you apply the knowledge. This is a reference and is not absolute- learn, understand, and apply.
 • Contact: Please reach out via email with any concerns, corrections, or suggestions. Use “7” in place
 of (seven), which has been added to prevent webscraping spam. Email: adcohen(seven)@wisc.edu
 1
Contents
 Glossary of Common Terms in this Guide
 Beginning Notes
 Modules
 Structural Verilog
 Vectors
 Concatenation
 Repetition
 Numeric Literals
 Dataflow Verilog
 Enums / Enumerated Types
 Behavioral Verilog
 Putting It All Together
 Common Compiler Errors and How To Fix Them
 3
 4
 5
 6
 7
 9
 10
 11
 12
 14
 15
 17
 18
 2
Glossary of Common Terms in this Guide
 I don’t expect you to read through all of these. However, if you are confused, or hung up on a definition,
 this page may be helpful.
 • Verilog A hardware description language, associated with files that end in .v.
 • SystemVerilogAhardwaredescription language that extends Verilog with improvements. Associated
 with files that end in .sv. Unless otherwise specified, topics and syntax that apply to Verilog also apply
 to System Verilog in this guide.
 • Testbench A file that does not describe hardware (and thus is never synthesized). The purpose of
 this file is to test the outputs of a module to ensure it is behaving correctly.
 • Module A component of hardware, consisting of input and output ports, that can be used in other
 modules. By convention for these courses, each file (usually) defines a single module.
 • Synthesis The process in which a tool maps your Verilog code to the logic gates and memory devices
 (flip flops, latches, etc.) that it ultimately will consist of.
 • Net Abstractly, similar to a variable in a coding language. Less abstractly, a wire or register.
 • Structural Verilog The design style that uses and, or, not, etc. logic gates for an implementation.
 • Dataflow Verilog The design style characterized by the continuous assignment statement.
 • Behavioral Verilog The design style characterized by the always block, in which case statements and
 terms like “if” or “else if” can be used. The hardware gets mapped based off of the specified behavior.
 Especially useful for flops, latches (if desired), and state machines/case statements.
 • Assign Statement Sometimes prefaced with continuous, the assign statement gives one net the value
 of another. Its nature is continuous, in that if something the net depends on changes, it will update
 as well. It is not a one time assignment.
 • Logic A net type introduced in System Verilog. Very convenient as you do not need to interpret
 whether to use Wire or Reg, Logic always works. Use this whenever in doubt. I use wire/reg in this
 guide, as they are more specific and can work with both Verilog and System Verilog. As you wish,
 replace wire/reg with logic when working in System Verilog files.
 • Wire A Verilog net type to be used for nets driven by assign statements, or module outputs
 • Reg (Register) A Verilog net type to be used for nets that are driven by behavioral verilog.
 • Vector You can think of this as an array of bits, or as a “bus”. They group things together. For
 example, a wire only can be one bit. However, a signal declared as a wire [3:0] has four bits, with the
 most significant bit accessed at index 3, and the least significant bit accessed at index 0. Modules can
 also be instantiated as vectors. This is a very powerful construct.
 • Contention Contention is when the same net is being driven from two different places. This is a
 nightmare to debug in simulations, and can destroy real life hardware when implemented in the real
 world. (Contention in simulations is harmless, although it can cause a bad headache). Make sure that
 each net is driven by one and only one assign statement/always block/module output/logic gate, etc..
 3
Beginning Notes
 Verilog is not a programming language, and you’re not writing a program or application like you would in
 C or Java. In a simple programming assignment, one line of code executes after another in sequence. In
 Verilog simulations, each logical circuit (assign statements, always blocks, structural gates, etc.) continually
 operates in parallel.
 When first starting out, I most often wrote Verilog in Notepad++ and compiled/simulated it in Model
sim. Some people prefer the embedded Modelsim editor- I found it clunky. It can be faster to write and
 simulate Verilog from the lab machines via the terminal, although this adds another initial level of difficulty
 if you’re not used to Linux terminals. Use whatever you’re comfortable with.
 Do this before you start any file. I cannot emphasize this enough.
 Add this line to the top of your file, before your module is declared:
 1 `default_nettype none
 Add this line to the bottom of your file, after your endmodule declaration:
 1 `default_nettype wire
 What are these? These are compiler directives for Verilog. If these are not declared, your Verilog code will
 implicitly create any connection that does not already exist, and it will do so without telling you. By adding
 these compiler directives, you prevent your module from compiling if you make this mistake. Trust me- this
 is a good thing, and will save you hours debugging a typo. Once you are finished editing your code, you
 may choose to remove these commands, or leave them be. See the following trivial example. Don’t worry if
 you don’t understand the actual Verilog code details, just try to spot the typo.
 Sign Extender, with a typo
 1 module signExtender(
 2 input wire [3:0] A,
 3 output wire [15:0] A_ext
 4 );
 5 wire MSB;
 // logic works too, instead of wire, in System Verilog
 6 assign MSB = A[3];
 7
 8 assign A_ext = {{12{msb}}, A}; // Repetition/concatenation, explained later on
 9 endmodule
 Do you see the problem? On line 8, instead of using the wire declared as “MSB”, it says “msb” in lowercase.
 Verilog will, by default, infer that you meant to declare some net called msb, and it will use that instead of
 MSB. The inferred net msb is not driven elsewhere, so A ext will include 12 bits of undriven HiZ impedance,
 instead of the most significant bit of A as intended on MSB.
 While obvious in this example, these bugs can be very frustrating and time consuming to track down
 in larger projects. With the compiler directives shown above, this code would throw a compiler error and
 point you to exactly where the problem is. It is important to re-allow inferred nets as wire after your module
 is completed, as some other module written by another person may use inferred nets intentionally, and you
 want their code to compile. By default, nets are inferred as wires.
 You may need to add the word “logic” (in System Verilog, otherwise “wire” or “reg” in normal Verilog)
 after each input/output keyword when adding these compiler directives. This is shown above with “wire.”
 4
Modules
 Modulesareyourbread-and-butterworkhorses for justabouteverythinginVerilog.Modulesalwaysbegin
 withthekeywordmodule, andendwithendmodule. Thereare twoways todeclareamoduleas shown
 below.ThisisanexamplemodulewhichtriviallyconcatenatesAandBtogether.
 1 module concat(
 2 input wire A,
 3 input wire B,
 4 output wire [1:0] AB
 5 );
 6
 7 assign AB = {A,B};
 8 endmodule
 1 module concat(A, B, AB);
 2 input wire A;
 3 input wire B;
 4 output wire [1:0] AB;
 5
 6 assign AB = {A,B};
 7 endmodule
 Bothofthesearethesame. Inthesecondstyle, theinput/outputports inparenthesesmustexactlymatch
 theportslistedbelow. IpreferthefirststyleasIfindthesecondstyleneedlesslyredundant.
 ModulesWithinModules
 It isverycommontousemodules insideof othermodules, giving it inputsandaccessingoutputs. This
 followingmoduleuses theabove concatmodule, but adds ona thirdvalue. Of course, therearemore
 practicalwaysofdoingthis; however, thepointof this is toshowhowmodulescanbeusedwithinother
 modules.
 1 module tripleConcat(
 2 input wire A_in,
 3 input wire B_in,
 4 input wire C_in,
 5 output wire [2:0] ABC
 6 );
 7
 8 wire [1:0] AB_out;
 9 concat concat1(.A(A_in), .B(B_in), .AB(AB_out)); // concat1 is the name of this specific concat module
 10 assign ABC = {AB_out, C_in};
 11 endmodule
 It is crucial tonoteherehowconcatwasusedwithintripleConcat. First themodule’sname, concat, is
 declared. Thencomessomearbitraryname forthis instantiation(Ichoseconcat1). Next, comestheport
 list. Above, intheconcatmodule’sdefinition, theportsaredefinedasA,B,andAB.Toconnectournets
 totheseports, theabovenotationwiththedots isused. “.A(Ain)”connects tripleConcat’sAinwireto
 concat1’sAinputport. Similarly,“.AB(ABout)”connectstheoutputportABofconcat1totripleConcat’s
 internalwireofABout.
 Moreoftenthannot, itcanbehelpful tousethesamenames tokeepsignalsorganized. Differentnames
 wereusedabovetoshowwhichsignalcomesfromwhere.Althoughthefollowingconnectionsarelessclear
 toabeginner, thiscodeisfunctionallyidentical tothecodeabove,andinmyopinion,cleaner.
 1 module tripleConcat(
 2 input wire A,
 3 input wire B,
 4 input wire C,
 5 output wire [2:0] ABC
 6 );
 7 wire [1:0] AB;
 8 concat concat1(.A(A), .B(B), .AB(AB));
 9 assign ABC = {AB, C};
 10 endmodule
 5
Structural Verilog
 Structural Verilog uses gate primitives to manually implement a boolean expression. Most often, you’ll be
 asked to solve a Karnaugh-Map, and then implement your boolean algebra solution to the Karnaugh-Map
 in Verilog. Here is an example of Structural Verilog so you can pick up on the syntax.
 1 // Implements ~(~A xor ~B)
 2 module complexGate(
 3 input wire A,
 4 input wire B,
 5 output wire S
 6 );
 7 wire notA, notB, xorRes; // Intermediate signals
 8
 9 not invA(notA, A); // invA is the name of the gate. Can be anything
 10 not invB(notB, B);
 11 xor xorAB(xorRes, notA, notB);
 12 not sOut(S, xorRes);
 13 endmodule
 There are a few things to note from this above example. Each gate is first declared with its type (not, xor),
 then has a unique name (invA, invB, xorAB, Sout), and then it takes its input arguments. In Structural
 Verilog, each gate’s output location is the first argument, followed by the amount of input arguments for
 that gate. Note that for a not gate, there is only one input argument whereas xor takes two input arguments.
 Some gates, like and/or, are able to take as many input arguments as necessary. For example,
 1 // Implements ABCDE on Sand, A|B|C|D|E on Sor
 2 module fivewayAndOr(
 3 input wire A,
 4 input wire B,
 5 input wire C,
 6 input wire D,
 7 input wire E,
 8 output wire Sand,
 9 output wire Sor
 10 );
 11 and andFive(Sand, A, B, C, D, E); // writes ABCDE to Sand
 12 or orFive(Sor, A, B, C, D, E); // writes A|B|C|D|E to Sor
 13 endmodule
 As shown in the first example, Structural Verilog often involves many intermediate signals and can be hard
 to read for more complex logic. Note that it is not contention to use the same values as an input to more
 than one gate, but it would be contention to have the same outputs being written to by more than one gate.
 6
Vectors
 Often, you’ll need more than just the single bit as represented by a logic/wire/reg. Vectors allow one to
 group bits together, like a data bus. For example, if you want to store a 32 bit value in a wire, you do can
 do it as such:
 1 wire [31:0] data;
 2 assign data = 32'hDEADBEEF;
 Note that the vector, named data, is prefaced by [31:0]. This specifies its size. Note that the larger
 number comes first, then the smaller number. This is done so that the way we write out binary by hand
 (most significant bit is leftmost bit) matches what is in Verilog. Additionally, note that because the least
 significant bit is 0 (not 1), the most significant bit is equal to the size minus 1. One can grab a range of bits,
 or a specific bit, as shown below.
 1 wire [31:0] data;
 2 assign data = 32'hDEADBEEF;
 3
 4 wire MSB, LSB;
 5 assign MSB = data[31]; // = 1 as 0xD = [1]101
 6 assign LSB = data[ 0]; // = 1 as 0xF = 111[1]
 7
 8 wire [15:0] beef;
 9 assign beef = data[15:0]; // = 0xBEEF
 Vectored Instantiation
 It is also very common to have vectors of modules instantiated as a group. This offers many benefits over
 individually instantiating each module, such as being both easier to read and easier to write. Suppose you
 have a full adder module that operates on a single bit.
 1 module fulladder(
 2 input wire A,
 3 input wire B,
 4 input wire Cin,
 5 output wire Cout,
 6 output wire S,
 7 );
 8 // Implementation details not show, assume for now that this works.
 9 endmodule
 A single bit full adder is not very useful, but if there way a way to align them to feed off one another, then
 one could create a multibit ripple carry full adder which may prove to be more useful. In the following code
 section, you’ll see how to instantiate a battery of 8 full adder modules from above, although the ports have
 not been hooked up yet.
 1 module rippleCarryAdder8(
 2 input wire [7:0] A,
 3 input wire [7:0] B,
 4 output wire Cout,
 5 output wire [7:0] S
 6 );
 7 fulladder adders[7:0](.A(), .B(), .Cin(), .Cout(), .S());
 8 endmodule
 Although confusing, note that when declaring a bit vector, the [7:0] vector declaration occurs before the
 name of the wire being declared, but for module vectors, the [7:0] occurs after the name of the module. For
 the above module, we now need to correctly hook up the ports.
 When using vectored instantiation, Verilog will accept two possible types of inputs as the port input. If
 the port input is a one bit signal, then that signal is applied to every instance.
 1 fulladder adders[7:0](.A(), .B(1'b1), .Cin(), .Cout(), .S());
 7
As shown here, the one bit literal of 1 is connected to the B port of adders. In this context, for all 8 adders,
 the value of input B will be a constant one bit binary 1. This is illogical in the context of an adder, but has
 been shown above to demonstrate what the syntax looks like.
 The other option for the port is that a logic/wire vector of the same size as the module can be connected.
 For example:
 1 fulladder adders[7:0](.A(A), .B(B), .Cin(), .Cout(), .S(S));
 This is valid because signals A, B, and S have all been declared as 8 bit wires, and adders is 8 full adders
 “connected together.” The compiler is smart enough to realize this means that A[7] will be the input for
 adders[7] on the A port, A[6] will be the input for adders[6] on the A port, ... A[0] connected to adders[0]
 on the A port. This is a very useful property, which you will use all the time.
 Note that this works because in the fulladder module, A is a 1 bit input. If A was a 2 bit input in
stead, then one would have to connect a 16 bit vector to it in rippleCarryAdder8 (2 bits per input × 8
 fulladder modules = 16 bits wide).
 This may be confusing to read, but after applying this knowledge on your homework, you will get the
 hang of it quickly.
 To complete our ripple carry adder, we still must connect the carry in / carry out logic ports together.
 When worked out by hand, one can see that the carry out of fulladder 0 is the carry in to the fulladder1,
 and the carry out of fulladder1 is the carry in to fulladder2, etc., until the final full adder’s carry out is
 module’s Cout output. Make sure you understand this before proceeding. To hook this up in Verilog, you
 are “writing to” and “reading from” the same array/vector of carry bits.
 See concatenation section for a more concise implementation
 1 module rippleCarryAdder8(
 2 input wire [7:0] A,
 3 input wire [7:0] B,
 4 output wire Cout,
 5 output wire [7:0] S
 6 );
 7 wire [8:0] CarryBits;
 8 assign CarryBits[0] = 1'b0;
 9 fulladder adders[7:0](.A(A), .B(B), .Cin(CarryBits[7:0]), .Cout(CarryBits[8:1]), .S(S));
 10 assign Cout = CarryBits[8];
 11 endmodule
 In the above code, remember that in vectored instantiation, the bits in the input vector’s signal “align” with
 the module’s vector. The trick is that the CarryBits array is offset by one for the Cin/Cout ports. As a
 result, for the first (0th) fulladder cell, the carry in is a 0 literal (as assigned in the above dataflow statement
 to CarryBits[0]). When cell 0 creates its carry out output, it gets written to CarryBits[1] (the first index in
 CarryBits[8:1]). The next cell, cell 1, will read in CarryBits[1], which is driven by cell 0’s carry out.
 This propagates through the CarryBits vector, until the final fulladder’s carry out is written to Carry
Bits[8]. CarryBits[8] does not get read in by any fulladder, and being the final Cout, its value must be
 assigned to the rippleCarryAdder8’s Cout port.
 Now, the single bit fulladder cell can be used in a vectored context for as many bits as you’d like. Vectored
 instantiation is powerful. Make sure you understand it.
 8
Concatenation
 The curly brace operators allow one to form a new bit vector based off of the values in other vectors. To
 concatenate, simply order the pieces from MSB to LSB, separated my commas. It is important to make sure
 that your destination has the proper bitwidth to hold the bits being concatenated. See the below example.
 Basic Concatenation
 1 module concat(A, B, AB);
 2 input wire A;
 3 input wire B;
 4 output wire [1:0] AB;
 5
 6 assign AB = {A,B}; // Concat A and B
 7 endmodule
 Here, AB is the concatenation of A and B. Note that when AB is declared, it is of size [1:0], or two bits.
 This allows it to hold A in the MSB, and B in the LSB. Although more advanced, you can use the curly
 brace vectors for inputs to a module, or to store the outputs as well. The following is the modified code
 from the Vector section, to use concatenation.
 Verbose Implementation
 1 module rippleCarryAdder8(
 2 input wire [7:0] A,
 3 input wire [7:0] B,
 4 output wire Cout,
 5 output wire [7:0] S,
 6 );
 7 wire [8:0] CarryBits;
 8 assign CarryBits[0] = 1'b0;
 9 fulladder adders[7:0](.A(A), .B(B), .Cin(CarryBits[7:0]), .Cout(CarryBits[8:1]), .S(S));
 10 assign Cout = CarryBits[8];
 11 endmodule
 Concatenation/Curly Brace Implementation
 1 module rippleCarryAdder8(
 2 input wire [7:0] A,
 3 input wire [7:0] B,
 4 output wire Cout,
 5 output wire [7:0] S,
 6 );
 7 wire [6:0] CarryBits;
 8 fulladder adders[7:0](.A(A), .B(B), .Cin({CarryBits, 1'b0}), .Cout({Cout, CarryBits}), .S(S));
 9 endmodule
 These codes are effectively the same in how they operate. If you are confused, consider that they original
 CarryBits vector contains two extra indices- one for the initial carry-in bit of 0, and one to store the final
 carry out bit. These two terminal indices are now removed, and instead replaced by the concatenated vectors
 which are logically equivalent
 A way to double check this, is to ensure that the concatenated vector on the module inputs has the same
 bitwidth as the ports size multiplied by the vector size. Here, for the Cout port, the [6:0] CarryBits vector
 is appended to the 1 bit Cout vector, so the result is an 8 bit / [7:0] vector. This is valid, as the Cout port
 is only one bit wide, but there are 8 of them in the [7:0] vector of fulladders.
 9
Repetition
 Repetition is a very straightforward operation, similar to concatenation. When you want to replicate a bit,
 you use the same syntax as demonstrated in the following sample module.
 1 // Sign extends a 4 bit vector to 16 bits
 2 module signExtender(
 3 input [3:0] A,
 4 output [15:0] A_ext
 5 );
 6 wire [11:0] MSB_ext;
 7 assign MSB_ext = { 12{A[3]} }; // Repetition
 8
 9 assign A_ext = {MSB_ext, A}; // Concatenation
 10 endmodule
 Here, MSB ext takes the value of bit 3 of A, which is then repeated 12 times. Repetition involves two sets of
 curly braces: one pair to wrap the bit being replicated, and another set to wrap the “coefficient” that tells
 Verilog how many times to replicate it.
 This following module shows a more concise way to do the operation shown in the above module. As
 you can see, sometimes, it can be hard to read what is going on when replication and concatenation are
 combined, due to the excessive amount of curly braces present.
 1 // Sign extends a 4 bit vector to 16 bits
 2 module signExtender(
 3 input [3:0] A,
 4 output [15:0] A_ext
 5 );
 6 assign A_ext = {{12{A[3]}}, A};
 7 endmodule
 Something as simple as sign extension which, as shown, can be implemented as a one-liner operation using
 repetition or concatenation, often does not need its own module and can be implemented wherever needed
 with a simple assign statement.
 10
Numeric Literals
 You will often find that you may need hardcoded numeric literals in your code. Numeric literals can be
 specified using different radices or bases, with the syntax shown in the following code snippet.
 1 wire [7:0] num_dec, num_hex, num_bin;
 2 assign num_dec = 172;
 3 assign num_hex = 8'hAC;
 4 assign num_bin = 8'b10101100;
 In the above code, num dec will equal num hex and num bin. All three signals are assigned the same value,
 but in different ways. For decimal values, the value is interpreted as is. For binary and hex values, the
 bitwidth is first specified, followed by an apostrophe, and then a b/h to specify the base as binary or hex
adecimal respectively. Following that, the literal value is written.
 In this next code snippet, a compiler warning will be raised, but the ModelSim simulation will still run.
 Take note of the potentially unexplained behavior shown below.
 1 // use with caution
 2 wire [3:0] C, mystery;
 3 assign C = 8'hAC;
 4 assign mystery = 123; // will not equal 123
 If there are mismatched bitwidths (as shown above), the compiler will raise a warning, but your code will
 still compile. For example, the wire C is only declared as a 4 bit signal, yet it is assigned the value of an 8
 bit literal. As a result, it will take the value of the 4 least significant digits, which in this case, translate to
 a C16. Can you determine the value of the mystery signal?
 • The mystery signal is declared as a 4 bit signal, so its range is is between 00002 and 11112 (i.e. 016
 and F16 respectively).
 • The value assigned to mystery, 123, does not have any base specified as a literal. This means it is
 interpreted with a radix of 10 (i.e. decimal), and not hexadecimal or binary.
 • 12310 = 0111 10112 = 7B16
 • The mystery signal is also 4 bits wide (it is declared as a wire [3:0]), so the upper bits are truncat
ed/ignored in this assignment. As a result, the least significant 4 bits of 12310 when expressed as a
 binary number are used for mystery. As a result, mystery = 10112 = B16 = 1110
 11
Dataflow Verilog
 Dataflow Verilog, often characterized by the assign statement, is a common way to implement relatively
 simple logic. It is important to note that assign statements always recompute in real time. In other
 words, the left side is always set equal to the right side, and will update whenever the right side changes.
 Assign statements are often used for concatenation and selection from other nets, as shown on the pages
 dedicated to Concatenation and Repetition.
 Basic Ternary Operator
 The ternary operator is a powerful way to change the value based on a condition. From a hardware stand
point, the ternary operator is a multiplexer which assigns a wire a value based on some select. Although it
 is important to distinguish hardware from software, the basic “if-else” logic in programming can be helpful
 when considering exactly what a multiplexer does. Consider the following snippet of C code:
 1 int motor(int halt){
 2
 i nt speed ;
 3
 4
 5
 6
 7
 8
 9
 i f (halt == 1)
 speed = 0;
 else
 speed = 10;
 return speed ;
 10 }
 Basic If/Else in C
 In the above snippet, there is only one signal being written to (i.e. int speed is the only thing affected in if
 conditions) and there is an unconditional else statement. These two properties (a single signal being written
 to and an unconditional else) translate into a multiplexer (or ternary operation) as a single output is always
 determined, and there exists one condition which is always true. The above code could be written as such
 in Verilog:
 1 module motor(
 2 input wire halt,
 3 output wire [3:0] speed
 4 );
 5 assign speed = (halt == 1) ? 0 : 10;
 6 endmodule
 The above ternary notation actually works in C, although without the assign keyword. From a hardware
 perspective, this ternary operator is nothing more than a multiplexer. The condition before the question
 mark indicates the select, with the second token being the signal output if the condition evaluates to true,
 and the third token being the signal output if the condition evaluates to false.
 Advanced Ternary Operator
 The ternary operator can be nested for the logic equivalent to a cascading chain of if-else statements.
 Furthermore, the conditions of this if-else signal do not need to be the same- a ternary operator can operate
 on any number of logical conditions. For example, consider the following function in C:
 1 int motor(int code , int halt){
 2
 i nt speed ;
 3
 4
 5
 6
 7
 8
 9
 i f (code == 1)
 speed = 10;
 else if (code == 2)
 speed = 13;
 else if (halt == 1)
 speed = 0;
 12
10
 else
 11
 speed = 15;
 12
 return speed ;
 13
 14 }
 Here, there’s a few things to note: there is only one signal being set at any time, int speed. If you desire
 multiple outputs, you will need multiple ternary operators which operate using the same conditions. Addi
tionally, speed is always being set due to the unconditional “else” at the end of the chain. This is akin to
 using a multiplexer, and can be implemented easily using a dataflow assign statement.
 Verilog Implementation of Above C Code
 1 module motor(
 2 input halt,
 3 input [1:0] code,
 4 output [3:0] speed
 5 );
 6 assign speed = (code == 1) ? 10 :
 7
 8
 9
 10 endmodule
 (code == 2) ? 13 :
 (halt == 1) ? 0 :
 15 ;
 There will always be one hanging final output that is the default choice if none of the above conditions
 are met. Take note that the C code has a first-takes-priority logic when assigning speed, and similarly, the
 Verilog ternary assignment does the same. Take note that this ternary operates on both halt and on code,
 although the output is always assigned to the signal speed.
 It is always good to consider how your Verilog will synthesize to hardware. While a multiplexer’s se
lects can be derived from different signals, this will require more logic and hardware to implement. As a
 thought exercise, consider how the above Verilog can be thought of a as a multiplexer and the logic needed
 to implement this. It is not trivial, but fortunately the synthesis tool will take care of the fine-details.
 13
Enums/EnumeratedTypes
 Enums, introducedinSystemVerilog,areaneasywaytoassignmeaningtogroupingofvalues.Whenimple
mentingstatemachines inSystemVerilog, enumsallowonetogiveeachstate’snumericvalueadistinctive
 name. Thismakes formorereadablecode, andwhenviewingawaveforminModelSim, theenum’sname
 willappearinplaceof itsvalueaswell.Enumscanbedefinedintwodifferentways,bothshownhere:
 1 ...
 2 typedef enum logic [1:0] {IDLE, SPD_UP, COAST, SPD_DOWN} states;
 3 states state, nxt_state;
 4
 5 typedef enum logic [2:0] { SLEEP = 3'b000,
 6 ASCEND = 3'b001,
 7 PLATEAU = 3'b010,
 8 DESCEND = 3'b011,
 9 LAND = 3'b100
 10 } phases;
 11 phases phase, nxt_phase;
 12 ...
 ThefirstwayanenumisdefinedastoletVeriloginferthevaluesforeachstate.Thisisshownfortheenum
 called“states.”Theotherstyleistomanuallyassignanumericliteralvaluetoeachstate,asshownforthe
 enumphases.
 Miscellaneousnotesregardingenums:
 •Declareyourenumstypelogic. Ifyou’reusingenums,you’reinSystemVerilogsoyoumayaswelltake
 advantageof logic. SignalsoftypelogicpresentagreatconvenienceastheycanactasaVerilogwire
 orreg. Thismeansthatanenumsignal canbewrittentoinBehavioralVerilogas if itwereof type
 reg,orwrittentoasamodule’soutputasif itwereoftypewire.
 •Enumscanhaveavectoredwidthasshowninsquarebrackets.Therecannotbemoreenumpossibilities
 thanthatenum’sbitwidth.Onthecontrary,noteverynumericpossibilitymustbeused,asshownin
 thephasesenum.
 •Touseanenum, onemustfirstdeclareasignal of thatenum’s type. Todothis, onemust list the
 enum’sname, followedbythesignalnametobeofthatenumtype.Forexample,above,therearetwo
 signalsstateandnxtstateofenumtype“state”andtwosignalsphaseandnxtphase,ofenumtype
 “phases.”
 14
Behavioral Verilog
 Behavioral Verilog can be a double edged sword: it describes the desired behavior that the synthesized logic
 should follow. While, at times, it can be more readable, it also can implement undesired logic “behind-the
scenes” so one must take extra care when using it.
 The “always block” is the workhorse of Behavioral Verilog, although it can be used in various ways to
 infer combinational logic, state machines, flops, and latches. Signals modified using Behavior Verilog are
 required to be of type reg, not type wire. (If using System Verilog, type logic will also work).
 Logical Syntax
 Instead of indicating blocks with curly braces like C or Java, Verilog uses the keywords “begin” and “end”
 to do so, similar to the syntax of ALGOL derived languages. For example, consider the following snippet of
 code that may exist in a state machine, if the logic were to be expressed in the C-style syntax.
 1
 2
 3
 4
 5
 6
 7
 8
 1
 . . .
 i f ( halt == 0)
 nxt state = IDLE;
 else {
 moving = 1;
 i ncrement timer = 1;
 }
 . . .
 To express this the same way in Verilog, it can take on the following form. Note that these code snippets, as
 indicated with the preceding and trailing ellipses, assume that there already exists the indicated reg signals.
 ...
 2 if(!halt)
 3
 nxt_state = IDLE;
 4 else begin
 5
 6
 7 end
 8 ...
 moving = 1;
 increment_timer = 1;
 Note that if-else logic can only exist within an always block- a naked if-else statement will not compile.
 State Machines and Combinational Logic
 State machines are a common reason to use Behavioral Verilog. A state machine at minimum will be
 implemented using a flop to keep track of state, an always block for combinational logic, and a case statement
 within the always block such that ease case maps to a single state. Most common state machine pitfalls can
 be avoid by following these outlined guidelines:
 1. Give a default value to all mutated registers at the top of the always blocks
 1.1. When an always block reevaluates, every signal which it modifies needs to receive some value
 when the block is reevaluated. Failure to do so indicates that the value will keep the same value
 it previously had, behavior that indicates a latch. A reg with a defaulted output can be given a
 new value in a state’s case clause.
 1.2. Latches in state machines can cause unpredictable behavior and should be avoided. If you find
 yourself needing a value assigned in a previous state, consider adding another state which has
 that value assumed, or adding a flop with an enable which is written to in a previous state.
 1.3. If a signal on the left hand side is changed in any state of the state machine, it should be defaulted
 at the top for all other states.
 2. Exclusively use blocking statements
 15
2.1. The nonblocking assignment operator, “<=”, should be exclusively reserved for flopped logic.
 2.2. Assignments should be done similar to in C or Java, using a single equals sign.
 2.3. This rule is naturally intuitive- if you don’t know what nonblocking means, you’re probably OK.
 3. Use “always(*)” in Verilog, or “always comb” in System Verilog
 3.1. Always blocks rely on a sensitivity list which tells them when to reevaluate. Certain logic, like
 that of a flop, should only depend on a clock edge or an async reset/preset if applicable. However,
 combinational logic like that of a state machine should always be reevaluating if any dependency
 changes.
 3.2. Verilog’s wildcard operator “*” does this in a concise manner that is less error-prone than listing
 out every signal. In System Verilog, combinational logic can be designated using always comb in
 place of always(*). The always comb construct does not have a sensitivity list as it is sensitive to
 every dependency inside of it.
 4. Define a default case within your state machine
 4.1. The default keyword guarantees that the state machine can recover with defined behavior if an
 undefined or overlooked state is somehow moved into.
 5. Avoid self-referential assignments (i.e. circular logic)
 5.1. Self referential code such as “timer = timer + 1” will spiral out of control. Here, timer on the
 right hand side exists in the dependency list for timer on the left hand side. This means that
 when this statement executes, the value of timer on the left hand side changes so the entire always
 block is reevaluated. Reevaluating this statement causes timer on the left hand side to change so
 the entire always block is reevaluated, ad infinitum.
 5.2. If you find yourself wanting to use self-referential logic, combination logic is not the right place
 to do this. Consider doing so using flopped logic with an enable so that the logic is only sensitive
 to the edge of a clock. The enable for this flop can be controlled from a state machine.
 The above rules may seem daunting, but in actuality are rather simple to implement. See the state machine
 implementation in the following section, Putting It All Together.
 16
PuttingItAllTogether
 Thisstatemachinecombinesprinciplesfromeachoftheabovesections.
 SystemVerilogStateMachine
 1 `default_nettype none
 2 module motor(
 3 input wire clk,
 4 input wire rst,
 5 input wire move,
 6 output wire [3:0] velocity
 7 );
 8
 9 // State enums, state flop
 10 typedef enum logic [1:0] {IDLE, SPD_UP, COAST, SPD_DOWN} states;
 11 states state, nxt_state;
 12 // Assume that there is a basic D-flip-flop module dff defined elsewhere.
 13 dff stateff[1:0](.d(nxt_state), .q(state), .clk(clk), .rst(rst));
 14
 15 // 4-bit timer logic
 16 reg inc_tmr;
 17 wire [3:0] tmr_in, tmr;
 18 assign tmr_in = (inc_tmr) ? tmr + 1 : tmr;
 19 dff timer[3:0](.d(tmr_in), .q(tmr), .clk(clk), .rst(rst));
 20
 21 // Speed and direction logic
 22 reg [2:0] speed;
 23 reg direction;
 24 assign velocity = {direction, speed};
 25
 26 always_comb begin
 27 // Default SM Outputs
 28 inc_tmr = 0;
 29 speed = 0;
 30 nxt_state = state;
 31 direction = 1;
 32 case (state)
 33 SPD_UP : begin
 34 speed = 3'b100;
 35 if(tmr == 0)
 36 nxt_state = COAST;
 37 else
 38 inc_tmr = 1;
 39 end
 40 COAST : begin
 41 speed = 3'b111;
 42 if(!move)
 43 nxt_state = SPD_DOWN;
 44 end
 45 SPD_DOWN : begin
 46 direction = 0;
 47 speed = 3'b011;
 48 if(tmr == 0)
 49 nxt_state = IDLE;
 50 else
 51 inc_tmr = 1;
 52 end
 53 default : begin // Default to IDLE state
 54 speed = 3'b000;
 55 if(move) begin
 56 nxt_state = SPD_UP;
 57 inc_tmr = 1;
 58 end
 59 end
 60 endcase
 61 end
 62 endmodule
 63 `default_nettype wire
 17
Common Compiler Errors and How To Fix Them
 • Missing port in ansi port list.
 Do you have a trailing comma following the last port in your module’s port list definition?
 • file.sv(18): near ”assign”: syntax error, unexpected assign, expecting ’;’
 On the line prior to the keyword, see if a semicolon is missing.
 Check the above line (here, line 17) for a missing semicolon.
 • Illegal reference to net ”speed”
 The net “speed” probably should be changed to type reg if it is of type wire.
 • The generate if condition must be a constant expression.
 If-else can only be used in Behavior Verilog, within an always block.
 18