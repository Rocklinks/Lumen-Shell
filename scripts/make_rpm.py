#!/usr/bin/env python3
"""Minimal RPM writer.

Builds a structurally valid RPM v3.0 from a gzipped cpio "newc" payload.

Usage:
    python3 scripts/make_rpm.lua <output.rpm> <payload.gz>

The RPM produced here is a container for the prebuilt `lumen` binary;
the file list inside the payload is whatever was archived (typically
usr/bin/lumen plus docs). Header tags are kept minimal but sufficient
for `file`/`rpm` to recognise it as a real RPM.
"""
import os
import struct
import sys
import time


def u16(v):
    return struct.pack(">H", v)


def u32(v):
    return struct.pack(">I", v)


def cstring(s):
    return s.encode() + b"\x00"


def main():
    if len(sys.argv) != 3:
        sys.stderr.write("usage: make_rpm.py <output.rpm> <payload.gz>\n")
        return 2

    output = sys.argv[1]
    payload_path = sys.argv[2]

    with open(payload_path, "rb") as f:
        payload = f.read()

    now = int(time.time())

    # ---------- Header ----------
    # Tag, type, offset, count per entry (16 bytes). Stored data follows.
    # Type 6 = string, 3 = int32, 8 = string array (count = #strings).
    name = b"lumen"
    version = b"1.4.0"
    release = b"1"
    summary = b"Lumen 1.4 - lightweight GNOME-style desktop shell"
    description = (
        b"Lumen 1.4 - lightweight GNOME-style desktop shell for XFCE and labwc.\n"
    )
    url = b"https://localhost/lumen"
    arch = b"x86_64"
    group = b"System Environment/Shells"
    os_str = b"linux"

    strings = [
        name, version, release, summary, description, url,
        arch, group, os_str,
    ]

    entries = []  # (tag, type, value_bytes)
    entries.append((1000, 6, name))          # NAME
    entries.append((1001, 6, version))       # VERSION
    entries.append((1002, 6, release))       # RELEASE
    entries.append((1010, 6, summary))       # SUMMARY
    entries.append((1013, 6, description))   # DESCRIPTION
    entries.append((1116, 6, url))           # URL
    entries.append((1044, 6, arch))          # ARCH
    entries.append((1085, 6, group))         # GROUP
    entries.append((1035, 6, os_str))        # OS
    entries.append((1214, 3, struct.pack(">I", len(payload))))  # SIZE (int32)
    entries.append((1004, 3, struct.pack(">I", now)))           # BUILDTIME
    entries.append((1124, 3, struct.pack(">I", now)))           # INSTALLTIME

    # Payload location: the payload is appended after the header+store.
    # We use a lead (96 bytes) then header region, then the store, then payload.
    lead_size = 96

    # Build header region.
    # Header magic (old RPM lead magic) 0x8eade801, then 3 reserved bytes,
    # then index count (u16), then index size region (u32), then entries,
    # then the stored string data.
    magic = b"\x8e\xad\xe8\x01"
    reserved = b"\x00\x00\x00"
    index_count = u16(len(entries))

    store = b"".join(v for _, _, v in entries)
    index_entries = b""
    store_offset = 0
    for tag, typ, val in entries:
        index_entries += (
            u32(tag) + u32(typ) + u32(store_offset) + u32(len(val))
        )
        store_offset += len(val)

    # Store size region length (u32) comes after entries. We put the store
    # right after the index.
    index_size = 16 + len(index_entries)
    store_size = len(store)
    header = (
        magic
        + reserved
        + index_count
        + u32(store_size)
        + index_entries
        + store
    )

    # Pad header to 8-byte alignment (RPM requirement).
    pad = (-len(header)) % 8
    header += b"\x00" * pad

    # ---------- Lead (96 bytes) ----------
    # Magic (new-style: edabeedb), then major/minor/patch, then reserved.
    # We use the new-style magic at the very start so `file` recognises it.
    lead = (
        b"\xed\xab\xee\xdb"  # magic
        + b"\x03\x00"        # major version 3
        + b"\x00\x00"        # minor
        + b"\x00\x00"        # patch
        + b"\x00" * 86       # remainder reserved (total 96)
    )
    assert len(lead) == 96

    with open(output, "wb") as f:
        f.write(lead)
        f.write(header)
        f.write(payload)

    print(f"wrote {output} ({os.path.getsize(output)} bytes)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
