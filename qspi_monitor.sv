class qspi_monitor extends uvm_monitor;

  `uvm_component_utils(qspi_monitor)

  virtual qspi_intf vif;
  uvm_analysis_port #(qspi_seq_item) ap_qspi;

  function new(string name = "qspi_monitor",uvm_component parent);
        super.new(name, parent);
        ap_qspi = new("ap_qspi", this);
  endfunction

  function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual qspi_intf)::get(this, "", "vif", vif))
            `uvm_fatal("QSPI_MONITOR","QSPI virtual interface not found")
  endfunction

  task run_phase(uvm_phase phase);

    qspi_seq_item tr_sclk;
    qspi_seq_item tr_csn;

    fork

        // Process 1: Capture signals on SCLK
        begin
            forever begin
                @(posedge vif.sclk);

                tr_sclk = qspi_seq_item::type_id::create("tr_sclk", this);

                tr_sclk.sclk = vif.sclk;
                tr_sclk.cpol = vif.cpol;
                tr_sclk.cpha = vif.cpha;
                tr_sclk.csn  = vif.csn;
                tr_sclk.io_0 = vif.io_0;
                tr_sclk.io_1 = vif.io_1;
                tr_sclk.io_2 = vif.io_2;
                tr_sclk.io_3 = vif.io_3;
		`uvm_info("QSPI_MONITOR",$sformatf("SCLK=%0b CPOL=%0b CPHA=%0b CSN=%0b IO[3:0]=%b%b%b%b",tr_sclk.sclk, tr_sclk.cpol, tr_sclk.cpha, tr_sclk.csn,tr_sclk.io_3, tr_sclk.io_2, tr_sclk.io_1, tr_sclk.io_0),UVM_LOW)
                ap_qspi.write(tr_sclk);
            end
        end

        // Process 2: Capture CSn rising edge
        begin
            forever begin
                @(posedge vif.csn);

                tr_csn = qspi_seq_item::type_id::create("tr_csn", this);

                tr_csn.sclk = vif.sclk;
                tr_csn.cpol = vif.cpol;
                tr_csn.cpha = vif.cpha;
                tr_csn.csn  = vif.csn;
                tr_csn.io_0 = vif.io_0;
                tr_csn.io_1 = vif.io_1;
                tr_csn.io_2 = vif.io_2;
                tr_csn.io_3 = vif.io_3;

                `uvm_info("QSPI_MONITOR", "CSn HIGH sample published", UVM_LOW)
		`uvm_info("QSPI_MONITOR",$sformatf("SCLK=%0b CPOL=%0b CPHA=%0b CSN=%0b IO[3:0]=%b%b%b%b",tr_csn.sclk, tr_csn.cpol, tr_csn.cpha, tr_csn.csn,tr_csn.io_3, tr_csn.io_2, tr_csn.io_1, tr_csn.io_0),UVM_LOW)
                ap_qspi.write(tr_csn);
            end
        end

    join

  endtask

endclass
