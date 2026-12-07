"""Build a disposable Comet Courier live CD, then optionally boot it in QEMU."""
import argparse
import hashlib
import shutil
import struct
import subprocess
from pathlib import Path
from urllib.request import urlopen

ROOT = Path(__file__).resolve().parents[1]
MIRROR = "https://mirror.clarkson.edu/templeos/Downloads/TempleOS.ISO"
SHA256 = "5d0fc944e5d89c155c0fc17c148646715bc1db6fa5750c0b913772cfec19ba26"
SECTOR = 512
ENTRY = struct.Struct("<H38sQQQ")
ROOT_SLOT = 51584
DEMO_SLOT = 13774208

def build(original, source, output):
    image = bytearray(original)
    if hashlib.sha256(image).hexdigest() != SHA256:
        raise ValueError("ISO checksum mismatch. Use the December 15, 2017 TempleOS 5.03 ISO.")
    if output.exists():
        raise ValueError("Output already exists. Move it or pass a different --output path.")
    kind, name, sector, capacity, stamp = ENTRY.unpack_from(image, DEMO_SLOT)
    if not kind or name.split(b"\0")[0] != b"BomberGolf.HC.Z":
        raise ValueError("Unexpected RedSea demo allocation.")
    if len(source) > capacity or image[ROOT_SLOT:ROOT_SLOT+ENTRY.size] != bytes(ENTRY.size):
        raise ValueError("Source is too large or the root directory slot is occupied.")
    start = sector * SECTOR
    image[start:start+len(source)] = source
    image[ROOT_SLOT:ROOT_SLOT+ENTRY.size] = ENTRY.pack(
        0x800, b"Comet.HC", sector, len(source), stamp
    )
    output.parent.mkdir(parents=True, exist_ok=True)
    with output.open("xb") as disc:
        disc.write(image)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--iso", type=Path, help="Use a local, unmodified TempleOS 5.03 ISO")
    parser.add_argument("--output", type=Path, default=ROOT / "build" / "CometCourier.iso")
    parser.add_argument("--build-only", action="store_true", help="Build the image without starting QEMU")
    args = parser.parse_args()
    qemu = None if args.build_only else shutil.which("qemu-system-x86_64")
    if not args.build_only and not qemu:
        parser.error("Install QEMU and add qemu-system-x86_64 to PATH, or use --build-only.")
    try:
        if args.iso:
            original = args.iso.read_bytes()
        else:
            with urlopen(MIRROR, timeout=30) as response:
                original = response.read(20_000_000)
        build(original, (ROOT / "CometCourier.HC").read_bytes(), args.output)
    except (OSError, ValueError) as error:
        parser.exit(1, f"{error}\n")
    print(f"Built {args.output}", flush=True)
    if qemu:
        return subprocess.run([
            qemu, "-machine", "pc,accel=tcg", "-cpu", "qemu64", "-m", "512",
            "-smp", "1", "-boot", "order=d", "-cdrom", str(args.output), "-nic", "none"
        ]).returncode
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
