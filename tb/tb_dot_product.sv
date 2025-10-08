`timescale 1ns/1ps
module tb_dot_product;

    parameter IN_WIDTH  = 32;
    parameter OUT_WIDTH = 64;
    parameter N = 8;

    logic clk;
    logic rst;
    logic start;
    logic [IN_WIDTH-1:0] a [0:N-1];
    logic [IN_WIDTH-1:0] b [0:N-1];
    logic [OUT_WIDTH-1:0] result;
    logic done;

    // DUT instanciado com portas individuais
    dot_product #(
        .IN_WIDTH(IN_WIDTH),
        .OUT_WIDTH(OUT_WIDTH)
    ) dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .a0(a[0]), .a1(a[1]), .a2(a[2]), .a3(a[3]),
        .a4(a[4]), .a5(a[5]), .a6(a[6]), .a7(a[7]),
        .b0(b[0]), .b1(b[1]), .b2(b[2]), .b3(b[3]),
        .b4(b[4]), .b5(b[5]), .b6(b[6]), .b7(b[7]),
        .result(result),
        .done(done)
    );

    // Clock generator
    initial clk = 0;
    always #1 clk = ~clk;

    // Espera n ciclos de clock
    task wait_cycles(input int n);
        int i;
        begin
            for (i = 0; i < n; i = i+1)
                @(posedge clk);
        end
    endtask

    // Tarefa para rodar cada caso de teste
    task run_test;
        int sw_result;
        int i;
        begin
            // Reset
            rst = 1; start = 0;
            wait_cycles(2);
            rst = 0; wait_cycles(2);

            // Start
            start = 1; @(posedge clk);
            start = 0;

            // Espera resultado
            @(posedge done);

            // Calcula em software para checar
            sw_result = 0;
            for (i = 0; i < N; i++) begin
                sw_result += a[i] * b[i];
            end

            $display("✅ Produto escalar HW=%0d, SW=%0d", result, sw_result);

            wait_cycles(2);
        end
    endtask

    // Testbench principal
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_dot_product);

        // Caso 1
        a[0]=1; a[1]=2; a[2]=3; a[3]=4; a[4]=5; a[5]=6; a[6]=7; a[7]=8;
        b[0]=1; b[1]=1; b[2]=1; b[3]=1; b[4]=1; b[5]=1; b[6]=1; b[7]=1;
        run_test();

        // Caso 2
        a[0]=2; a[1]=4; a[2]=6; a[3]=8; a[4]=10; a[5]=12; a[6]=14; a[7]=16;
        b[0]=1; b[1]=0; b[2]=1; b[3]=0; b[4]=1; b[5]=0; b[6]=1; b[7]=0;
        run_test();

        // Caso 3
        a[0]=3; a[1]=3; a[2]=3; a[3]=3; a[4]=3; a[5]=3; a[6]=3; a[7]=3;
        b[0]=2; b[1]=4; b[2]=6; b[3]=8; b[4]=10; b[5]=12; b[6]=14; b[7]=16;
        run_test();

        // Caso 4
        a[0]=8; a[1]=7; a[2]=6; a[3]=5; a[4]=4; a[5]=3; a[6]=2; a[7]=1;
        b[0]=1; b[1]=2; b[2]=3; b[3]=4; b[4]=5; b[5]=6; b[6]=7; b[7]=8;
        run_test();

        // Caso 5
        a[0]=10; a[1]=20; a[2]=30; a[3]=40; a[4]=50; a[5]=60; a[6]=70; a[7]=80;
        b[0]=8;  b[1]=7;  b[2]=6;  b[3]=5;  b[4]=4;  b[5]=3;  b[6]=2;  b[7]=1;
        run_test();

        $finish;
    end

endmodule

