package cpu_pkg;

    parameter int CPU_ADDR_W = 32;
    parameter int CPU_DATA_W = 32;
    parameter int CPU_INSTR_W = 32;

    typedef struct {
        logic cpu_start;
        logic cpu_end;
        logic cpu_bsy;
        logic isa_mode; // 0 -> arm, 1 -> thumb
    } ctrl_t;

endpackage; // cpu_pkg
