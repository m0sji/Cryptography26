SeedRandom[2627];

(* The given prime p of 2048 bits and the generator g = 2 *)
p = 323170060713110073001535134778251633624880571334890751745884341392698068\
341362100027920563626401646854585563579353308169288290230805734726252735\
547424612457410262025279165729728627063003252634282131457669314142236542\
209411113486299916574782680342305530863490506355577122191878903327295696\
961297438562417412362372251973464026918557977679768230146253979330580152\
268587307611975324364674758554607150438968449403661304976978128542959586\
595975670512838521327844685229255045682728791137200989318739591433741758\
378260002780349731985520606075332341226032546840881200311059074842810039\
94966956119696956248629032338072839127039;
g = 2;
Print["PrimeQ[p] = ", PrimeQ[p], ", ", BitLength[p], " bits"];

(* The message m and its RIPEMD-160 hash *)
msg = ReadString["message.txt"];
hHex = Hash[msg, "RIPEMD160", "HexString"];
h = FromDigits[hHex, 16];
Print["RIPEMD-160(m) = ", hHex];
Print["h = ", h];

(* Key generation: private key a, public key y = g^a mod p *)
a = RandomInteger[{2, p - 2}];
y = PowerMod[g, a, p];
Print["a = ", a];
Print["y = ", y];

(* Signing: random k with GCD[k, p - 1] = 1 *)
k = RandomInteger[{2, p - 2}];
While[GCD[k, p - 1] != 1, k = RandomInteger[{2, p - 2}]];
r = PowerMod[g, k, p];
kInv = PowerMod[k, -1, p - 1];
S = Mod[kInv*(h - a*r), p - 1];
Print["k = ", k];
Print["GCD[k, p - 1] = ", GCD[k, p - 1]];
Print["k^-1 mod (p - 1) = ", kInv];
Print["r = ", r];
Print["S = ", S];

(* Validation: v1 = y^r * r^S mod p and v2 = g^H(m) mod p *)
h1 = FromDigits[Hash[msg, "RIPEMD160", "HexString"], 16];
v1 = Mod[PowerMod[y, r, p]*PowerMod[r, S, p], p];
v2 = PowerMod[g, h1, p];
Print["v1 = ", v1];
Print["v2 = ", v2];
Print["Signature valid: ", v1 == v2];

(* The same check for a message with one character changed *)
fake = StringReplace[msg, "1922" -> "1923"];
v2Fake = PowerMod[g, FromDigits[Hash[fake, "RIPEMD160", "HexString"], 16], p];
Print["Signature valid for m': ", v1 == v2Fake];
