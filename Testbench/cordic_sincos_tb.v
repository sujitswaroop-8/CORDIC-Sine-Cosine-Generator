
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01.12.2026 20:37:24
// Design Name: 
// Module Name: cordic_sincos_tb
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






`timescale 1ns/1ps

module tb_cordic_sincos;

    parameter ITERATIONS = 8;

    reg clk;
    reg rst;
    reg start;

   

    reg signed [16:0] actual_angle;
    reg signed [16:0] angle_in;

    

    real rad;
    real ref_cos;
    real ref_sin;

   

    real actual_cos;
    real actual_sin;

    
    real cos_error;
    real sin_error;

    real max_cos_error;
    real max_sin_error;
    real worst_error;

    integer angle_of_max_cos_error;
    integer angle_of_max_sin_error;
    integer worst_error_angle;

    reg [8*10-1:0] worst_output;

    

    wire signed [15:0] cos_out;
    wire signed [15:0] sin_out;
    wire done;

    

    integer angle;
    integer cycles;
    integer failed_cases;
    integer total_angles;

   

    cordic_sincos #(
        .ITERATIONS(ITERATIONS)
    ) dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .angle_in(angle_in),
        .cos_out(cos_out),
        .sin_out(sin_out),
        .done(done)
    );

    
   

    always #5 clk = ~clk;

    

    initial begin

        clk = 0;
        rst = 1;
        start = 0;

        actual_angle = 0;
        angle_in = 0;

        rad = 0.0;

        ref_cos = 0.0;
        ref_sin = 0.0;

        actual_cos = 0.0;
        actual_sin = 0.0;

        cos_error = 0.0;
        sin_error = 0.0;

        max_cos_error = 0.0;
        max_sin_error = 0.0;
        worst_error = 0.0;

        angle_of_max_cos_error = 0;
        angle_of_max_sin_error = 0;
        worst_error_angle = 0;

        worst_output = "NONE";

        failed_cases = 0;
        total_angles = 0;

        #20;
        rst = 0;

       

        for (angle = -180; angle <= 180; angle = angle + 1) begin

            

            actual_angle = angle;

            

            angle_in = angle * 256;


            rad = angle * 3.141592653589793 / 180.0;

            ref_cos = $cos(rad);
            ref_sin = $sin(rad);
            if (angle == -180 || angle == 0 || angle == 180)
    ref_sin = 0.0;

          

            @(negedge clk);
            start = 1;

            @(negedge clk);
            start = 0;

            

            cycles = 0;

            while ((done !== 1'b1) && (cycles < ITERATIONS + 5)) begin
                @(posedge clk);
                #1;
                cycles = cycles + 1;
            end


            if (done === 1'b1) begin

                total_angles = total_angles + 1;

                
                actual_cos = $itor($signed(cos_out)) / 16384.0;
                actual_sin = $itor($signed(sin_out)) / 16384.0;

                
                cos_error = ref_cos - actual_cos;

                if (cos_error < 0.0)
                    cos_error = -cos_error;

                
                sin_error = ref_sin - actual_sin;

                if (sin_error < 0.0)
                    sin_error = -sin_error;

               

                if (cos_error > max_cos_error) begin

                    max_cos_error = cos_error;
                    angle_of_max_cos_error = angle;

                end

               

                if (sin_error > max_sin_error) begin

                    max_sin_error = sin_error;
                    angle_of_max_sin_error = angle;

                end

                

                if (cos_error > worst_error) begin

                    worst_error = cos_error;
                    worst_error_angle = angle;
                    worst_output = "COSINE";

                end

                if (sin_error > worst_error) begin

                    worst_error = sin_error;
                    worst_error_angle = angle;
                    worst_output = "SINE";

                end

              

                $display(
                "Angle=%0d | Internal=%0d | Ref Cos=%f | Ref Sin=%f | Actual Cos=%f | Actual Sin=%f | Cos Out(Q14)=%0d | Sin Out(Q14)=%0d | Cos Error=%e | Sin Error=%e",
                actual_angle,
                angle_in,
                ref_cos,
                ref_sin,
                actual_cos,
                actual_sin,
                $signed(cos_out),
                $signed(sin_out),
                cos_error,
                sin_error
                );

            end

            else begin

                failed_cases = failed_cases + 1;

                $display("TIMEOUT at angle = %0d", actual_angle);

            end

           
            @(negedge clk);

        end

       

       
        $display("         CORDIC FINAL SUMMARY           ");
        
        $display("Total angles tested = %0d", total_angles);
        $display("Iterations = %0d", ITERATIONS);

      

        $display("Maximum cosine error = %e", max_cos_error);
        $display("Angle of maximum cosine error = %0d degrees",
                 angle_of_max_cos_error);

        $display("Maximum sine error = %e", max_sin_error);
        $display("Angle of maximum sine error = %0d degrees",
                 angle_of_max_sin_error);

       

        $display("Worst overall error = %e", worst_error);
        $display("Worst overall error angle = %0d degrees",
                 worst_error_angle);
        $display("Worst error output = %0s", worst_output);

       

        $display("Clocks per result = %0d", ITERATIONS + 2);
        $display("Failed cases = %0d", failed_cases);

       

        if (ITERATIONS == 12) begin

            if ((worst_error <= 0.002) && (failed_cases == 0)) begin

                $display("12 ITERATION ACCEPTANCE TEST: PASS");

            end

            else begin

                $display("12 ITERATION ACCEPTANCE TEST: FAIL");

            end

        end

      

        else if (ITERATIONS == 8) begin

            $display("8 ITERATION ERROR REPORT COMPLETED");

        end

       

        $finish;

    end

endmodule

