# bin2hex.py
import struct
import sys

data = open(sys.argv[1], "rb").read()

# Completar hasta múltiplo de 4 bytes
data += b'\x00' * ((-len(data)) % 4)

with open(sys.argv[2], "w") as f:
    for i in range(0, len(data), 4):
        word = struct.unpack_from("<I", data, i)[0]
        f.write(f"{word:08x}\n")
