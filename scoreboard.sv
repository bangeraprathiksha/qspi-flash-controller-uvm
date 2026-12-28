        `uvm_info("QSPI_SCB", $sformatf("Pending XIP Queue      = %0d", xip_queue.size()), UVM_LOW)
  endfunction

endclass
*/

`uvm_analysis_imp_decl(_apb)
`uvm_analysis_imp_decl(_ahb)
`uvm_analysis_imp_decl(_apb_qspi)
`uvm_analysis_imp_decl(_ahb_qspi)
`uvm_analysis_imp_decl(_read_data)

class scoreboard extends uvm_scoreboard;

    `uvm_component_utils(scoreboard)

    // Analysis implementations for normal bus transactions
    uvm_analysis_imp_apb #(apb_seq_item, scoreboard) ap_imp_apb;
    uvm_analysis_imp_ahb #(ahb_seq_item, scoreboard) ap_imp_ahb;

    // Analysis implementation for actual QSPI transaction
    uvm_tlm_analysis_fifo #(qspi_seq_item) qspi_fifo;

    // Analysis implementations for expected QSPI transactions
    uvm_analysis_imp_apb_qspi #(qspi_transaction_t, scoreboard) ap_imp_apb_qspi;
    uvm_analysis_imp_ahb_qspi #(qspi_transaction_t, scoreboard) ap_imp_ahb_qspi;
  
    uvm_analysis_imp_read_data #(bit [31:0], scoreboard) ap_imp_read_data;
    bit [31:0] expected_read_queue[$];

    // Expected transaction queues
    qspi_transaction_t indirect_queue[$];
    qspi_transaction_t xip_queue[$];

    qspi_seq_item sample;
    qspi_seq_item sample_queue[$];

    qspi_transaction_t expected_tr;
    qspi_transaction_t actual_tr;

    bit [2047:0] expected_flash_data;
    int unsigned flash_word_count;
  
    bit [31:0] xip_buffer[bit [31:0]];
  
    // Transaction counters
    int apb_count;
    int ahb_count;
    int qspi_count;
    int pass_count;
    int fail_count;

    function new(string name = "qspi_scoreboard", uvm_component parent = null);
        super.new(name, parent);

        ap_imp_apb      = new("ap_imp_apb", this);
        ap_imp_ahb      = new("ap_imp_ahb", this);
	    qspi_fifo       = new("qspi_fifo", this);
        ap_imp_apb_qspi = new("ap_imp_apb_qspi", this);
        ap_imp_ahb_qspi = new("ap_imp_ahb_qspi", this);
        ap_imp_read_data = new("ap_imp_read_data", this);

        apb_count  = 0;
        ahb_count  = 0;
        qspi_count = 0;
        pass_count = 0;
        fail_count = 0;
    endfunction

    // APB bus transaction
    function void write_apb(apb_seq_item tr);
        apb_count++;
        `uvm_info("QSPI_SCB",$sformatf("APB transaction received: ADDR=%0h WRITE=%0b WDATA=%0h RDATA=%0h",tr.paddr, tr.pwrite, tr.pwdata, tr.prdata), UVM_MEDIUM)
    endfunction

    // AHB bus transaction
	function void write_ahb(ahb_seq_item tr);
    	ahb_count++;
    	if (!tr.hwrite) begin
        	if (xip_buffer.exists(tr.haddr)) begin
            	`uvm_info("QSPI_SCB",$sformatf("READ DATA: Expected=%08h Actual=%08h", xip_buffer[tr.haddr], tr.hrdata), UVM_LOW)
        	    if (tr.hrdata === xip_buffer[tr.haddr]) begin
            	    pass_count++;
                	`uvm_info("QSPI_SCB", "AHB XIP READ PASSED", UVM_LOW)
            	end
            	else begin
                	fail_count++;
                	`uvm_error("QSPI_SCB",$sformatf("AHB XIP READ FAILED: ADDR=%08h", tr.haddr))
            	end
        	end
        	else begin
            	`uvm_error("QSPI_SCB",$sformatf("Expected data not found for address %08h",tr.haddr))
        	end
    	end
	endfunction

    // Expected indirect transaction from APB monitor
    function void write_apb_qspi(qspi_transaction_t tr);
        indirect_queue.push_back(tr);
        `uvm_info("QSPI_SCB", $sformatf("Expected INDIRECT transaction queued: OPCODE=%02h ADDRESS=%08h", tr.opcode, tr.address),UVM_MEDIUM)
    endfunction
    
    // Expected XIP transaction from AHB monitor
    function void write_ahb_qspi(qspi_transaction_t tr);
        xip_queue.push_back(tr);
       `uvm_info("QSPI_SCB", $sformatf("Expected XIP transaction queued: OPCODE=%02h ADDRESS=%08h", tr.opcode, tr.address),UVM_MEDIUM)
    endfunction
  
    function void write_read_data(bit [31:0] data);
      expected_read_queue.push_back(data);
      `uvm_info("SB",$sformatf("Expected flash read data = %08h", data),UVM_MEDIUM)
    endfunction

    function automatic int get_lane_count(bit [1:0] width);
      case (width)
        2'b00: return 1;  // Single
        2'b01: return 2;  // Dual
        2'b10: return 4;  // Quad
        default: return 0;
      endcase
    endfunction
  
    function automatic bit [3:0] get_read_data(int index, int lanes);
      case (lanes)
        1: return {3'b000, sample_queue[index].io_1};
        2: return {2'b00, sample_queue[index].io_1,
                          sample_queue[index].io_0};
        4: return {sample_queue[index].io_3,
                   sample_queue[index].io_2,
                   sample_queue[index].io_1,
                   sample_queue[index].io_0};
        default: return 4'b0000;
      endcase
  endfunction

    function automatic bit [3:0] get_io_data( int index, int lanes); //(0,1) take the sample 0 and read only single line, (0,4) take sample 0 and read quad mode
      case (lanes)
        1: return {3'b000, sample_queue[index].io_0};
        2: return {2'b00, sample_queue[index].io_1,sample_queue[index].io_0};
        4: return {sample_queue[index].io_3, sample_queue[index].io_2, sample_queue[index].io_1, sample_queue[index].io_0};
        default: return 4'b0000;
      endcase
    endfunction
  
//     function bit get_xip_expected(bit [31:0] actual_address,output qspi_transaction_t tr);
//     	int index;
//     	for (int i = 0; i < xip_queue.size(); i++) begin
//         	if (xip_queue[i].address == actual_address) begin
//             	tr = xip_queue[i];
//             	xip_queue.delete(i);
//            	 	return 1'b1;
//         	end
//     	end
//    	 	return 1'b0;
// 	endfunction

	function bit get_xip_expected(bit [31:0] actual_address,output qspi_transaction_t tr);
    	bit [31:0] line_address;
    	bit found;
    	found = 0;
    	// Find the exact address first
    	for (int i = 0; i < xip_queue.size(); i++) begin
        	if (xip_queue[i].address == actual_address) begin
            	tr = xip_queue[i];
            	found = 1;
            	break;
        	end
    	end
    	if (!found)
        	return 1'b0;
    	// Calculate 16-byte cache line base address
    	line_address = actual_address & 32'hFFFFFFF0;
    	// Remove all expectations belonging to this cache line
    	for (int i = xip_queue.size() - 1; i >= 0; i--) begin
        	if ((xip_queue[i].address & 32'hFFFFFFF0) == line_address) begin
            	`uvm_info("QSPI_SCB",$sformatf("Removing XIP expectation: ADDR=%08h",xip_queue[i].address),UVM_LOW)
            	xip_queue.delete(i);
        	end
    	end
   	 	return 1'b1;
	endfunction


    task reference_model(qspi_transaction_t expected_tr, bit is_xip);

      int unsigned word_count;
      bit [31:0] word_data;
      
      qspi_transaction_t actual_tr;

      int opcode_cycles;
      int address_cycles;
      int mode_cycles;
      int data_cycles;
  
      int opcode_lanes;
      int address_lanes;
      int mode_lanes;
      int data_lanes;

      int address_start;
      int mode_start;
      int data_start;

      int opcode_bits;
      int address_bits;
      int mode_bits;
      int data_bits;

      int dummy_cycles;

      int fixed_cycles;
      int index;

      // Initialize actual transaction
      actual_tr = '0;

      // 1. Get lane configuration
      opcode_lanes  = get_lane_count(expected_tr.line_width[7:6]);
      address_lanes = get_lane_count(expected_tr.line_width[5:4]);
      mode_lanes    = get_lane_count(expected_tr.line_width[3:2]);
      data_lanes    = get_lane_count(expected_tr.line_width[1:0]);
      `uvm_info("QSPI_SCB", $sformatf("LINE_WIDTH=%02h OPCODE_LANES=%0d ADDRESS_LANES=%0d MODE_LANES=%0d DATA_LANES=%0d", expected_tr.line_width, opcode_lanes, address_lanes, mode_lanes, data_lanes), UVM_MEDIUM)

      // 2. Calculate phase bits
      opcode_bits  = 8;
      address_bits = expected_tr.address_length * 8;
      mode_bits = expected_tr.enable[2] ? 8 : 0;
      data_bits = (expected_tr.enable[1] || expected_tr.enable[0]) ? expected_tr.data_length * 8 : 0;
      `uvm_info("QSPI_SCB", $sformatf("PHASE BITS: OPCODE_BITS=%0d ADDRESS_BITS=%0d MODE_BITS=%0d DATA_BITS=%0d", opcode_bits, address_bits, mode_bits, data_bits), UVM_MEDIUM)

      // 3. Calculate phase clocks
      opcode_cycles = (opcode_bits + opcode_lanes - 1) / opcode_lanes; //beacause for 4 quad (8+4)/4= 3 not coorect so (8+(4-1))/4
       `uvm_info("QSPI_SCB", $sformatf("OPCODE_CYCLE = %0h ", opcode_cycles), UVM_MEDIUM)    

      address_cycles = 0;
      mode_cycles    = 0;
      data_cycles    = 0;

      if (expected_tr.enable[3])
        address_cycles = (address_bits + address_lanes - 1) / address_lanes;

      if (expected_tr.enable[2])
        mode_cycles = (mode_bits + mode_lanes - 1)/ mode_lanes;

      if (expected_tr.enable[1] || expected_tr.enable[0])
        data_cycles = (data_bits + data_lanes - 1)/ data_lanes;

      // 4. Calculate phase positions
      address_start = opcode_cycles;
      mode_start = address_start + address_cycles;
      fixed_cycles = opcode_cycles + address_cycles + mode_cycles + data_cycles;

      // 5. Calculate actual dummy cycles
      dummy_cycles = sample_queue.size() - fixed_cycles;
      if (dummy_cycles < 0) begin
        `uvm_error("QSPI_SCB","Insufficient QSPI samples")
        fail_count++;
        return;
      end

      data_start = mode_start + mode_cycles + dummy_cycles;

      // 6. Decode opcode
      index = 0;
      for (int i = 0; i < opcode_cycles; i++) begin
        actual_tr.opcode = (actual_tr.opcode << opcode_lanes) | get_io_data(index, opcode_lanes);
        index++;
      end
      `uvm_info("QSPI_SCB", $sformatf("actual_opcode =%0h", actual_tr.opcode), UVM_MEDIUM)

      // 7. Decode address
      index = address_start;
      if (expected_tr.enable[3]) begin
        for (int i = 0; i < address_cycles; i++) begin
            actual_tr.address = (actual_tr.address << address_lanes) | get_io_data(index, address_lanes);
            index++;
        end
      end
      `uvm_info("QSPI_SCB", $sformatf("actual_address =%0h", actual_tr.address), UVM_MEDIUM)
      
      // For XIP, find the matching expected transaction
	  if (is_xip) begin
    	if (!get_xip_expected(actual_tr.address, expected_tr)) begin
          `uvm_error("QSPI_SCB", $sformatf("No expected XIP transaction for address %08h",actual_tr.address))
          fail_count++;
          return;
   	 	end
	  end

      // 8. Decode mode
      index = mode_start;
      if (expected_tr.enable[2]) begin
        for (int i = 0; i < mode_cycles; i++) begin
            actual_tr.mode = (actual_tr.mode << mode_lanes) | get_io_data(index, mode_lanes);
            index++;
        end
      end
      `uvm_info("QSPI_SCB", $sformatf("actual_mode =%0h", actual_tr.mode), UVM_MEDIUM)

      //9. Decode data
      index = data_start;

      if (expected_tr.enable[1] || expected_tr.enable[0]) begin
        for (int i = 0; i < data_cycles; i++) begin
          if (expected_tr.enable[0])
            actual_tr.data = (actual_tr.data << data_lanes) | get_read_data(index, data_lanes);
          else
            actual_tr.data = (actual_tr.data << data_lanes) | get_io_data(index, data_lanes);
          index++;
        end
      end
	  `uvm_info("QSPI_SCB", $sformatf("actual_data =%0h", actual_tr.data), UVM_MEDIUM)
      
     // Get expected read data from flash model
     if (expected_tr.enable[0] && expected_tr.opcode == 8'hEB) begin

      	// Number of 32-bit words
      	word_count = (expected_tr.data_length + 3) / 4;

      	if (expected_read_queue.size() < word_count) begin
          	`uvm_error("QSPI_SCB", $sformatf("Insufficient flash data: Required=%0d Available=%0d", word_count, expected_read_queue.size()))
         	fail_count++;
        	return;
    	end

    	expected_tr.data = '0;

    	// Store each word in buffer and combine expected data
		for (int i = 0; i < word_count; i++) begin
    		word_data = expected_read_queue.pop_front();
    		// Store individual 32-bit word
    		xip_buffer[expected_tr.address + (i * 4)] = word_data;

    		// Combine words for complete QSPI comparison
    		expected_tr.data = (expected_tr.data << 32) | word_data;

    		`uvm_info("QSPI_SCB",$sformatf("XIP BUFFER: ADDR=%08h DATA=%08h", expected_tr.address + (i * 4), word_data), UVM_LOW)
		end

		// Display first 32-bit word comparison
		`uvm_info("QSPI_SCB",$sformatf("READ DATA: Expected=%08h Actual=%08h",xip_buffer[expected_tr.address], actual_tr.data[127:96]), UVM_LOW)
     end

      // 10. Fill other information
      actual_tr.address_length = expected_tr.address_length;
      actual_tr.data_length    = expected_tr.data_length;
      actual_tr.line_width     = expected_tr.line_width;
      actual_tr.enable         = expected_tr.enable;
      actual_tr.dummy_cycles   = dummy_cycles;
      actual_tr.is_indirect    = expected_tr.is_indirect;

      // 11. Print actual transaction
      `uvm_info("QSPI_SCB",$sformatf({"ACTUAL TRANSACTION: OPCODE=%02h ADDRESS=%08h ","MODE=%02h DUMMY=%0d DATA=%0h"}, actual_tr.opcode, actual_tr.address, actual_tr.mode, actual_tr.dummy_cycles, actual_tr.data),UVM_LOW)

      // 12. Compare
      compare_qspi_transaction(expected_tr, actual_tr);
    endtask
  
    task run_phase(uvm_phase phase);

      qspi_seq_item sample;
      qspi_transaction_t expected_tr;

      forever begin

        // Clear samples from the previous transaction
        sample_queue.delete();

        // Wait until CSn goes LOW
        do begin
            qspi_fifo.get(sample);
        end while (sample.csn !== 1'b0);
	    
        `uvm_info("SCB",$sformatf("Recieved 1st trsnafer IO[3:0]=%b%b%b%b",sample.io_3,sample.io_2,sample.io_1,sample.io_0),UVM_LOW)	

        // Store the first QSPI sample
        sample_queue.push_back(sample);

        // Collect samples until CSn goes HIGH
        forever begin
            qspi_fifo.get(sample);
            if (sample.csn === 1'b1) begin
		      `uvm_info("SCB", "Csn is deasserted",UVM_LOW)
                break;
            end
            sample_queue.push_back(sample);
        end
        qspi_count++;
        `uvm_info("QSPI_SCB", $sformatf("Collected QSPI samples = %0d",sample_queue.size()),UVM_MEDIUM)
        // Get expected transaction
        if (indirect_queue.size() > 0) begin
    		expected_tr = indirect_queue.pop_front();
    		reference_model(expected_tr, 1'b0);
		end
		else begin
    		if (xip_queue.size() == 0) begin
        `		uvm_error("QSPI_SCB", "No expected XIP transaction available")
        		fail_count++;
        		continue;
    		end
    		// Use the XIP configuration to decode the actual transaction.
    		expected_tr = xip_queue[0];
    		reference_model(expected_tr, 1'b1);
		end
      end
    endtask
  
  
    function void compare_qspi_transaction( qspi_transaction_t expected_tr, qspi_transaction_t actual_tr);
      bit mismatch = 1'b0;
      // 1. Compare opcode
      if (expected_tr.opcode !== actual_tr.opcode) begin
        mismatch = 1'b1;
        `uvm_error("QSPI_SCB",$sformatf("OPCODE mismatch: Expected=%02h Actual=%02h",expected_tr.opcode, actual_tr.opcode))
      end

      // 2. Compare address if address phase is enabled
      if (expected_tr.enable[3]) begin
        if (expected_tr.address !== actual_tr.address) begin
            mismatch = 1'b1;
            `uvm_error("QSPI_SCB",$sformatf("ADDRESS mismatch: Expected=%08h Actual=%08h",expected_tr.address, actual_tr.address))
        end
      end

      // 3. Compare mode if mode phase is enabled
      if (expected_tr.enable[2]) begin
        if (expected_tr.mode !== actual_tr.mode) begin
            mismatch = 1'b1;
            `uvm_error("QSPI_SCB",$sformatf("MODE mismatch: Expected=%02h Actual=%02h",expected_tr.mode, actual_tr.mode))
        end
      end

      // 4. Compare dummy cycles
      if (expected_tr.dummy_cycles !== actual_tr.dummy_cycles) begin
        mismatch = 1'b1;
        `uvm_error("QSPI_SCB",$sformatf("DUMMY CYCLES mismatch: Expected=%0d Actual=%0d",expected_tr.dummy_cycles, actual_tr.dummy_cycles))
      end

      // 5. Compare data for Page Program
      if (expected_tr.enable[0] || expected_tr.enable[1]) begin
        if (expected_tr.data !== actual_tr.data) begin
          mismatch = 1'b1;
        `uvm_error("QSPI_SCB", $sformatf("DATA mismatch: Expected=%08h Actual=%08h", expected_tr.data, actual_tr.data))
        end
      end

      // 6. Display status
      if (mismatch) begin
        fail_count++;
        `uvm_error("QSPI_SCB","QSPI transaction comparison FAILED")
      end
      else begin
        pass_count++;
        `uvm_info("QSPI_SCB","QSPI transaction comparison PASSED", UVM_LOW)
      end
      
    endfunction


    // Report phase
    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("QSPI_SCB", $sformatf("APB Transactions       = %0d", apb_count), UVM_LOW)
        `uvm_info("QSPI_SCB", $sformatf("AHB Transactions       = %0d", ahb_count), UVM_LOW)
        `uvm_info("QSPI_SCB", $sformatf("QSPI Transactions      = %0d", qspi_count), UVM_LOW)
        `uvm_info("QSPI_SCB", $sformatf("Passed Comparisons     = %0d", pass_count), UVM_LOW)
        `uvm_info("QSPI_SCB", $sformatf("Failed Comparisons     = %0d", fail_count), UVM_LOW)
        `uvm_info("QSPI_SCB", $sformatf("Pending Indirect Queue = %0d", indirect_queue.size()), UVM_LOW)
        `uvm_info("QSPI_SCB", $sformatf("Pending XIP Queue      = %0d", xip_queue.size()), UVM_LOW)
    endfunction

endclass
