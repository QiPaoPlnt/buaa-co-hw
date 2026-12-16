`timescale 1ns / 1ps

`include "defines.v"

`define SR mem[12]
`define Cause mem[13]
`define EPC mem[14]

`define SR_mask mask[12]
`define Cause_mask mask[13]
`define EPC_mask mask[14]

//Interruption Mask
`define IM `SR[15:10]
//Exception Level
`define EXL `SR[1]
//Interrupt Enable
`define IE `SR[0]
//Branch Delay
`define BD `Cause[31]
//Interrupt Pending
`define IP `Cause[15:10]
//Exception Code
`define ExcCode `Cause[6:2]

module cp0 (
        input clk,
        input reset,

        //manual operator
        input wen,
        input [4:0] addr,
        input [31:0] wd,
        output [31:0] rd,

        //auto operator
        input [31:0] vpc, //current pc
        input branch,
        input [4:0] excCode,
        input [5:0] hw,
        input exlClr,
        output [31:0] epc,
        output req
    );

    //mask declaration
    localparam [31:0] SR_mask_param = {{16{1'b0}}, {6{1'b1}}, {8{1'b0}}, {2{1'b1}}};
    localparam [31:0] Cause_mask_param = {{1'b1}, {15{1'b0}}, {6{1'b1}}, {3{1'b0}}, {5{1'b1}}, {2{1'b0}}};
    localparam [31:0] EPC_mask_param = {32{1'b1}};

    wire [31:0] mask[12:14];
    
    assign `SR_mask = SR_mask_param;
    assign `Cause_mask = Cause_mask_param;
    assign `EPC_mask = EPC_mask_param;

    reg [31:0] mem[12:14];

    assign rd = mem[addr];

    assign epc = `EPC;

    //interrupt > exception, so ignore exception codes
    wire interrupt = (|(`IM & hw)) && `IE && !`EXL;

    //the class requires that we should not enter the exception while in exception handlers, so we have to check EXL
    wire exception = excCode != 5'd0 && !`EXL;

    assign req = interrupt || exception;

    always @(posedge clk) begin
        if(reset) begin
            `SR <= 0;
            `Cause <= 0;
            `EPC <= 0;
        end
        else begin
            //manual
            if(!req && wen) begin //could have exception at mtc0, we should not operate it since mtc0 will be executed later
                mem[addr] <= wd & mask[addr];
            end
            //auto
            `IP <= hw;
            if(exlClr) begin
                `EXL <= 1'b0;
            end
            if(req) begin
                `EXL <= 1'b1;
                `BD <= branch;
                `EPC <= branch ? vpc - 4 : vpc;
                if(interrupt) begin
                    `ExcCode <= 0; //force to be interrupted
                end
                else if(exception) begin
                    `ExcCode <= excCode;
                end
            end
        end
    end


endmodule