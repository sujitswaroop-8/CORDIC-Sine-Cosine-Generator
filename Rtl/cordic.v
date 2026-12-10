`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01.12.2026 20:33:34
// Design Name: 
// Module Name: cordic_sincos
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////



module cordic_sincos #(
    parameter ITERATIONS = 12
)(
    input wire clk,
    input wire rst,
    input wire start,

    input wire signed [16:0] angle_in,

    output reg signed [15:0] cos_out,
    output reg signed [15:0] sin_out,

    output reg done
);

    localparam IDLE    = 2'b00;
    localparam COMPUTE = 2'b01;
    localparam DONE    = 2'b10;

    reg [1:0] state;

    reg signed [15:0] x;
    reg signed [15:0] y;
    reg signed [16:0] z;

    reg [3:0] count;

    reg cos_negative;
    reg sin_negative;

    reg signed [16:0] mapped_angle;
    reg cos_sign_next;
    reg sin_sign_next;

  
    always @(*) begin

        mapped_angle = angle_in;

        cos_sign_next = 0;
        sin_sign_next = 0;

      
        if (angle_in > 17'sd23040) begin

            mapped_angle = 17'sd46080 - angle_in;

            cos_sign_next = 1;
            sin_sign_next = 0;

        end

        
        else if (angle_in < -17'sd23040) begin

            mapped_angle = -17'sd46080 - angle_in;

            cos_sign_next = 1;
            sin_sign_next = 0;

        end

    end

  
    function signed [15:0] atan_table;
        input [3:0] index;

        begin
            case(index)
                0:  atan_table = 11520;
                1:  atan_table = 6801;
                2:  atan_table = 3593;
                3:  atan_table = 1824;
                4:  atan_table = 916;
                5:  atan_table = 458;
                6:  atan_table = 229;
                7:  atan_table = 115;
                8:  atan_table = 57;
                9:  atan_table = 29;
                10: atan_table = 14;
                11: atan_table = 7;
                default: atan_table = 0;
            endcase
        end
    endfunction

   
    wire signed [16:0] x_ext = {x[15], x};
    wire signed [16:0] y_ext = {y[15], y};

    wire signed [16:0] z_ext = z;

   
    wire signed [16:0] x_shift = x_ext >>> count;
    wire signed [16:0] y_shift = y_ext >>> count;

    wire signed [15:0] angle_step = atan_table(count);

    wire signed [16:0] angle_step_ext =
                    {angle_step[15], angle_step};

    reg signed [16:0] x_next;
    reg signed [16:0] y_next;
    reg signed [16:0] z_next;

    always @(*) begin

        x_next = x_ext;
        y_next = y_ext;
        z_next = z_ext;

        if (z >= 0) begin

            x_next = x_ext - y_shift;
            y_next = y_ext + x_shift;
            z_next = z_ext - angle_step_ext;

        end

        else begin

            x_next = x_ext + y_shift;
            y_next = y_ext - x_shift;
            z_next = z_ext + angle_step_ext;

        end

    end

  
    always @(posedge clk or posedge rst) begin

        if (rst) begin

            state <= IDLE;

            x <= 0;
            y <= 0;
            z <= 0;

            count <= 0;

            cos_out <= 0;
            sin_out <= 0;

            cos_negative <= 0;
            sin_negative <= 0;

            done <= 0;

        end

        else begin

            done <= 0;

            case(state)

                IDLE: begin

                    if (start) begin

                        x <= 16'sd9947;
                        y <= 0;

                        z <= mapped_angle;

                        cos_negative <= cos_sign_next;
                        sin_negative <= sin_sign_next;

                        count <= 0;

                        state <= COMPUTE;

                    end

                end

                COMPUTE: begin

                    x <= x_next[15:0];
                    y <= y_next[15:0];
                    z <= z_next;

                    if (count == ITERATIONS - 1) begin

                        state <= DONE;

                    end

                    else begin

                        count <= count + 1'b1;

                    end

                end

                DONE: begin

                    cos_out <= cos_negative ? -x : x;
                    sin_out <= sin_negative ? -y : y;

                    done <= 1;

                    state <= IDLE;

                end

                default: begin

                    state <= IDLE;

                end

            endcase

        end

    end

endmodule
