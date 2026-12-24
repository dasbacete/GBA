package cpu_pkg;

    /* Parameters */
    parameter int CPU_ADDR_W = 32;
    parameter int CPU_DATA_W = 32;
    parameter int CPU_INSTR_W = 32;
    parameter int CPU_GP_REGS = 16;
    parameter int CPU_FIQ_REGS = 7;
    parameter int CPU_SVC_REGS = 2;
    parameter int CPU_IRQ_REGS = 2;
    parameter int CPU_ABT_REGS = 2;
    parameter int CPU_UND_REGS = 2;
    parameter int CPU_REGS_L2 = $clog2(CPU_GP_REGS);
    parameter int CPU_ROT_W = 5;

    parameter int CPU_PC_IDX = 15;

    parameter int CPSR_V_IDX = 28;
    parameter int CPSR_C_IDX = 29;
    parameter int CPSR_Z_IDX = 30;
    parameter int CPSR_N_IDX = 31;

    parameter int CPSR_I_IDX = 7;
    parameter int CPSR_F_IDX = 6;
    parameter int CPSR_T_IDX = 5;

    parameter int INSTR_COND_TOP_IDX    = 31;
    parameter int INSTR_COND_BOT_IDX    = 28;
    parameter int INSTR_I_IDX           = 25;
    parameter int INSTR_OPC_TOP_IDX     = 24;
    parameter int INSTR_OPC_BOT_IDX     = 21;
    parameter int INSTR_S_IDX           = 20;
    parameter int INSTR_RN_TOP_IDX      = 19;
    parameter int INSTR_RN_BOT_IDX      = 16;
    parameter int INSTR_RD_TOP_IDX      = 15;
    parameter int INSTR_RD_BOT_IDX      = 12;
    parameter int INSTR_RM_TOP_IDX      = 4;
    parameter int INSTR_RM_BOT_IDX      = 0;
    parameter int INSTR_IMM_TOP_IDX     = 7;
    parameter int INSTR_IMM_BOT_IDX     = 0;
    parameter int INSTR_ROT_IMM_TOP_IDX = 11;
    parameter int INSTR_ROT_IMM_BOT_IDX = 8;
    parameter int INSTR_RS_TOP_IDX      = 11;
    parameter int INSTR_RS_BOT_IDX      = 8;
    parameter int INSTR_SHIFT_T_TOP_IDX = 6;
    parameter int INSTR_SHIFT_T_BOT_IDX = 5;
    parameter int INSTR_I_SH_IDX        = 4;

    /* Types */
    typedef enum logic[1:0] {
        lsl = 2'b00,
        lsr = 2'b01,
        asr = 2'b10,
        ror = 2'b11
    } shift_type_t;

    typedef enum logic[4:0] {
        user = 5'b10000,
        fiq  = 5'b10001,
        irq  = 5'b10010,
        svc  = 5'b10011,
        abt  = 5'b10111,
        und  = 5'b11011,
        sys  = 5'b11111
    } op_mode_t;

    typedef enum logic [3:0] {
        AND = 4'h0,
        EOR = 4'h1, 
        SUB = 4'h2,
        RSB = 4'h3,
        ADD = 4'h4,
        ADC = 4'h5,
        SBC = 4'h6,
        RSC = 4'h7,
        TST = 4'h8,
        TEC = 4'h9,
        CMP = 4'hA,
        CNM = 4'hB,
        ORR = 4'hC,
        MOV = 4'hD,
        BIC = 4'hE,
        MVN = 4'hF
    } instr_opcode_t;

    /* Functions */

endpackage // cpu_pkg
