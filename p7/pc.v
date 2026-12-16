`timescale 1ns / 1ps

module pc(
        input clk,
        input reset,
        input stall,
        input [31:0] in,
        input interrupt, //cross-stage replacement
        input eret, //cross-stage replacement
        input [31:0] eretValue,
        output reg [31:0] out
    );

    always @(posedge clk) begin
        if(reset) begin
            out <= 32'h00003000;
        end
        else begin
            if(interrupt) begin
                out <= 32'h00004180;
            end
            else if(eret) begin
                out <= eretValue;
            end
            else if(!stall) begin
                out <= in;
            end
        end
    end

endmodule
