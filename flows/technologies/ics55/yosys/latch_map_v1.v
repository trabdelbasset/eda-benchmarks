// SPDX-License-Identifier: SHL-0.51

module \$_DLATCH_P_ (
  input  wire E,
  input  wire D,
  output wire Q
);
  LATHX1H7R _TECHMAP_REPLACE_ (.G(E), .D(D), .Q(Q), .QN());
endmodule

module \$_DLATCH_N_ (
  input  wire E,
  input  wire D,
  output wire Q
);
  LATLX1H7R _TECHMAP_REPLACE_ (.GN(E), .D(D), .Q(Q), .QN());
endmodule

module \$_DLATCH_PN0_ (
  input  wire E,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATHRX1H7R _TECHMAP_REPLACE_ (.G(E), .D(D), .RN(R), .Q(Q), .QN());
endmodule

module \$_DLATCH_PN1_ (
  input  wire E,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATHSX1H7R _TECHMAP_REPLACE_ (.G(E), .D(D), .SN(R), .Q(Q), .QN());
endmodule

module \$_DLATCH_PP0_ (
  input  wire E,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATHRX1H7R _TECHMAP_REPLACE_ (.G(E), .D(D), .RN(~R), .Q(Q), .QN());
endmodule

module \$_DLATCH_PP1_ (
  input  wire E,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATHSX1H7R _TECHMAP_REPLACE_ (.G(E), .D(D), .SN(~R), .Q(Q), .QN());
endmodule

module \$_DLATCH_NN0_ (
  input  wire E,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATLRX1H7R _TECHMAP_REPLACE_ (.GN(E), .D(D), .RN(R), .Q(Q), .QN());
endmodule

module \$_DLATCH_NN1_ (
  input  wire E,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATLSX1H7R _TECHMAP_REPLACE_ (.GN(E), .D(D), .SN(R), .Q(Q), .QN());
endmodule

module \$_DLATCH_NP0_ (
  input  wire E,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATLRX1H7R _TECHMAP_REPLACE_ (.GN(E), .D(D), .RN(~R), .Q(Q), .QN());
endmodule

module \$_DLATCH_NP1_ (
  input  wire E,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATLSX1H7R _TECHMAP_REPLACE_ (.GN(E), .D(D), .SN(~R), .Q(Q), .QN());
endmodule

module \$_DLATCHSR_PNN_ (
  input  wire E,
  input  wire S,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATHSRX1H7R _TECHMAP_REPLACE_ (.G(E), .D(D), .RN(R), .SN(S | ~R), .Q(Q), .QN());
endmodule

module \$_DLATCHSR_PNP_ (
  input  wire E,
  input  wire S,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATHSRX1H7R _TECHMAP_REPLACE_ (.G(E), .D(D), .RN(~R), .SN(S | R), .Q(Q), .QN());
endmodule

module \$_DLATCHSR_PPN_ (
  input  wire E,
  input  wire S,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATHSRX1H7R _TECHMAP_REPLACE_ (.G(E), .D(D), .RN(R), .SN(~S | ~R), .Q(Q), .QN());
endmodule

module \$_DLATCHSR_PPP_ (
  input  wire E,
  input  wire S,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATHSRX1H7R _TECHMAP_REPLACE_ (.G(E), .D(D), .RN(~R), .SN(~S | R), .Q(Q), .QN());
endmodule

module \$_DLATCHSR_NNN_ (
  input  wire E,
  input  wire S,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATLSRX1H7R _TECHMAP_REPLACE_ (.GN(E), .D(D), .RN(R), .SN(S | ~R), .Q(Q), .QN());
endmodule

module \$_DLATCHSR_NNP_ (
  input  wire E,
  input  wire S,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATLSRX1H7R _TECHMAP_REPLACE_ (.GN(E), .D(D), .RN(~R), .SN(S | R), .Q(Q), .QN());
endmodule

module \$_DLATCHSR_NPN_ (
  input  wire E,
  input  wire S,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATLSRX1H7R _TECHMAP_REPLACE_ (.GN(E), .D(D), .RN(R), .SN(~S | ~R), .Q(Q), .QN());
endmodule

module \$_DLATCHSR_NPP_ (
  input  wire E,
  input  wire S,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATLSRX1H7R _TECHMAP_REPLACE_ (.GN(E), .D(D), .RN(~R), .SN(~S | R), .Q(Q), .QN());
endmodule
