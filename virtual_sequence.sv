class virtual_sequence extends uvm_sequence;

    `uvm_object_utils(virtual_sequence)
    `uvm_declare_p_sequencer(virtual_sequencer)

    apb_sequence   apb_seq;
    ahb_sequence   ahb_seq;
    ahb_sequence_1 ahb_seq1;
    ahb_sequence_2 ahb_seq2;

    function new(string name = "virtual_sequence");
        super.new(name);
    endfunction

    virtual task body();

        `uvm_info("VSEQ", "Starting QSPI virtual sequence", UVM_MEDIUM)

        apb_seq  = apb_sequence::type_id::create("apb_seq");
        ahb_seq  = ahb_sequence::type_id::create("ahb_seq");
        ahb_seq1 = ahb_sequence_1::type_id::create("ahb_seq1");
        ahb_seq2 = ahb_sequence_2::type_id::create("ahb_seq2");

        // Pass register model
        apb_seq.reg_model = p_sequencer.reg_model;

        // 1. Original base sequence
        ahb_seq.start(p_sequencer.ahb_seqr);

        // 2. Sequence 1: 0x1000 to 0x100C
        ahb_seq1.start(p_sequencer.ahb_seqr);

        // 3. Sequence 2: 0x2000 to 0x200C
        ahb_seq2.start(p_sequencer.ahb_seqr);
      
        //apb_seq.start(p_sequencer.apb_seqr);

        `uvm_info("VSEQ", "QSPI virtual sequence completed", UVM_MEDIUM)

    endtask

endclass
