`timescale 1ns / 1ps

`include "defines.v"

//for each external device,
//it has to provide 5 ports:
//addr, we, wd, rd, interrupt
module mips(
        input clk,                    // 时钟信号
        input reset,                  // 同步复位信号
        input interrupt,              // 外部中断信号
        output [31:0] macroscopic_pc, // 宏观 PC

        output [31:0] i_inst_addr,    // IM 读取地址（取指 PC）
        input  [31:0] i_inst_rdata,   // IM 读取数据

        output [31:0] m_data_addr,    // DM 读写地址
        input  [31:0] m_data_rdata,   // DM 读取数据
        output [31:0] m_data_wdata,   // DM 待写入数据
        output [3 :0] m_data_byteen,  // DM 字节使能信号

        output [31:0] m_int_addr,     // 中断发生器待写入地址
        output [3 :0] m_int_byteen,   // 中断发生器字节使能信号

        output [31:0] m_inst_addr,    // M 级 PC

        output w_grf_we,              // GRF 写使能信号
        output [4 :0] w_grf_addr,     // GRF 待写入寄存器编号
        output [31:0] w_grf_wdata,    // GRF 待写入数据

        output [31:0] w_inst_addr     // W 级 PC
    );

    wire [5:0] hardware_interrupt;
    wire [5:0] hardware_hit;
    wire dm_hit;

    wire [31:0] cpu_addr;
    wire [31:0] cpu_rd;
    wire [31:0] cpu_wd;
    wire [3:0] cpu_wbyteen;
    wire [(`DME_DEFAULT_SIGNAL_DIGIT - 1) : 0] cpu_DMEop;
    wire cpu_DMloadCommand;
    wire cpu_DMstoreCommand;
    wire [4:0] excCode;
    wire CP0req; //used to ONLY decide the last output wen, since original wen is used to produce this signal

    wire [31:0] dm_rd;
    wire [31:0] timer0out;
    wire [31:0] timer1out;

    assign cpu_rd = dm_hit ? dm_rd :
                    hardware_hit[0] ? timer0out :
                    hardware_hit[1] ? timer1out : 0;

    cpu cpu (
        .clk(clk),
        .reset(reset),
        .hardware_interrupt(hardware_interrupt),
        .macroscopic_pc(macroscopic_pc),

        .i_inst_addr(i_inst_addr),
        .i_inst_rdata(i_inst_rdata),

        .m_data_addr(cpu_addr),
        .m_data_rdata(cpu_rd),
        .m_data_wdata(cpu_wd),
        .m_data_byteen(cpu_wbyteen),
        .m_excCode(excCode),
        .m_DMEop(cpu_DMEop),
        .m_DMloadCommand(cpu_DMloadCommand),
        .m_DMstoreCommand(cpu_DMstoreCommand),
        .m_CP0req(CP0req),

        .m_inst_addr(m_inst_addr),

        .w_grf_we(w_grf_we),
        .w_grf_addr(w_grf_addr),
        .w_grf_wdata(w_grf_wdata),
        
        .w_inst_addr(w_inst_addr)
    );

    bridge bridge(
        .cpu_addr(cpu_addr),
        .cpu_wbyteen(cpu_wbyteen),
        .cpu_DMEop(cpu_DMEop),
        .cpu_DMloadCommand(cpu_DMloadCommand),
        .cpu_DMstoreCommand(cpu_DMstoreCommand),
        .dm_hit(dm_hit),
        .hardware_hit(hardware_hit),
        .excCode(excCode)
    );

    //DM part
    assign m_data_addr = cpu_addr;
    assign dm_rd = m_data_rdata;
    assign m_data_wdata = cpu_wd;
    assign m_data_byteen = (!reset && dm_hit && !CP0req) ? cpu_wbyteen : 0;

    TC timer0(
        .clk(clk),
        .reset(reset), 
        .Addr(cpu_addr[31:2]),
        .WE(!reset && hardware_hit[0] && !CP0req && (|cpu_wbyteen)), //ofc it could be read-only
        .Din(cpu_wd),
        .Dout(timer0out),
        .IRQ(hardware_interrupt[0])
    );

    TC timer1(
        .clk(clk),
        .reset(reset), 
        .Addr(cpu_addr[31:2]),
        .WE(!reset && hardware_hit[1] && !CP0req && (|cpu_wbyteen)),
        .Din(cpu_wd),
        .Dout(timer1out),
        .IRQ(hardware_interrupt[1])
    );

    //interrupter part
    assign m_int_addr = cpu_addr;
    assign m_int_byteen = (!reset && hardware_hit[2] && !CP0req) ? cpu_wbyteen : 0;
    assign hardware_interrupt[2] = interrupt;

    //we have to empty all other interrupt signals since they will operate together
    assign hardware_interrupt[5:3] = 0;

endmodule