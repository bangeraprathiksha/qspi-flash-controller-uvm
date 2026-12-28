class ahb_monitor extends uvm_monitor;

    `uvm_component_utils(ahb_monitor)

    virtual ahb_intf vif;

    uvm_analysis_port #(ahb_seq_item)       ap_ahb;
    uvm_analysis_port #(qspi_transaction_t) ap_qspi;

    bit pending_transfer;
    bit wait_state_seen;

    ahb_seq_item pending_tr;
    qspi_transaction_t qspi_tr;

    function new(string name = "ahb_monitor",
                 uvm_component parent = null);
        super.new(name, parent);

        ap_ahb  = new("ap_ahb", this);
        ap_qspi = new("ap_qspi", this);
    endfunction


    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db #(virtual ahb_intf)::get(
                this, "", "vif", vif))
            `uvm_fatal("AHB_MONITOR",
                       "Virtual interface not found")
    endfunction


    task run_phase(uvm_phase phase);

        pending_transfer = 0;
        wait_state_seen  = 0;
        pending_tr       = null;

        forever begin

            @(vif.mon_cb_ahb);

            if (!vif.resetn) begin

                pending_transfer = 0;
                wait_state_seen  = 0;
                pending_tr       = null;

            end

            // Capture a new AHB address phase
            else if (!pending_transfer) begin

                if (vif.mon_cb_ahb.hsel &&
                    vif.mon_cb_ahb.htrans[1] &&
                    vif.mon_cb_ahb.hready) begin

                    pending_tr = ahb_seq_item::type_id::create(
                                    "pending_tr");

                    pending_tr.haddr  = vif.mon_cb_ahb.haddr;
                    pending_tr.htrans = vif.mon_cb_ahb.htrans;
                    pending_tr.hwrite = vif.mon_cb_ahb.hwrite;
                    pending_tr.hsel   = vif.mon_cb_ahb.hsel;

                    pending_transfer = 1;
                    wait_state_seen  = 0;

                    `uvm_info("AHB_MONITOR",
                        $sformatf(
                            "AHB request accepted: ADDR=%h WRITE=%0b",
                            pending_tr.haddr,
                            pending_tr.hwrite),
                        UVM_LOW)


                    // Publish expected XIP configuration for reads
                    if (!pending_tr.hwrite) begin

                        qspi_tr = '0;

                        qspi_tr.is_indirect    = 1'b0;
                        qspi_tr.opcode         = 8'hEB;
                        qspi_tr.address        = pending_tr.haddr;
                        qspi_tr.address_length = 3;
                        qspi_tr.mode           = 8'hFF;
                        qspi_tr.dummy_cycles   = 4;
                        qspi_tr.data_length    = 16;
                        qspi_tr.line_width     = 8'h2A;
                        qspi_tr.enable         = 4'b1101;

                        ap_qspi.write(qspi_tr);

                        `uvm_info("AHB_MONITOR",
                            $sformatf(
                                "XIP request published: ADDR=%h",
                                qspi_tr.address),
                            UVM_LOW)
                    end
                end
            end


            // Wait for AHB data phase completion
            else begin

                if (vif.mon_cb_ahb.hreadyout === 1'b0)
                    wait_state_seen = 1;

                if (wait_state_seen &&
                    vif.mon_cb_ahb.hreadyout === 1'b1 &&
                    vif.mon_cb_ahb.hready === 1'b1) begin

                    pending_tr.hrdata = vif.mon_cb_ahb.hrdata;
                    pending_tr.hresp  = vif.mon_cb_ahb.hresp;

                    `uvm_info("AHB_MONITOR",
                        $sformatf(
                            "AHB response: ADDR=%h HRDATA=%h HRESP=%0b",
                            pending_tr.haddr,
                            pending_tr.hrdata,
                            pending_tr.hresp),
                        UVM_LOW)

                    // Publish completed AHB transaction
                    ap_ahb.write(pending_tr);

                    pending_transfer = 0;
                    wait_state_seen  = 0;
                    pending_tr       = null;

                end
            end

        end
    endtask

endclass
