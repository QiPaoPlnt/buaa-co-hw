`timescale 1ns / 1ps

`include "defines.v"

module alu #(
        parameter SIGNAL_DIGIT = `ALU_DEFAULT_SIGNAL_DIGIT
    )(
        input [31:0] num1,
        input [31:0] num2,
        //CHANGE: if we have to add the 3rd number, just add it and fix corresponding operations, and that's enough
        //likely, if we have to add other outputs, do the same thing and it is enough as well
        input [(SIGNAL_DIGIT - 1) : 0] op,
        output reg [31:0] out,
        output reg [4:0] excCode
    );

    reg [32:0] signalCheckTemp;

    always @(*) begin
        excCode = 0;
        case(op)
            `ALU_ADD: begin
                signalCheckTemp = {num1[31], num1} + {num2[31], num2};
                if(signalCheckTemp[32] != signalCheckTemp[31]) begin
                    excCode = `EXC_Ov;
                    out = 0;
                end
                else begin
                    out = num1 + num2;
                end
            end
            `ALU_SUB: begin
                signalCheckTemp = {num1[31], num1} - {num2[31], num2};
                if(signalCheckTemp[32] != signalCheckTemp[31]) begin
                    excCode = `EXC_Ov;
                    out = 0;
                end
                else begin
                    out = num1 - num2;
                end
            end
            `ALU_AND: begin
                out = num1 & num2;
            end
            `ALU_OR: begin
                out = num1 | num2;
            end
            `ALU_SLT: begin
                out = ($signed(num1)) < ($signed(num2));
            end
            `ALU_SLTU: begin
                out = num1 < num2;
            end
            `ALU_PASS1: begin
                out = num1;
            end
            `ALU_PASS2: begin
                out = num2;
            end
            `ALU_ADDL: begin //add for load, branched for different exceptions
                signalCheckTemp = {num1[31], num1} + {num2[31], num2};
                if(signalCheckTemp[32] != signalCheckTemp[31]) begin
                    excCode = `EXC_AdEL;
                    out = 0;
                end
                else begin
                    out = num1 + num2;
                end
            end
            `ALU_ADDS: begin //add for store, branched for different exceptions
                signalCheckTemp = {num1[31], num1} + {num2[31], num2};
                if(signalCheckTemp[32] != signalCheckTemp[31]) begin
                    excCode = `EXC_AdES;
                    out = 0;
                end
                else begin
                    out = num1 + num2;
                end
            end
            default: begin
                out = 0;
            end
        endcase
    end

endmodule
