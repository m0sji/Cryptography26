SeedRandom[2617];
Get["ripemd256.wl"];

(* The message m recovered in laboratory work nr. 2 *)
msg = ReadString["message.txt"];
Print["Length of m: ", StringLength[msg], " characters"];

(* Hash of the message, RIPEMD-256, as hexadecimal and as decimal *)
hHex = ripemd256[ToCharacterCode[msg]];
h = FromDigits[hHex, 16];
Print["RIPEMD-256(m) = ", hHex];
Print["h = ", h];

(* Key generation: p and q of different lengths, n >= 3072 bits *)
p = RandomPrime[{2^1545, 2^1546 - 1}];
q = RandomPrime[{2^1535, 2^1536 - 1}];
n = p*q;
phi = (p - 1)*(q - 1);
Print["p = ", p, " (", BitLength[p], " bits)"];
Print["q = ", q, " (", BitLength[q], " bits)"];
Print["n = ", n, " (", BitLength[n], " bits)"];

(* Public exponent e and private exponent d *)
e = RandomInteger[{65537, phi - 1}];
While[GCD[e, phi] != 1, e = RandomInteger[{65537, phi - 1}]];
d = PowerMod[e, -1, phi];
Print["e = ", e];
Print["d = ", d];
Print["GCD[e, phi] = ", GCD[e, phi], ", Mod[e*d, phi] = ", Mod[e*d, phi]];

(* Signing: s = h^d mod n, done by the owner of the private key *)
Print["h < n: ", h < n];
s = PowerMod[h, d, n];
Print["s = ", s];

(* Validation: the receiver hashes m again and compares with s^e mod n *)
h1 = FromDigits[ripemd256[ToCharacterCode[msg]], 16];
h2 = PowerMod[s, e, n];
Print["h1 = H(m)      = ", h1];
Print["h2 = s^e mod n = ", h2];
Print["Signature valid: ", h1 == h2];

(* The same check for a message with one character changed *)
fake = StringReplace[msg, "1922" -> "1923"];
hFake = FromDigits[ripemd256[ToCharacterCode[fake]], 16];
Print["H(m') = ", hFake];
Print["Signature valid for m': ", hFake == h2];
