/*class ahb_monitor extends uvm_monitor;

    `uvm_component_utils(ahb_monitor)

    virtual ahb_intf vif;

    uvm_analysis_port #(ahb_seq_item) ap_ahb;

    function new(string name = "ahb_monitor",uvm_component parent = null);
        super.new(name, parent);
      	ap_ahb = new("ap_ahb", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual ahb_intf)::get(this, "", "vif", vif))
            `uvm_fatal("AHB_MONITOR","AHB virtual interface not found")
    endfunction

    task run_phase(uvm_phase phase);
        ahb_seq_item tr;
        forever begin
            @(posedge vif.hclk);
          	if (vif.hsel && vif.htrans[1] && vif.hready) begin
                	tr = ahb_seq_item::type_id::create("tr", this);
                	tr.haddr  = vif.haddr;
                	tr.htrans = vif.htrans;
                	tr.hwrite = vif.hwrite;
                	tr.hrdata = vif.hrdata;
                	tr.hresp  = vif.hresp;
                	`uvm_info("AHB_MONITOR",$sformatf("ADDR=%0h TRANS=%0b WRITE=%0b ", tr.haddr,tr.htrans,tr.hwrite),UVM_MEDIUM)
                	ap_ahb.write(tr);
            	end
        end
    endtask

endclass
*/


class ahb_monitor extends uvm_monitor;

    `uvm_component_utils(ahb_monitor)

    virtual ahb_intf vif;

    uvm_analysis_port #(ahb_seq_item)       ap_ahb;
    uvm_analysis_port #(qspi_transaction_t) ap_qspi;

    function new(string name = "ahb_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap_ahb  = new("ap_ahb", this);
        ap_qspi = new("ap_qspi", this);
    endfunction


    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db #(virtual ahb_intf)::get(this, "", "vif", vif))
            `uvm_fatal("AHB_MONITOR", "AHB virtual interface not found")
    endfunction


    task run_phase(uvm_phase phase);

        ahb_seq_item tr;
        qspi_transaction_t qspi_tr;

        forever begin

            @(posedge vif.hclk);

            // Check for an accepted AHB transfer
            if (vif.hsel && vif.htrans[1] && vif.hready) begin

                tr = ahb_seq_item::type_id::create("tr", this);

                tr.haddr  = vif.haddr;
                tr.htrans = vif.htrans;
                tr.hwrite = vif.hwrite;
                tr.hrdata = vif.hrdata;
                tr.hresp  = vif.hresp;

                `uvm_info("AHB_MONITOR",
                    $sformatf("ADDR=%0h TRANS=%0b WRITE=%0b",
                    tr.haddr, tr.htrans, tr.hwrite),
                    UVM_MEDIUM)

                // Publish normal AHB transaction
                ap_ahb.write(tr);


                // Generate expected QSPI transaction only for reads
                if (!vif.hwrite) begin

                    qspi_tr.is_indirect    = 1'b0;

                    // XIP command configuration
                    qspi_tr.opcode         = 8'hEB;
                    qspi_tr.address        = vif.haddr;
                    qspi_tr.address_length = 3'd3;
                    qspi_tr.mode           = 8'hFF;
                    qspi_tr.dummy_cycles   = 5'd4;

                    // Assuming one 32-bit word is fetched
                    qspi_tr.data_length    = 9'd4;

                    // Fill these from your actual XIP RTL configuration
                    qspi_tr.line_width     = 8'h00;
                    qspi_tr.enable         = 4'b0000;

                    `uvm_info("AHB_MONITOR",
                        $sformatf("XIP REQUEST: OPCODE=%02h ADDRESS=%08h ADDR_LEN=%0d MODE=%02h DUMMY=%0d DATA_LEN=%0d",
                        qspi_tr.opcode,
                        qspi_tr.address,
                        qspi_tr.address_length,
                        qspi_tr.mode,
                        qspi_tr.dummy_cycles,
                        qspi_tr.data_length),
                        UVM_MEDIUM)

                    // Publish expected XIP request
                    ap_qspi.write(qspi_tr);

                end

            end

        end

    endtask

endclass

