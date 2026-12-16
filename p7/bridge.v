`timescale 1ns / 1ps

`include "defines.v"

module bridge (
        input [31:0] cpu_addr,
        input [3:0] cpu_wbyteen,
        input [(`DME_DEFAULT_SIGNAL_DIGIT - 1) : 0] cpu_DMEop,
        input cpu_DMloadCommand,
        input cpu_DMstoreCommand,

        output reg dm_hit,
        output reg [5:0] hardware_hit,

        output reg [4:0] excCode
    );

    always @(*) begin
        excCode = 0;
        dm_hit = 0;
        hardware_hit = 0;
        if(cpu_addr >= 32'h00000000 && cpu_addr <= 32'h00002fff) begin
            dm_hit = 1'b1;
        end
        else if(cpu_addr >= 32'h00007f00 && cpu_addr <= 32'h00007f0b) begin
            if(cpu_DMstoreCommand && (cpu_wbyteen != 4'b1111 || cpu_addr == 32'h00007f08)) begin //sh/sb or try to write in reg COUNT
                excCode = `EXC_AdES;
            end
            else if(cpu_DMloadCommand && (cpu_DMEop == `DME_SIGN_BYTE || cpu_DMEop == `DME_SIGN_HALF || cpu_DMEop == `DME_ZERO_BYTE || cpu_DMEop == `DME_ZERO_HALF)) begin
                excCode = `EXC_AdEL;
            end
            else begin
                hardware_hit[0] = 1'b1;
            end
        end
        else if(cpu_addr >= 32'h00007f10 && cpu_addr <= 32'h00007f1b) begin
            if(cpu_DMstoreCommand && (cpu_wbyteen != 4'b1111 || cpu_addr == 32'h00007f18)) begin //sh/sb or try to write in reg COUNT
                excCode = `EXC_AdES;
            end
            else if(cpu_DMloadCommand && (cpu_DMEop == `DME_SIGN_BYTE || cpu_DMEop == `DME_SIGN_HALF || cpu_DMEop == `DME_ZERO_BYTE || cpu_DMEop == `DME_ZERO_HALF)) begin
                excCode = `EXC_AdEL;
            end
            else begin
                hardware_hit[1] = 1'b1;
            end
        end
        else if(cpu_addr >= 32'h00007f20 && cpu_addr <= 32'h00007f23) begin
            hardware_hit[2] = 1'b1;
        end
        else begin
            if(cpu_DMloadCommand) begin
                excCode = `EXC_AdEL;
            end
            else if(cpu_DMstoreCommand) begin
                excCode = `EXC_AdES;
            end
        end
    end

endmodule