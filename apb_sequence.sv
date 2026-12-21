/*
    task body();

        uvm_status_e status;
        uvm_reg_data_t rdata;
        bit wip;
       
        if (reg_model == null)
            `uvm_fatal("RAL", "Register model handle is NULL")


        // =====================================
        // Initial status read
        // =====================================

        reg_model.status.read(status, rdata);

        `uvm_info("QSPI_RAL_SEQ",$sformatf("Initial Status = %0h", rdata),UVM_MEDIUM)


        // =====================================
        // WREN - First Page Program
        // =====================================

        reg_model.enable_.write(status, 4'h0);
        reg_model.opcode.write(status, 8'h06);
        reg_model.line_width.write(status, 8'h00);
        reg_model.start.write(status, 1'h1);

        #5000;


        // =====================================
        // PAGE PROGRAM - First transaction
        // =====================================

        reg_model.enable_.write(status, 4'hA);
        reg_model.opcode.write(status, 8'h02);
        reg_model.address_length.write(status, 3'h3);
        reg_model.address.write(status, 32'h00001000);
        reg_model.data_length.write(status, 9'd4);
        reg_model.line_width.write(status, 8'h00);
        reg_model.data.write(status, 32'h12345678);
        reg_model.start.write(status, 1'h1);

        #10500;


        // =====================================
        // WIP POLLING - First Page Program
        // =====================================

        do begin

            // Enable DATA_RX
            reg_model.enable_.write(status, 4'h1);

            // Read Status Register 1
            reg_model.opcode.write(status, 8'h05);

            // Read 1 byte
            reg_model.data_length.write(status, 9'd1);

            // Single-line mode
            reg_model.line_width.write(status, 8'h00);

            // Start status read
            reg_model.start.write(status, 1'h1);

             #5000;

            // Read received status byte
            reg_model.data.read(status, rdata);

            wip = rdata[0];

            `uvm_info("QSPI_RAL_SEQ",
                      $sformatf("Flash Status = %02h, WIP = %0b",
                                rdata[7:0], wip),
                      UVM_MEDIUM)

        end while (wip == 1'b1);


        `uvm_info("QSPI_RAL_SEQ",
                  "First Page Program completed. WIP = 0",
                  UVM_MEDIUM)


        // =====================================
        // WREN - Second Page Program
        // =====================================

        reg_model.enable_.write(status, 4'h0);
        reg_model.opcode.write(status, 8'h06);
        reg_model.line_width.write(status, 8'h00);
        reg_model.start.write(status, 1'h1);

        #5000;


        // =====================================
        // PAGE PROGRAM - Second transaction
        // =====================================

        reg_model.enable_.write(status, 4'hA);
        reg_model.opcode.write(status, 8'h02);
        reg_model.address_length.write(status, 3'h3);
        reg_model.address.write(status, 32'h0000FFFF);
        reg_model.data_length.write(status, 9'd4);
        reg_model.line_width.write(status, 8'h00);
        reg_model.data.write(status, 32'hAAAAAAAA);
        reg_model.start.write(status, 1'h1);

        #10500;


        // =====================================
        // WIP POLLING - Second Page Program
        // =====================================

        do begin

            reg_model.enable_.write(status, 4'h1);
            reg_model.opcode.write(status, 8'h05);
            reg_model.data_length.write(status, 9'd1);
            reg_model.line_width.write(status, 8'h00);
            reg_model.start.write(status, 1'h1);

            #5000;

            reg_model.data.read(status, rdata);

            wip = rdata[0];

            `uvm_info("QSPI_RAL_SEQ",
                      $sformatf("Flash Status = %02h, WIP = %0b",
                                rdata[7:0], wip),
                      UVM_MEDIUM)

        end while (wip == 1'b1);


        `uvm_info("QSPI_RAL_SEQ",
                  "Second Page Program completed. WIP = 0",
                  UVM_MEDIUM)


    endtask
*/


class apb_sequence extends uvm_reg_sequence;

    `uvm_object_utils(apb_sequence)

    top_reg_block reg_model;

    function new(string name = "apb_sequence");
        super.new(name);
    endfunction

    task body();

        uvm_status_e status;
        uvm_reg_data_t rdata;

        if (reg_model == null)
            `uvm_fatal("RAL", "Register model handle is NULL")

        // Enable register
        reg_model.enable_.write(status, 4'hD);

        // Opcode - Quad I/O Read
        reg_model.opcode.write(status, 8'hEB);

        // Address length
        reg_model.address_length.write(status, 3'h3);

        // Address
        reg_model.address.write(status, 32'h00001000);

        // Mode
        reg_model.mode.write(status, 8'hFF);

        // Dummy cycles
        reg_model.dummy.write(status, 5'h04);

        // Data length
        reg_model.data_length.write(status, 9'd4);

        // Line width
        reg_model.line_width.write(status, 8'h2A);

        // Start transaction
        reg_model.start.write(status, 1'h1);
      
        #10000;

        // Read status
        reg_model.status.read(status, rdata);

        `uvm_info("QSPI_RAL_SEQ",$sformatf("Status register = %0h", rdata),UVM_MEDIUM)
    endtask
      
endclass
