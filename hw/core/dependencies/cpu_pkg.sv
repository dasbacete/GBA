package cpu_pkg;

    parameter int CPU_ADDR_W = 32;
    parameter int CPU_DATA_W = 32;
    parameter int CPU_INSTR_W = 32;
    parameter int CPU_GP_REGS = 16;
    parameter int CPU_FIQ_REGS = 7;
    parameter int CPU_SVC_REGS = 2;
    parameter int CPU_ABT_REGS = 2;
    parameter int CPU_UND_REGS = 2;
    parameter int CPU_REGS_L2 = $clog2(CPU_GP_REGS);

    typedef struct {
        logic cpu_start;
        logic cpu_end;
        logic cpu_bsy;
        logic isa_mode; // 0 -> arm, 1 -> thumb
    } ctrl_t;

    typedef enum logic[2:0] {
        user = 3'h0,
        fiq  = 3'h1,
        irq  = 3'h2,
        svc  = 3'h3,
        abt  = 3'h4,
        sys  = 3'h5,
        und  = 3'h6
    } op_mode_t;

endpackage; // cpu_pkg
