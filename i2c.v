module Master (

    inout wire SDA,
    output wire SCL,
input wire clk_i,
input wire rst_i,
input wire m_w_r_i,
input wire m_start_i,
input wire m_stop_i,
input wire [7:0]m_slv_add,
input wire m_ack_i,
input wire [7:0]m_data_i,
output reg [7:0]m_data_o,
output reg m_error_o,
output reg m_busy_o,
output reg m_data_ready_o
);

reg [1:0]counter1=0;
reg [2:0]counter2=0;
reg clk_o;
reg [2:0]cur_s;
reg [2:0]nxt_s;
localparam [2:0]s0=3'b000;
localparam [2:0]s1=3'b001;
localparam [2:0]s2=3'b010;
localparam [2:0]s3=3'b011;
localparam [2:0]s4=3'b100;
localparam [2:0]s5=3'b101;
localparam [2:0]s6=3'b110;
localparam [2:0]s7=3'b111;
reg sda_e=1;
reg sda_o=1;
assign SDA= sda_e? sda_o : 1'bz; 

always @(posedge clk_i , posedge rst_i)
begin
if (rst_i) begin
        counter1 <= 2'b00;
        clk_o    <= 1'b0;
end  
else
begin 
if (counter1==2'b00 || counter1==2'b01 )
begin
clk_o<=1;
counter1<=counter1+1'b1;
end
else
begin
clk_o<=0;
counter1<=counter1+1'b1;
end
end
end
assign SCL=clk_o;



always @(*)
begin
    case(cur_s)
s0:
begin
if (m_start_i) 
nxt_s=s1;
else
nxt_s=s0;
end
s1:
begin
  //begin
    //nxt_s=s1;
    //sda_o=1;
  //end  
  //else
  begin
    nxt_s=s2;
    //sda_o=0;
  end
end
s2:
begin
  if(counter2==7)
  begin
    nxt_s=s3;
    //counter2=0;
  end
  else
  nxt_s=s2;
end
s3:
begin
  if(m_error_o)
  nxt_s=s7;
  else if (m_w_r_i) 
  nxt_s=s4;  
  else
  nxt_s=s5;
end
s4:
begin
    //sda_e=0;
  if(counter2==3'b111)
  nxt_s=s6;
  else
  nxt_s=s4;
end
s5:
begin
  //sda_e=1;
 if(counter2==3'b111)
  nxt_s=s6;
  else
  nxt_s=s5;
end
s6:
begin
   nxt_s=s7; 
end
s7:
begin
 if(m_stop_i)
  nxt_s=s0;
  else
  nxt_s=s7;
end
default : nxt_s=cur_s;


endcase
end
always @(negedge clk_o) begin
    if(rst_i)
    begin 
    m_data_o<= 0;
    m_error_o<= 0;
    m_busy_o<= 0;
    m_data_ready_o<= 0;
    counter2<= 0;
    sda_e<= 1;
    sda_o<= 1;
    cur_s<=s0;
    end

    else
    cur_s<=nxt_s;

case (cur_s)


s0: 
begin
sda_e<=1;
sda_o<=1;
m_busy_o<=0;
counter2<=0;
end


s1:
begin
sda_e<=1;  
sda_o<=0;
m_busy_o<=1;    
end


s2:
begin
sda_e<=1;
if(counter2<7)
begin    
sda_o<=m_slv_add[6-counter2];
counter2<=counter2+1'b1;
end
else if(counter2==7)
begin
sda_o<=m_w_r_i;
counter2<=0;    
end
m_busy_o<=1;    
end


s3:
begin
sda_e<=0;
m_error_o<=SDA;        
end


s4:
begin
sda_e<=0;
m_busy_o<=1;
if(counter2<7)
begin
m_data_o[7-counter2]<=SDA;
counter2<=counter2+1'b1;    
end
else if(counter2==7)
begin
sda_e<=1;
m_data_o[0]<=SDA;
counter2<=0;

m_busy_o<=0;    
end
end


s5:
begin
sda_e<=1;
m_busy_o<=1;
if(counter2<7)
begin
sda_o<=m_data_i[7-counter2];
counter2<=counter2+1'b1;    
end
else if(counter2==7)
begin
sda_o<=m_data_i[0];
counter2<=0;
m_busy_o<=0;    
end
end
s6:
begin
    if(m_w_r_i)
    begin
    sda_e<=1;    
    sda_o<=m_ack_i;
    m_data_ready_o<=1;
    end
    else begin
    sda_e<=0;
    m_error_o<=SDA;
    end
end
s7:
begin
    sda_e<=1;
    sda_o<=1;
    counter2<=0;
    m_busy_o<=0;
end

    
    endcase




end





endmodule