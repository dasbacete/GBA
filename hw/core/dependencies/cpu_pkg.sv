package cpu_pkg;

    /* Parameters */
    parameter int CPU_ADDR_W = 32;
    parameter int CPU_DATA_W = 32;
    parameter int CPU_INSTR_W = 32;
    parameter int CPU_GP_REGS = 16;
    parameter int CPU_FIQ_REGS = 7;
    parameter int CPU_SVC_REGS = 2;
    parameter int CPU_ABT_REGS = 2;
    parameter int CPU_UND_REGS = 2;
    parameter int CPU_REGS_L2 = $clog2(CPU_GP_REGS);

    parameter int CPSR_V_IDX = 28;
    parameter int CPSR_C_IDX = 29;
    parameter int CPSR_Z_IDX = 30;
    parameter int CPSR_N_IDX = 31;

    parameter int CPSR_I_IDX = 7;
    parameter int CPSR_F_IDX = 6;
    parameter int CPSR_T_IDX = 5;

    /* Types */
    typedef struct {
        logic cpu_start;
        logic cpu_end;
        logic cpu_bsy;
        logic isa_mode; // 0 -> arm, 1 -> thumb
    } ctrl_t;

    typedef enum logic[4:0] {
        user = 5'b10000,
        fiq  = 5'b10001,
        irq  = 5'b10010,
        svc  = 5'b10011,
        abt  = 5'b10111,
        und  = 5'b11011,
        sys  = 3'h11111
    } op_mode_t;

    typedef enum logic [3:0] {
        eq = 4'b0000, 
        ne = 4'b0001, 
        cs = 4'b0010, 
        cc = 4'b0011, 
        mi = 4'b0100, 
        pl = 4'b0101, 
        vs = 4'b0110, 
        vc = 4'b0111, 
        hi = 4'b1000, 
        ls = 4'b1001, 
        ge = 4'b1010, 
        lt = 4'b1011, 
        gt = 4'b1100, 
        le = 4'b1101, 
        al = 4'b1110,
        nv = 4'b1111
    } instr_cond_t;

    typedef enum logic [3:0] {
        mov = 4'b1101,
        mvn = 4'b1111
    } instr_opcode_t;

    /* Functions */
    function automatic logic [31:0] ror32 (
        input logic [31:0] x,   // value to rotate
        input logic [4:0]  n    // rotate amount: 0..31
    );  
        logic [31:0] word_lo, word_hi;
        logic [31:0] result;
        
        word_lo = x >> n;
        word_hi = x << (32-n);
        result = word_hi | word_lo;
        return result
  endfunction

endpackage; // cpu_pkg
