// SPDX-License-Identifier: SHL-0.51

module \$_DLATCH_P_ (
  input  wire E,
  input  wire D,
  output wire Q
);
  LATQX1_9TSVT _TECHMAP_REPLACE_ (.CK(E), .D(D), .Q(Q));
endmodule

module \$_DLATCH_N_ (
  input  wire E,
  input  wire D,
  output wire Q
);
  LATNQX1_9TSVT _TECHMAP_REPLACE_ (.CKN(E), .D(D), .Q(Q));
endmodule

module \$_DLATCH_PN0_ (
  input  wire E,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATRNQX1_9TSVT _TECHMAP_REPLACE_ (.CK(E), .D(D), .RN(R), .Q(Q));
endmodule

module \$_DLATCH_PN1_ (
  input  wire E,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATSNQX1_9TSVT _TECHMAP_REPLACE_ (.CK(E), .D(D), .SN(R), .Q(Q));
endmodule

module \$_DLATCH_PP0_ (
  input  wire E,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATRNQX1_9TSVT _TECHMAP_REPLACE_ (.CK(E), .D(D), .RN(~R), .Q(Q));
endmodule

module \$_DLATCH_PP1_ (
  input  wire E,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATSNQX1_9TSVT _TECHMAP_REPLACE_ (.CK(E), .D(D), .SN(~R), .Q(Q));
endmodule

module \$_DLATCH_NN0_ (
  input  wire E,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATNRNQX1_9TSVT _TECHMAP_REPLACE_ (.CKN(E), .D(D), .RN(R), .Q(Q));
endmodule

module \$_DLATCH_NN1_ (
  input  wire E,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATNSNQX1_9TSVT _TECHMAP_REPLACE_ (.CKN(E), .D(D), .SN(R), .Q(Q));
endmodule

module \$_DLATCH_NP0_ (
  input  wire E,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATNRNQX1_9TSVT _TECHMAP_REPLACE_ (.CKN(E), .D(D), .RN(~R), .Q(Q));
endmodule

module \$_DLATCH_NP1_ (
  input  wire E,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATNSNQX1_9TSVT _TECHMAP_REPLACE_ (.CKN(E), .D(D), .SN(~R), .Q(Q));
endmodule

module \$_DLATCHSR_PNN_ (
  input  wire E,
  input  wire S,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATRSNQX1_9TSVT _TECHMAP_REPLACE_ (.CK(E), .D(D), .RN(R), .SN(S | ~R), .Q(Q));
endmodule

module \$_DLATCHSR_PNP_ (
  input  wire E,
  input  wire S,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATRSNQX1_9TSVT _TECHMAP_REPLACE_ (.CK(E), .D(D), .RN(~R), .SN(S | R), .Q(Q));
endmodule

module \$_DLATCHSR_PPN_ (
  input  wire E,
  input  wire S,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATRSNQX1_9TSVT _TECHMAP_REPLACE_ (.CK(E), .D(D), .RN(R), .SN(~S | ~R), .Q(Q));
endmodule

module \$_DLATCHSR_PPP_ (
  input  wire E,
  input  wire S,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATRSNQX1_9TSVT _TECHMAP_REPLACE_ (.CK(E), .D(D), .RN(~R), .SN(~S | R), .Q(Q));
endmodule

module \$_DLATCHSR_NNN_ (
  input  wire E,
  input  wire S,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATNRSNQX1_9TSVT _TECHMAP_REPLACE_ (.CKN(E), .D(D), .RN(R), .SN(S | ~R), .Q(Q));
endmodule

module \$_DLATCHSR_NNP_ (
  input  wire E,
  input  wire S,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATNRSNQX1_9TSVT _TECHMAP_REPLACE_ (.CKN(E), .D(D), .RN(~R), .SN(S | R), .Q(Q));
endmodule

module \$_DLATCHSR_NPN_ (
  input  wire E,
  input  wire S,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATNRSNQX1_9TSVT _TECHMAP_REPLACE_ (.CKN(E), .D(D), .RN(R), .SN(~S | ~R), .Q(Q));
endmodule

module \$_DLATCHSR_NPP_ (
  input  wire E,
  input  wire S,
  input  wire R,
  input  wire D,
  output wire Q
);
  LATNRSNQX1_9TSVT _TECHMAP_REPLACE_ (.CKN(E), .D(D), .RN(~R), .SN(~S | R), .Q(Q));
endmodule
