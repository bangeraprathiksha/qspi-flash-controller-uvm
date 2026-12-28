class qspi_flash_model extends uvm_component;

    `uvm_component_utils(qspi_flash_model)

    // Analysis port for read data
    uvm_analysis_port #(bit [31:0]) ap_read_data;

    // Receive QSPI transaction from APB/AHB monitors
    uvm_analysis_imp #(qspi_transaction_t, qspi_flash_model) ap_qspi;

    virtual qspi_intf vif;

    bit [7:0]  opcode;
    bit [31:0] read_data;

    // Latest received transaction
    qspi_transaction_t current_tr;
    bit transaction_received;

    // Write Enable Latch and Write In Progress
    bit wel;
    bit wip;

    // Page Program captured values
    bit [23:0] pp_address;
    bit [31:0] pp_data;


    function new(string name = "qspi_flash_model",
                 uvm_component parent = null);

        super.new(name, parent);

        ap_read_data = new("ap_read_data", this);
        ap_qspi      = new("ap_qspi", this);

        transaction_received = 0;

    endfunction


    // Receive transaction from monitors
    function void write(qspi_transaction_t tr);

        current_tr = tr;
        transaction_received = 1'b1;

        `uvm_info("QSPI_FLASH",
            $sformatf(
            "Transaction received: INDIRECT=%0b OPCODE=%02h ADDRESS=%08h DATA_LENGTH=%0d",
            tr.is_indirect,
            tr.opcode,
            tr.address,
            tr.data_length),
            UVM_MEDIUM)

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
        int total_bytes;
        int total_nibbles;
        int nibble_count;

        wel = 1'b0;
        wip = 1'b0;

        vif.flash_oe = 1'b0;
        vif.flash_io = 4'b0000;

        forever begin

            opcode = 8'h00;

            // Wait for chip select
            wait (vif.csn === 1'b0);

            `uvm_info("QSPI_FLASH",
                "CSn LOW",
                UVM_MEDIUM)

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

                            pp_address = {
                                pp_address[22:0], vif.io_0
                            };

                        end

                        // Data phase: 32 bits
                        if (transaction_complete) begin

                            for (int i = 0; i < 32; i++) begin

                                @(posedge vif.sclk);

                                if (vif.csn !== 1'b0) begin
                                    transaction_complete = 1'b0;
                                    break;
                                end

                                pp_data = {
                                    pp_data[30:0], vif.io_0
                                };

                            end

                        end

                        if (transaction_complete) begin

                            `uvm_info("QSPI_FLASH",
                                $sformatf(
                                "PAGE PROGRAM: ADDRESS=%08h DATA=%08h",
                                pp_address, pp_data),
                                UVM_MEDIUM)

                            wel = 1'b0;
                            wip = 1'b1;

                            fork
                                begin
                                    #5000;
                                    wip = 1'b0;

                                    `uvm_info("QSPI_FLASH",
                                        "FLASH PROGRAM COMPLETE, WIP=0",
                                        UVM_MEDIUM)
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

                    `uvm_info("QSPI_FLASH",
                        "Quad I/O Read command detected",
                        UVM_MEDIUM)

                    // Make sure transaction information is available
                    if (!transaction_received) begin

                        `uvm_error("QSPI_FLASH",
                            "No QSPI transaction received from monitor")

                    end
                    else begin

                        // Determine number of bytes
                        if (current_tr.is_indirect) begin

                            total_bytes = current_tr.data_length;

                            `uvm_info("QSPI_FLASH",
                                $sformatf(
                                "INDIRECT QUAD READ: DATA_LENGTH=%0d",
                                total_bytes),
                                UVM_MEDIUM)

                        end
                        else begin

                            total_bytes = current_tr.data_length;

                            `uvm_info("QSPI_FLASH",
                                $sformatf(
                                "XIP QUAD READ: DATA_LENGTH=%0d",
                                total_bytes),
                                UVM_MEDIUM)

                        end

                        // Address phase: 24 bits, 4 lanes
                        repeat (6)
                            @(posedge vif.sclk);

                        // Mode phase: 8 bits, 4 lanes
                        repeat (2)
                            @(posedge vif.sclk);

                        // Dummy cycles
                        repeat (4)
                            @(posedge vif.sclk);

                        if (vif.csn === 1'b0 &&
                            total_bytes > 0) begin

                            vif.flash_oe = 1'b1;

                            nibble_count = 0;
                            total_nibbles = total_bytes * 2;

                            read_data = $urandom;

                            `uvm_info("QSPI_FLASH",
                                $sformatf(
                                "Read data word = %08h",
                                read_data),
                                UVM_MEDIUM)

                            ap_read_data.write(read_data);

                            while (nibble_count < total_nibbles &&
                                   vif.csn === 1'b0) begin

                                // Drive one quad nibble
                                vif.flash_io =
                                    read_data[31-(nibble_count % 8)*4 -: 4];

                                @(posedge vif.sclk);

                                if (vif.csn !== 1'b0)
                                    break;

                                nibble_count++;

                                // Generate next word after 8 nibbles
                                if ((nibble_count % 8) == 0 &&
                                    nibble_count < total_nibbles) begin

                                    read_data = $urandom;

                                    `uvm_info("QSPI_FLASH",
                                        $sformatf(
                                        "Next read data word = %08h",
                                        read_data),
                                        UVM_MEDIUM)

                                    ap_read_data.write(read_data);

                                end

                                @(negedge vif.sclk);

                                if (vif.csn !== 1'b0)
                                    break;

                            end

                            vif.flash_oe = 1'b0;
                            vif.flash_io = 4'b0000;

                        end
                        else begin

                            `uvm_error("QSPI_FLASH",
                                $sformatf(
                                "Invalid read length or CSn: LENGTH=%0d CSn=%0b",
                                total_bytes, vif.csn))

                        end

                    end

                end


                // =====================================
                // READ STATUS REGISTER-1 (0x05)
                // =====================================

                8'h05: begin

                    `uvm_info("QSPI_FLASH",
                        "Read Status Register command detected",
                        UVM_MEDIUM)

                    read_data = {6'b0, wel, wip};

                    `uvm_info("QSPI_FLASH",
                        $sformatf("FLASH STATUS = 0x%02h",
                                  read_data[7:0]),
                        UVM_MEDIUM)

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
