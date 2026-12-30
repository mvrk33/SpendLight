"""Checks a release APK: complete and aligned native libraries, and size.

Google Play requires 64-bit libraries that load on phones with 16 KB memory
pages. A phone installs an APK that has any library for it, so each kind of phone
needs all of them.

Usage: python tool/check_apk.py [--release] app-release.apk

--release also makes sure that it is not signed with the debug key.
"""
import struct
import sys
import zipfile
import zlib

PAGE = 16 * 1024
# The reader of shared receipts alone is about 16 MB of it.
WARN_MB, FAIL_MB = 36, 40
NEEDED = {"libflutter.so", "libapp.so", "libsqlite3mc.so"}


def load_alignments(data):
    """Alignment of each loadable segment in a 64-bit little-endian ELF file."""
    assert data[:4] == b"\x7fELF" and data[4] == 2 and data[5] == 1
    offset, = struct.unpack_from("<Q", data, 32)
    size, count = struct.unpack_from("<HH", data, 54)
    for i in range(count):
        at = offset + i * size
        if struct.unpack_from("<I", data, at)[0] == 1:  # PT_LOAD
            yield struct.unpack_from("<Q", data, at + 48)[0]


def is_debug_signed(path):
    """The certificate of the debug key carries this name in plain text."""
    with open(path, "rb") as file:
        data = file.read()
    # Between the files and the list of them.
    end = data.rindex(b"PK\x05\x06")
    directory, = struct.unpack_from("<I", data, end + 16)
    size, = struct.unpack_from("<Q", data, directory - 24)
    block = data[directory - size - 8:directory]
    assert block[-16:] == b"APK Sig Block 42", "not signed"
    return b"Android Debug" in block


def main(path, is_release):
    failures = []
    found = {}
    with zipfile.ZipFile(path) as apk, open(path, "rb") as raw:
        for info in apk.infolist():
            parts = info.filename.split("/")
            if info.filename.endswith(".so") and parts[0] == "lib":
                found.setdefault(parts[1], set()).add(parts[2])
            if not info.filename.endswith(".so") or parts[1] not in ("arm64-v8a", "x86_64"):
                continue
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
        # For a store the libraries lie in the APK unpacked, so that the phone can use
        # them from there, and the store compresses them for the download.
        megabytes = sum(
            len(zlib.compress(apk.read(i))) if i.compress_type == zipfile.ZIP_STORED
            else i.compress_size
            for i in apk.infolist()
        ) / 1e6
        file_size = sum(i.compress_size for i in apk.infolist()) / 1e6
    print(f"Download: about {megabytes:.1f} MB (aim {WARN_MB}, limit {FAIL_MB})")
    print(f"APK file: {file_size:.1f} MB")
    print(f"For: {', '.join(sorted(found)) or 'no phone at all'}")
    if not found:
        failures.append("no native libraries found")
    for kind, names in found.items():
        if missing := NEEDED - names:
            failures.append(f"{kind} lacks {', '.join(sorted(missing))}")
    if is_release and is_debug_signed(path):
        failures.append("signed with the debug key")
    if megabytes > FAIL_MB:
        failures.append("too large")
    if failures:
        sys.exit("FAILED: " + "; ".join(failures))


if __name__ == "__main__":
    arguments = [a for a in sys.argv[1:] if a != "--release"]
    if len(arguments) != 1:
        sys.exit(__doc__)
    main(arguments[0], is_release="--release" in sys.argv)
