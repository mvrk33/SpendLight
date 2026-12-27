"""Checks a release APK: 16 KB alignment of native libraries, and size.

Google Play requires 64-bit libraries that load on phones with 16 KB memory
pages. Usage: python tool/check_apk.py app-release.apk
"""
import struct
import sys
import zipfile
import zlib

PAGE = 16 * 1024
WARN_MB, FAIL_MB = 25, 35


def load_alignments(data):
    """Alignment of each loadable segment in a 64-bit little-endian ELF file."""
    assert data[:4] == b"\x7fELF" and data[4] == 2 and data[5] == 1
    offset, = struct.unpack_from("<Q", data, 32)
    size, count = struct.unpack_from("<HH", data, 54)
    for i in range(count):
        at = offset + i * size
        if struct.unpack_from("<I", data, at)[0] == 1:  # PT_LOAD
            yield struct.unpack_from("<Q", data, at + 48)[0]


def main(path):
    failures = []
    checked = 0
    with zipfile.ZipFile(path) as apk, open(path, "rb") as raw:
        for info in apk.infolist():
            parts = info.filename.split("/")
            if not info.filename.endswith(".so") or parts[1] not in ("arm64-v8a", "x86_64"):
                continue
            checked += 1
            lowest = min(load_alignments(apk.read(info)))
            problems = []
            if lowest < PAGE:
                problems.append(f"segment alignment {lowest}")
            if info.compress_type == zipfile.ZIP_STORED:
                raw.seek(info.header_offset + 26)
                name, extra = struct.unpack("<HH", raw.read(4))
                if (info.header_offset + 30 + name + extra) % PAGE:
                    problems.append("not aligned inside the APK")
            print(f"{'FAIL' if problems else 'ok  '} {info.filename} {', '.join(problems)}")
            failures += problems
        # Libraries lie in the APK unpacked, so that the phone can use them from
        # there. Stores compress them for the download.
        megabytes = sum(
            len(zlib.compress(apk.read(i))) if i.compress_type == zipfile.ZIP_STORED
            else i.compress_size
            for i in apk.infolist()
        ) / 1e6
        file_size = sum(i.compress_size for i in apk.infolist()) / 1e6
    print(f"Download: about {megabytes:.1f} MB (aim {WARN_MB}, limit {FAIL_MB})")
    print(f"APK file: {file_size:.1f} MB")
    if not checked:
        failures.append("no native libraries found")
    if megabytes > FAIL_MB:
        failures.append("too large")
    if failures:
        sys.exit("FAILED: " + "; ".join(failures))


if __name__ == "__main__":
    main(sys.argv[1])
