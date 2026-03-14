////////////////////////////////////////////////\\
// FSM.sv : Control FSM for runDetect block      \\
// that detects a run of numbers of length        \\
// 4 or greater that are all greater than          \\
// a threshold.                                     \\
//                                                  //
// Student 1 Name: <<Adam Shebani>>      //
// Student 2 Name: <<  >> //
///////////////////////////////////////////////////
module FSM(
  input clk, 			// system clock
  input rst_n,			// active low asynch reset
  input strtCapCmp,		// initiate capture and compare
  input gt,				// current sig > threshold
  input run3,			// currently 3 prev values of sig > threshold
  output logic cap,		// capture sig value as threshold and clear N_abv
  output logic inc,		// inc N_abv counter
  output logic rst_run	// reset the run counter
);

  ///////////////////////////////////////////////////////////////////////
  // NOTE: you may need to modify this for different number of states //
  // The IDLE state has been named for you.  Give your other states  //
  // meaningful names.                                              //
  ///////////////////////////////////////////////////////////////////
  typedef enum reg[2:0] {IDLE=3'b001, Run=3'b010, RunInc=3'b100} state_t;
  
  ///////////////////////////////////////
  // Declare nxt_state of our state_t //
  /////////////////////////////////////
  state_t nxt_state;
  
  //////////////////////////////////
  // Declare any internal signsl //
  ////////////////////////////////
  logic [2:0] state;		// might have to change width depending on # of states
  
  //////////////////////////////////////////////////////////
  // Instantiate state flops                             //
  // NOTE: perhaps you need a state4_reg or different?? //
  ///////////////////////////////////////////////////////
  state3_reg iST(.clk(clk), .rst_n(rst_n), .nxt_state(nxt_state), .state(state));
  
  //////////////////////////////////////////////
  // State transitions and outputs specified //
  // next as combinational logic with case  //
  ///////////////////////////////////////////		
  always_comb begin
	cap = 1'b0; inc = 1'b0; rst_run = 1'b0;
	nxt_state = state_t'(state);
	
	case (state)
	
	  IDLE: begin
		rst_run = 1'b1;
        if (strtCapCmp) 	
			cap = 1'b1;
		if (gt)
			nxt_state = Run;
		else nxt_state = IDLE;
	  end
	
	  Run: begin
		if (!gt) begin
			rst_run = 1'b1;
			nxt_state = IDLE;
		end
		else if (run3) begin
			inc = 1'b1;
			nxt_state = RunInc;
		end
		else begin
			nxt_state = Run;
		end
	end	

	  RunInc: begin
		if (!gt) begin
			rst_run = 1'b1;
			nxt_state = IDLE;
		end
		else begin
			nxt_state = RunInc;
			end
		end
	endcase
  end
		
endmodule

still getting logic errors...