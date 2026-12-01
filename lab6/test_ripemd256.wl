Get["ripemd256.wl"];

(* Test vectors published by the authors of RIPEMD-256 *)
Print["RIPEMD-256(\"\")    = ", ripemd256[{}]];
Print["RIPEMD-256(\"abc\") = ", ripemd256[ToCharacterCode["abc"]]];
Print["RIPEMD-256(8 x \"1234567890\") = ",
  ripemd256[ToCharacterCode[StringJoin[Table["1234567890", 8]]]]];
