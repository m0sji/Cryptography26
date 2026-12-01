(* RIPEMD-256, written from the specification of Dobbertin, Bosselaers and Preneel *)
mask = 2^32 - 1;
rol[x_, s_] := BitOr[BitAnd[BitShiftLeft[x, s], mask], BitShiftRight[x, 32 - s]];
not32[x_] := BitXor[x, mask];
f[j_, x_, y_, z_] := Which[
   j < 16, BitXor[x, y, z],
   j < 32, BitOr[BitAnd[x, y], BitAnd[not32[x], z]],
   j < 48, BitXor[BitOr[x, not32[y]], z],
   True, BitOr[BitAnd[x, z], BitAnd[y, not32[z]]]];
kL = {16^^00000000, 16^^5A827999, 16^^6ED9EBA1, 16^^8F1BBCDC};
kR = {16^^50A28BE6, 16^^5C4DD124, 16^^6D703EF3, 16^^00000000};
rL = {0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15, 7,4,13,1,10,6,15,3,12,0,9,5,2,14,11,8,
   3,10,14,4,9,15,8,1,2,7,0,6,13,11,5,12, 1,9,11,10,0,8,12,4,13,3,7,15,14,5,6,2};
rR = {5,14,7,0,9,2,11,4,13,6,15,8,1,10,3,12, 6,11,3,7,0,13,5,10,14,15,8,12,4,9,1,2,
   15,5,1,3,7,14,6,9,11,8,12,2,10,0,4,13, 8,6,4,1,3,11,15,0,5,12,2,13,9,7,10,14};
sL = {11,14,15,12,5,8,7,9,11,13,14,15,6,7,9,8, 7,6,8,13,11,9,7,15,7,12,15,9,11,7,13,12,
   11,13,6,7,14,9,13,15,14,8,13,6,5,12,7,5, 11,12,14,15,14,15,9,8,9,14,5,6,8,6,5,12};
sR = {8,9,9,11,13,15,15,5,7,7,8,11,14,14,12,6, 9,13,15,7,12,8,9,11,7,7,12,7,6,15,13,11,
   9,7,15,11,8,6,6,14,12,13,5,14,13,13,7,5, 15,5,8,11,14,14,6,14,6,9,12,9,12,5,15,8};

ripemd256[bytes_List] := Module[{len, msgP, h, x, al, bl, cl, dl, ar, br, cr, dr, t},
  len = 8 Length[bytes];
  msgP = Join[bytes, {128}, ConstantArray[0, Mod[55 - Length[bytes], 64]],
    Reverse[IntegerDigits[len, 256, 8]]];
  h = {16^^67452301, 16^^EFCDAB89, 16^^98BADCFE, 16^^10325476,
       16^^76543210, 16^^FEDCBA98, 16^^89ABCDEF, 16^^01234567};
  Do[
   x = FromDigits[Reverse[#], 256] & /@ Partition[blk, 4];
   {al, bl, cl, dl, ar, br, cr, dr} = h;
   Do[
    t = rol[Mod[al + f[j, bl, cl, dl] + x[[rL[[j+1]]+1]] + kL[[Quotient[j,16]+1]], 2^32], sL[[j+1]]];
    {al, dl, cl, bl} = {dl, cl, bl, t};
    t = rol[Mod[ar + f[63 - j, br, cr, dr] + x[[rR[[j+1]]+1]] + kR[[Quotient[j,16]+1]], 2^32], sR[[j+1]]];
    {ar, dr, cr, br} = {dr, cr, br, t};
    Switch[j, 15, {al, ar} = {ar, al}, 31, {bl, br} = {br, bl},
      47, {cl, cr} = {cr, cl}, 63, {dl, dr} = {dr, dl}],
    {j, 0, 63}];
   h = Mod[h + {al, bl, cl, dl, ar, br, cr, dr}, 2^32],
   {blk, Partition[msgP, 64]}];
  StringJoin[IntegerString[Flatten[Reverse[IntegerDigits[#, 256, 4]] & /@ h], 16, 2]]];
