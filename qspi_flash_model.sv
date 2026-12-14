//`include "defines.svh"
/*class qspi_flash_model extends uvm_component;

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
endclass*/





class qspi_flash_model extends uvm_component;

    `uvm_component_utils(qspi_flash_model)

    virtual qspi_intf vif;

    bit [7:0]  opcode;
    bit [31:0] read_data;

    // Write Enable Latch and Write In Progress
    bit wel;
    bit wip;

    // Page Program captured values
    bit [23:0] pp_address;
    bit [31:0] pp_data;

    function new(string name = "qspi_flash_model",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction


    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db #(virtual qspi_intf)::get(
                this, "", "vif", vif))
            `uvm_fatal("QSPI_FLASH",
                       "QSPI virtual interface not found")
    endfunction


    task run_phase(uvm_phase phase);

        bit transaction_complete;

        wel = 1'b0;
        wip = 1'b0;

        vif.flash_oe = 1'b0;
        vif.flash_io = 4'b0000;

        forever begin

            opcode = 8'h00;

            // Wait for chip select
            wait (vif.csn === 1'b0);

            $display("[%0t] QSPI FLASH: CSn LOW", $time);

            // =====================================
            // OPCODE PHASE
            // =====================================

            repeat (8) begin

                @(posedge vif.sclk);

                if (vif.csn !== 1'b0)
                    break;

                opcode = {opcode[6:0], vif.io_0};

            end

            `uvm_info("QSPI_FLASH",
                $sformatf("Received OPCODE = 0x%02h", opcode),
                UVM_MEDIUM)


            case (opcode)

                // =====================================
                // WRITE ENABLE (0x06)
                // =====================================

                8'h06: begin

                    `uvm_info("QSPI_FLASH",
                        "Write Enable command detected",
                        UVM_MEDIUM)

                    wel = 1'b1;

                    $display("[%0t] FLASH WEL = 1", $time);

                end


                // =====================================
                // PAGE PROGRAM (0x02)
                // =====================================

                8'h02: begin

                    pp_address = '0;
                    pp_data = '0;
                    transaction_complete = 1'b1;

                    `uvm_info("QSPI_FLASH",
                        "Page Program command detected",
                        UVM_MEDIUM)

                    if (wel == 1'b1) begin

                        // Address phase: 24 bits
                        for (int i = 0; i < 24; i++) begin

                            @(posedge vif.sclk);

                            if (vif.csn !== 1'b0) begin
                                transaction_complete = 1'b0;
                                break;
                            end

                            pp_address =
                                {pp_address[22:0], vif.io_0};

                        end


                        // Data phase: 32 bits
                        if (transaction_complete) begin

                            for (int i = 0; i < 32; i++) begin

                                @(posedge vif.sclk);

                                if (vif.csn !== 1'b0) begin
                                    transaction_complete = 1'b0;
                                    break;
                                end

                                pp_data =
                                    {pp_data[30:0], vif.io_0};

                            end

                        end


                        if (transaction_complete) begin

                            `uvm_info("QSPI_FLASH",
                                $sformatf(
                                    "PAGE PROGRAM: ADDRESS=%08h DATA=%08h",
                                    pp_address, pp_data),
                                UVM_MEDIUM)

                            $display(
                                "[%0t] FLASH RECEIVED ADDRESS = %06h DATA = %08h",
                                $time, pp_address, pp_data);

                            // Page Program consumes WEL
                            wel = 1'b0;
                            wip = 1'b1;

                            $display("[%0t] FLASH WEL CLEARED, WIP = 1",
                                     $time);

                            // Simulate flash programming time
                            fork
                                begin
                                    #5000;
                                    wip = 1'b0;

                                    $display("[%0t] FLASH PROGRAM COMPLETE, WIP = 0",
                                             $time);
                                end
                            join_none

                        end
                        else begin

                            `uvm_error("QSPI_FLASH",
                                "Incomplete Page Program transaction")

                        end

                    end
                    else begin

                        `uvm_error("QSPI_FLASH",
                            "Page Program received without WREN")

                    end

                end


                // =====================================
                // QUAD I/O READ (0xEB)
                // =====================================

                8'hEB: begin

                    // Address phase
                    repeat (6)
                        @(posedge vif.sclk);

                    // Mode phase
                    repeat (2)
                        @(posedge vif.sclk);

                    // Dummy cycles
                    repeat (4)
                        @(posedge vif.sclk);

                    if (vif.csn === 1'b0) begin

                        read_data = $urandom;

                        `uvm_info("QSPI_FLASH",
                            $sformatf("Read data = 0x%08h",
                                      read_data),
                            UVM_MEDIUM)

                        expected_data_queue.push_back(read_data);

                        vif.flash_oe = 1'b1;

                        // First nibble
                        vif.flash_io = read_data[31:28];

                        for (int i = 7; i >= 0; i--) begin

                            @(posedge vif.sclk);

                            if (vif.csn !== 1'b0)
                                break;

                            $display(
                                "[%0t] FLASH nibble = %h",
                                $time, vif.flash_io);

                            if (i > 0) begin

                                @(negedge vif.sclk);

                                vif.flash_io =
                                    read_data[(i-1)*4 +: 4];

                            end

                        end

                        @(negedge vif.sclk);

                        vif.flash_oe = 1'b0;
                        vif.flash_io = 4'b0000;

                    end

                end


                // =====================================
                // READ STATUS REGISTER-1 (0x05)
                // =====================================

                8'h05: begin

                    `uvm_info("QSPI_FLASH",
                        "Read Status Register command detected",
                        UVM_MEDIUM)

                    // Bit 0 = WIP
                    // Bit 1 = WEL
                    read_data = {6'b0, wel, wip};

                    `uvm_info("QSPI_FLASH",
                        $sformatf("FLASH STATUS = 0x%02h",
                                  read_data[7:0]),
                        UVM_MEDIUM)

                    // Drive status byte on IO1 (MISO)
                    vif.flash_oe = 1'b1;

                    for (int i = 7; i >= 0; i--) begin

                        @(negedge vif.sclk);

                        if (vif.csn !== 1'b0)
                            break;

                        vif.flash_io[1] = read_data[i];

                    end

                    vif.flash_oe = 1'b0;
                    vif.flash_io = 4'b0000;

                end


                // =====================================
                // UNSUPPORTED OPCODE
                // =====================================

                default: begin

                    `uvm_error("QSPI_FLASH",
                        $sformatf(
                            "Unsupported opcode = 0x%02h",
                            opcode))

                end

            endcase


            // Release flash bus
            vif.flash_oe = 1'b0;
            vif.flash_io = 4'b0000;

            // Wait until transaction ends
            wait (vif.csn === 1'b1);

        end

    endtask

endclass

