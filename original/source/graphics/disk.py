"""Convert Umbra v1.1's TAP into a standard ZX Spectrum +3DOS DSK."""

import argparse
from functools import reduce
from operator import xor
from pathlib import Path
from struct import pack, unpack_from
import subprocess
from tempfile import TemporaryDirectory


SOURCE = Path(__file__).resolve().parent.parent
LOAD_ADDRESS = 0xBE00
TRACKS = 40
SECTORS = 9
SECTOR_SIZE = 512
TRACK_SIZE = SECTORS * SECTOR_SIZE
BLOCK_SIZE = 1024
EXTENT_SIZE = 16 * BLOCK_SIZE


def read_tape(path):
    tape = path.read_bytes()
    blocks = []
    offset = 0
    while offset < len(tape):
        size, = unpack_from("<H", tape, offset)
        block = tape[offset + 2:offset + 2 + size]
        if size < 2 or len(block) != size or reduce(xor, block):
            raise ValueError(f"Invalid TAP block at byte {offset}")
        blocks.append((block[0], block[1:-1]))
        offset += size + 2

    expected_flags = [0, 255, 0, 255, 255] + [255] * 8
    if [flag for flag, _ in blocks] != expected_flags:
        raise ValueError("Expected Umbra's BASIC program, loader, screen and eight data blocks")

    loader = blocks[3][1]
    screen = blocks[4][1]
    packed = [data for _, data in blocks[5:]]
    manifest = loader[-57:]
    layout = [(0x10 | bank, 0x8000, 0xC000) for bank in (0, 1, 3, 4, 6, 7)]
    layout.extend([(0x10, 0x8000, 0x5B00), (0x17, 0xC000, 0x8000)])
    for index, ((page, source, target), data) in enumerate(zip(layout, packed)):
        if unpack_from("<BHHH", manifest, index * 7) != (page, source, len(data), target):
            raise ValueError("Unexpected layout in Umbra's tape loader")
    if len(screen) != 6912 or manifest[-1] != 0:
        raise ValueError("Unexpected screen size or loader terminator")

    transition = b"\x3e\x10\x01\xfd\x7f\xed\x79\xc3"
    start, = unpack_from("<H", loader, loader.index(transition) + len(transition))
    return screen, dict(zip((0, 1, 3, 4, 6, 7, 5, 2), packed)), start


def plus3_file(data, kind, parameter, offset=0):
    header = bytearray(128)
    header[:11] = b"PLUS3DOS\x1a\x01\x00"
    header[11:22] = pack("<IBHHH", len(data) + 128, kind, len(data), parameter, offset)
    header[-1] = sum(header[:-1]) & 0xFF
    return bytes(header) + data


def basic_loader():
    address = str(LOAD_ADDRESS).encode("ascii")
    line = (b'\xfd\xb0"32767":\xe7\xb0"0":\xda\xb0"0":\xd9\xb0"0":\xfb:'
            b'\xef"A:LOADER"\xaf:\xf9\xc0\xb0"' + address + b'"\r')
    program = pack(">H", 10) + pack("<H", len(line)) + line
    return plus3_file(program, 0, 10, len(program))


def disk_image(files):
    # One reserved track, two 1 KiB directory blocks, 64 directory entries.
    raw = bytearray(b"\xE5" * (TRACKS * TRACK_SIZE))
    raw[:16] = bytes([0, 0, TRACKS, SECTORS, 2, 1, 3, 2, 0x2A, 0x52] + [0] * 6)
    directory = TRACK_SIZE
    next_block = 2
    for name, data in files:
        stem, _, suffix = name.partition(".")
        name_field = f"{stem:<8}{suffix:<3}".encode("ascii")
        for extent, start in enumerate(range(0, len(data), EXTENT_SIZE)):
            chunk = data[start:start + EXTENT_SIZE]
            records = (len(chunk) + 127) // 128
            blocks = (len(chunk) + BLOCK_SIZE - 1) // BLOCK_SIZE
            address = TRACK_SIZE + next_block * BLOCK_SIZE
            if directory >= TRACK_SIZE + 2 * BLOCK_SIZE or address + blocks * BLOCK_SIZE > len(raw):
                raise ValueError("Game files do not fit on a single-sided +3 disk")
            entry = bytearray(32)
            entry[1:12] = name_field
            entry[12] = extent
            entry[15] = records
            entry[16:16 + blocks] = bytes(range(next_block, next_block + blocks))
            raw[directory:directory + 32] = entry
            raw[address:address + len(chunk)] = chunk
            directory += 32
            next_block += blocks

    image = bytearray(256)
    image[:34] = b"MV - CPCEMU Disk-File\r\nDisk-Info\r\n"
    image[34:48] = b"Umbra +3".ljust(14)
    image[48:52] = pack("<BBH", TRACKS, 1, TRACK_SIZE + 256)
    for track in range(TRACKS):
        header = bytearray(256)
        header[:12] = b"Track-Info\r\n"
        header[16:24] = bytes([track, 0, 0, 0, 2, SECTORS, 0x52, 0xE5])
        for index in range(SECTORS):
            slot = 24 + 8 * index
            header[slot:slot + 8] = bytes([track, 0, index + 1, 2, 0, 0, 0, 0])
        image.extend(header)
        image.extend(raw[track * TRACK_SIZE:(track + 1) * TRACK_SIZE])
    return image


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tap", type=Path)
    parser.add_argument("dsk", type=Path)
    parser.add_argument("--sjasmplus", default="sjasmplus")
    args = parser.parse_args()
    assembler = str(Path(args.sjasmplus).resolve()) if "/" in args.sjasmplus else args.sjasmplus

    screen, blocks, start = read_tape(args.tap)
    with TemporaryDirectory() as temporary:
        temp = Path(temporary)
        definitions = [f"GAME_START EQU {start}"]
        definitions.extend(f"SIZE{bank} EQU {len(data)}" for bank, data in blocks.items())
        (temp / "disklayout.inc").write_text("\n".join(definitions) + "\n")
        loader = temp / "loader.bin"
        subprocess.run(
            [assembler, "--nologo", f"--inc={temp}", f"--raw={loader}", "diskloader.asm"],
            cwd=SOURCE,
            check=True,
        )
        game_data = screen + b"".join(blocks[bank] for bank in (0, 3, 4, 6, 1, 7, 5, 2))
        files = [
            ("DISK", basic_loader()),
            ("LOADER", plus3_file(loader.read_bytes(), 3, LOAD_ADDRESS)),
            ("UMBRA.DAT", game_data),
            ("LICENSE.TXT", (SOURCE.parent / "LICENSE").read_bytes().replace(b"\n", b"\r\n")),
        ]
        args.dsk.write_bytes(disk_image(files))


if __name__ == "__main__":
    main()
