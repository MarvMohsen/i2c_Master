module i2c_tb;
reg rst_i,clk_i=0;
wire SDA;
reg m_start_i, m_stop_i, m_w_r_i, m_ack_i;
reg [7:0] m_data_i, m_slv_add;
wire SCL;
wire [7:0]m_data_o;
wire m_error_o;
wire m_busy_o;
wire m_data_ready_o;
reg [7:0]temp;
reg sda_o_tb=1,sda_o_e=0; 

assign SDA = sda_o_e? sda_o_tb : 1'bz;

Master dut(.rst_i(rst_i),.clk_i(clk_i),.m_start_i(m_start_i),.m_stop_i(m_stop_i),.m_w_r_i(m_w_r_i),.m_ack_i(m_ack_i),
.m_data_i(m_data_i),.m_slv_add(m_slv_add),.SCL(SCL),.m_data_o(m_data_o),.m_error_o(m_error_o),.m_busy_o(m_busy_o),.m_data_ready_o(m_data_ready_o),.SDA(SDA));

always #5 clk_i=~clk_i;
integer i;

initial begin
     m_w_r_i   = $urandom_range(0, 1);
     m_slv_add = $urandom;
     temp      = $urandom;
     m_data_i  = temp;
     rst_i=1;
     m_start_i=0;
     m_stop_i=0;
     m_ack_i=1;
     sda_o_e=0;
    #100 rst_i=0;
    #100;
    m_start_i = 1;
    #20;
    m_start_i = 0;
    
    for(i=7; i>=0; i=i-1) begin
         @(negedge SCL);
    end

    sda_o_tb = 0; 
    sda_o_e  = 1; 
    @(negedge SCL);

    if (m_w_r_i == 1'b1) begin
        for (i = 7; i >= 0; i = i - 1) begin
            sda_o_tb = temp[i]; 
            @(negedge SCL);
        end
        sda_o_e = 0;
    end else begin
        sda_o_e = 0;
        for (i = 7; i >= 0; i = i - 1) begin
            @(negedge SCL);
        end
        sda_o_tb = 0;
        sda_o_e  = 1;
        @(negedge SCL);
        sda_o_e  = 0;
    end

    @(negedge SCL);
    m_stop_i = 1;

    #200; 
    if (m_w_r_i == 1'b1) 
    begin
    if (m_data_o === temp) 
    begin
    $display(">>> SUCCESS: Data Matched! Expected: 8'b%b | Received: 8'b%b <<<", temp, m_data_o);
    end 
    else 
    begin
    $display(">>> ERROR: Data Mismatch! Expected: 8'b%b | Received: 8'b%b <<<", temp, m_data_o);
    end
    end 
    else 
    begin
        $display(">>> SUCCESS: Write Operation Completed! <<<");
    end

    $finish;
end
endmodule