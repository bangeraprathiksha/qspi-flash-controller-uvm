//`include "defines.svh"
class qspi_flash_model extends uvm_component;

  	`uvm_component_utils(qspi_flash_model)

  	virtual qspi_intf vif;

  	bit [7:0]  opcode;
  	bit [31:0] read_data;

  	function new(string name = "qspi_flash_model",uvm_component parent = null);
    	super.new(name, parent);
  	endfunction
  
  	function void build_phase(uvm_phase phase);
    	super.build_phase(phase);
    	if (!uvm_config_db #(virtual qspi_intf)::get(this, "", "vif", vif))
      	`uvm_fatal("QSPI_FLASH","QSPI virtual interface not found")
  	endfunction

	task run_phase(uvm_phase phase);

    	vif.flash_oe = 1'b0;
    	vif.flash_io = 4'b0000;

    	forever begin

        	opcode = 8'h00;
		$display("QSPI_FLASH");
        	wait (vif.csn === 1'b0);
		$display("[%0t] QSPI_FLASH: CSn became LOW",$time);
        	repeat (8) begin
            	  @(posedge vif.sclk);
            	  if (vif.csn !== 1'b0)begin
			$display("breaking");
                	break;
		  end
            	  opcode = {opcode[6:0], vif.io_0};
        	end
                `uvm_info("QSPI_FLASH",$sformatf("final opcode = 0x%0h", opcode),UVM_MEDIUM)

        	case (opcode)
            	// xip read
            	8'hEB: begin

                  	// address - default (24)
                	repeat (6) @(posedge vif.sclk);
			$display("waiting for address");

                  	// mode - FF (8 bits)
                	repeat (2) @(posedge vif.sclk);
			$display("waiting for mode");

                	// Wait for 4 dummy clock cycles
                	repeat (4) @(posedge vif.sclk);
			$display("waiting for dummy");

                	if (vif.csn === 1'b0) begin
                    	read_data = $urandom;
                    	`uvm_info("QSPI_FLASH",$sformatf("Read data = 0x%0h",read_data),UVM_MEDIUM)
                        expected_data_queue.push_back(read_data);
		
				vif.flash_oe = 1'b1;

				// Drive first nibble before the first data sampling edge
				vif.flash_io = read_data[31:28];

				for (int i = 7; i >= 0; i--) begin
  					@(posedge vif.sclk);
  					if (vif.csn !== 1'b0)
    						break;
  					$display("[%0t] FLASH nibble sampled = %h", $time, vif.flash_io);

  					if (i > 0) begin
    						@(negedge vif.sclk);
    						vif.flash_io = read_data[(i-1)*4 +: 4];
  					end
				end

				// Release the bus after the final sampling edge
				@(negedge vif.sclk);
				vif.flash_oe = 1'b0;
				vif.flash_io = 4'b0000;
			$display("done -model");
                	end
            	end
		
		8'h02: begin
    			`uvm_info("QSPI_FLASH", "Page Program command detected", UVM_MEDIUM)
    			// Address phase: 3 bytes, single-line
    			repeat (24) begin
        			@(posedge vif.sclk);
        			if (vif.csn !== 1'b0)
            				break;
    			end
    			// Data phase: 4 bytes = 32 bits, single-line
    			repeat (32) begin
       				@(posedge vif.sclk);
        			if (vif.csn !== 1'b0)
            				break;
    			end
    			// Flash does not drive the bus during Page Program
    			vif.flash_oe = 4'b0000;
    			vif.flash_io = 4'b0000;
    			`uvm_info("QSPI_FLASH", "Page Program transaction received", UVM_MEDIUM)
		end
		 //other read - Fast Read, Read Status Reg 1 (RDSR1), Read JEDEC ID (RDID)
            	default: begin
                  	`uvm_error("QSPI_FLASH",$sformatf("unsupported opcode = 0x%02h",opcode))
            	end

        	endcase

        	vif.flash_oe = 1'b0;
        	vif.flash_io = 4'b0000;
        	wait (vif.csn === 1'b1);
		end
	endtask
endclass
