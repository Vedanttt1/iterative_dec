module invsubbyte (
    input  [127:0] data_in,
    output [127:0] data_out
);

wire [7:0] b0,  b1,  b2,  b3;
wire [7:0] b4,  b5,  b6,  b7;
wire [7:0] b8,  b9,  b10, b11;
wire [7:0] b12, b13, b14, b15;

assign b0  = data_in[127:120];
assign b1  = data_in[119:112];
assign b2  = data_in[111:104];
assign b3  = data_in[103:96];

assign b4  = data_in[95:88];
assign b5  = data_in[87:80];
assign b6  = data_in[79:72];
assign b7  = data_in[71:64];

assign b8  = data_in[63:56];
assign b9  = data_in[55:48];
assign b10 = data_in[47:40];
assign b11 = data_in[39:32];

assign b12 = data_in[31:24];
assign b13 = data_in[23:16];
assign b14 = data_in[15:8];
assign b15 = data_in[7:0];

wire [7:0] o0,  o1,  o2,  o3;
wire [7:0] o4,  o5,  o6,  o7;
wire [7:0] o8,  o9,  o10, o11;
wire [7:0] o12, o13, o14, o15;

invsbox s0  (.a(b0),  .c(o0));
invsbox s1  (.a(b1),  .c(o1));
invsbox s2  (.a(b2),  .c(o2));
invsbox s3  (.a(b3),  .c(o3));

invsbox s4  (.a(b4),  .c(o4));
invsbox s5  (.a(b5),  .c(o5));
invsbox s6  (.a(b6),  .c(o6));
invsbox s7  (.a(b7),  .c(o7));

invsbox s8  (.a(b8),  .c(o8));
invsbox s9  (.a(b9),  .c(o9));
invsbox s10 (.a(b10), .c(o10));
invsbox s11 (.a(b11), .c(o11));

invsbox s12 (.a(b12), .c(o12));
invsbox s13 (.a(b13), .c(o13));
invsbox s14 (.a(b14), .c(o14));
invsbox s15 (.a(b15), .c(o15));

assign data_out = {
    o0,  o1,  o2,  o3,
    o4,  o5,  o6,  o7,
    o8,  o9,  o10, o11,
    o12, o13, o14, o15
};

endmodule