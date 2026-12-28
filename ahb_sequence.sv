class ahb_sequence extends uvm_sequence #(ahb_seq_item);

  `uvm_object_utils(ahb_sequence)

  function new(string name = "ahb_sequence");
    super.new(name);
  endfunction

  task body();
    ahb_seq_item req;

    req = ahb_seq_item::type_id::create("req");

    start_item(req);

    if (!req.randomize() with {
      htrans == 2'b10;
      hwrite == 1'b0;
      haddr  == 32'h00001000;
    })
      `uvm_error("AHB_SEQ", "Randomization failed")

    finish_item(req);
  endtask

endclass

class ahb_sequence_1 extends ahb_sequence;

  `uvm_object_utils(ahb_sequence_1)

  function new(string name = "ahb_sequence_1");
    super.new(name);
  endfunction

  task body();
    ahb_seq_item req;

    for (int i = 0; i < 4; i++) begin
      req = ahb_seq_item::type_id::create($sformatf("req_%0d", i));

      start_item(req);

      if (!req.randomize() with {
        htrans == 2'b10;
        hwrite == 1'b0;
        haddr == (32'h00001000 + (i * 4));
      })
        `uvm_error("AHB_SEQ1", "Randomization failed")

      finish_item(req);
      #5000;
    end
  endtask

endclass

class ahb_sequence_2 extends ahb_sequence;

  `uvm_object_utils(ahb_sequence_2)

  function new(string name = "ahb_sequence_2");
    super.new(name);
  endfunction

  task body();
    ahb_seq_item req;

    for (int i = 0; i < 4; i++) begin
      req = ahb_seq_item::type_id::create($sformatf("req_%0d", i));

      start_item(req);

      if (!req.randomize() with {
        htrans == 2'b10;
        hwrite == 1'b0;
        haddr == (32'h00002000 + (i * 4));
      })
        `uvm_error("AHB_SEQ2", "Randomization failed")

      finish_item(req);
      #5000;
    end
  endtask

endclass
