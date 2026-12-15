#!/usr/bin/env python3
"""从 Mach-O 目标文件里抽出指定 section 的原始字节（供 -sectcreate 注入）"""
import struct, sys, os

def extract(obj_path, sect_name, out_path, target_size=0x4000):
    d = open(obj_path, 'rb').read()
    magic, cpu, sub, ftype, ncmds, sizeofcmds, flags, _ = struct.unpack_from('<IiiIIIII', d, 0)
    if magic not in (0xfeedfacf, 0xfeedface):
        raise SystemExit(f"{obj_path}: 非 Mach-O")
    off = 32
    found = None
    for _ in range(ncmds):
        cmd, cmdsize = struct.unpack_from('<II', d, off)
        if cmd == 0x19:  # LC_SEGMENT_64
            nsects = struct.unpack_from('<Q', d, off + 64)[0]
            soff = off + 72
            for _ in range(nsects):
                sectname = d[soff:soff+16].split(b'\0')[0].decode()
                segname  = d[soff+16:soff+32].split(b'\0')[0].decode()
                size, o = struct.unpack_from('<QI', d, soff + 40)[0], struct.unpack_from('<I', d, soff + 48)[0]
                if sectname == sect_name:
                    found = d[o:o+size]
                    print(f"  section {segname},{sectname} @0x{o:x} size=0x{size:x}")
                    break
                soff += 80
        off += cmdsize
        if found is not None:
            break
    if found is None:
        raise SystemExit(f"{obj_path}: 未找到 section {sect_name}")
    if len(found) > target_size:
        raise SystemExit(f"{sect_name}: 0x{len(found):x} 超限 0x{target_size:x}")
    open(out_path, 'wb').write(found + b'\0' * (target_size - len(found)))
    print(f"  -> {out_path} ({target_size} bytes)")

if __name__ == '__main__':
    extract(sys.argv[1], sys.argv[2], sys.argv[3],
            0x4000 if len(sys.argv) < 5 else int(sys.argv[4], 0))
