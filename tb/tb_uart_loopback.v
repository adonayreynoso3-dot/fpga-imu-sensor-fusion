`timescale 1ns/1ps

module tb_uart_loopback;
    reg clk = 1'b0;
    always #10 clk = ~clk; // 50 MHz
    reg rst = 1'b1;
    reg tx_start = 1'b0;
    reg [7:0] tx_data = 0;
    wire serial_line;
    wire tx_busy;
    wire [7:0] rx_data;
    wire rx_valid;
    wire framing_error;
    integer errors = 0;

    uart_tx #(.CLOCK_HZ(50000000), .BAUD(115200)) tx_dut (
        .clk(clk), .rst(rst), .start(tx_start), .data_in(tx_data),
        .tx(serial_line), .busy(tx_busy)
    );
    uart_rx #(.CLOCK_HZ(50000000), .BAUD(115200)) rx_dut (
        .clk(clk), .rst(rst), .rx(serial_line), .data_out(rx_data),
        .data_valid(rx_valid), .framing_error(framing_error)
    );

    task send_and_expect;
        input [7:0] value;
        begin
            wait (tx_busy == 1'b0);
            @(negedge clk);
            tx_data = value;
            tx_start = 1'b1;
            @(negedge clk);
            tx_start = 1'b0;
            wait (rx_valid == 1'b1);
            #1;
            if (rx_data !== value) begin
                $display("ERROR UART: enviado=%h recibido=%h", value, rx_data);
                errors = errors + 1;
            end else begin
                $display("OK UART: %h", rx_data);
            end
            wait (tx_busy == 1'b0);
            repeat (5) @(negedge clk);
        end
    endtask

    initial begin
        repeat (5) @(negedge clk);
        rst = 1'b0;
        repeat (5) @(negedge clk);
        send_and_expect(8'h00);
        send_and_expect(8'hA5);
        send_and_expect(8'h5A);
        send_and_expect(8'hFF);
        if (errors == 0) $display("PASS: UART TX/RX loopback 8N1.");
        else $display("FAIL: %0d errores en UART loopback.", errors);
        $finish;
    end

    initial begin
        #3000000;
        $display("TIMEOUT en tb_uart_loopback");
        $finish;
    end
endmodule
