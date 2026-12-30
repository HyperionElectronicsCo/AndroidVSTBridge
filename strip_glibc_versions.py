import sys, struct

path = "/data/data/com.termux/files/home/Polymorph.vst3/Contents/aarch64-linux/Polymorph.so"
with open(path, "rb") as f:
    data = bytearray(f.read())

# Locate ELF64 program headers to find PT_DYNAMIC (type == 2)
e_phoff = struct.unpack_from("<Q", data, 0x20)[0]
e_phentsize, e_phnum = struct.unpack_from("<HH", data, 0x36)

for i in range(e_phnum):
    off = e_phoff + i * e_phentsize
    p_type = struct.unpack_from("<I", data, off)[0]
    if p_type == 2:  # PT_DYNAMIC
        p_offset, p_vaddr, p_paddr, p_filesz = struct.unpack_from("<QQQQ", data, off + 8)
        # Walk Elf64_Dyn entries (16 bytes each)
        for d_off in range(p_offset, p_offset + p_filesz, 16):
            d_tag, d_val = struct.unpack_from("<QQ", data, d_off)
            if d_tag == 0:  # DT_NULL
                break
            # Replace DT_VERSYM (0x6ffffff0), DT_VERNEED (0x6ffffffe), DT_VERNEEDNUM (0x6fffffff) with DT_DEBUG (21)
            if d_tag in (0x6ffffff0, 0x6ffffffe, 0x6fffffff):
                struct.pack_into("<QQ", data, d_off, 21, 0)

with open(path, "wb") as f:
    f.write(data)
print("Stripped GLIBC symbol version tags from Polymorph.so")
