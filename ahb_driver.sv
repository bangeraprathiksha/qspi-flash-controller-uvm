
class ahb_driver extends uvm_driver #(ahb_seq_item);

  `uvm_component_utils(ahb_driver)

  virtual ahb_intf vif;

  function new(string name = "ahb_driver", uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(virtual ahb_intf)::get(this, "", "vif", vif))
      `uvm_fatal("AHB_DRV", "AHB interface not found")
  endfunction


  task run_phase(uvm_phase phase);

    ahb_seq_item tr;

    // Initialize master signals
    vif.drv_cb_ahb.hsel   <= 1'b0;
    vif.drv_cb_ahb.htrans <= 2'b00;
    vif.drv_cb_ahb.hwrite <= 1'b0;
    vif.drv_cb_ahb.haddr  <= '0;
    vif.drv_cb_ahb.hready <= 1'b1;

    wait (vif.resetn === 1'b1);

    forever begin
      seq_item_port.get_next_item(tr);
      drive_transfer(tr);
      seq_item_port.item_done();
    end

  endtask


  task drive_transfer(ahb_seq_item tr);

    // Address phase
    @(vif.drv_cb_ahb);

    vif.drv_cb_ahb.hsel   <= 1'b1;
    vif.drv_cb_ahb.htrans <= 2'b10; // NONSEQ
    vif.drv_cb_ahb.hwrite <= tr.hwrite;
    vif.drv_cb_ahb.haddr  <= tr.haddr;
    vif.drv_cb_ahb.hready <= 1'b1;

    `uvm_info("AHB_DRV",$sformatf("Driving AHB transfer: ADDR=%h WRITE=%0b",tr.haddr, tr.hwrite), UVM_MEDIUM)


    // Wait until slave inserts a wait state
    do begin
      @(vif.drv_cb_ahb);
    end while (vif.drv_cb_ahb.hreadyout !== 1'b0);


    // Slave is busy: propagate HREADYOUT LOW to HREADY
    vif.drv_cb_ahb.hready <= 1'b0;

    `uvm_info("AHB_DRV","Slave inserted wait state. HREADY=0",UVM_MEDIUM)


    // Wait until slave completes the transfer
    do begin
      @(vif.drv_cb_ahb);
    end while (vif.drv_cb_ahb.hreadyout !== 1'b1);


    // Capture response
    tr.hrdata = vif.drv_cb_ahb.hrdata;
    tr.hresp  = vif.drv_cb_ahb.hresp;

    `uvm_info("AHB_DRV",$sformatf("Read completed: ADDR=%h DATA=%h HRESP=%0b", tr.haddr, tr.hrdata, tr.hresp), UVM_MEDIUM)

    // Complete the transfer and release the bus
    vif.drv_cb_ahb.hsel   <= 1'b0;
    vif.drv_cb_ahb.htrans <= 2'b00; // IDLE
    vif.drv_cb_ahb.hwrite <= 1'b0;
    vif.drv_cb_ahb.haddr  <= '0;
    vif.drv_cb_ahb.hready <= 1'b1;

  endtask

endclass
