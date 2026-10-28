#!/usr/bin/env python3
"""Decrypt the secure-code region of a public NVIDIA debug Booter image."""

from __future__ import annotations

import argparse
import struct
from pathlib import Path

from Crypto.Cipher import AES


# Public csecret(37) debug test key. The all-zero-block oracle is
# 717d1494eaca317ff106195258b38377.
DEBUG_CSECRET_37 = bytes.fromhex("25efcdab896745231032547698badcfe")


def decrypt(source: Path, output: Path) -> None:
    image = bytearray(source.read_bytes())
    if len(image) < 0x100 or len(image) % 16:
        raise ValueError("unexpected Booter image size")

    # The generated bindata header is separate. For these raw images, the
    # clear non-secure bootstrap occupies 0x0000..0x00ff. The secure app code
    # starts at 0x100 and ends at the osData offset, supplied explicitly.
    cipher = AES.new(DEBUG_CSECRET_37, AES.MODE_ECB)
    start = 0x100
    end = args.data_offset
    if start >= end or end > len(image) or (end - start) % 16:
        raise ValueError("invalid encrypted region")
    image[start:end] = cipher.decrypt(bytes(image[start:end]))
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_bytes(image)
    print(
        f"{output}: decrypted [{start:#x},{end:#x}) "
        f"first16={image[start:start + 16].hex()}"
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("data_offset", type=lambda value: int(value, 0))
    args = parser.parse_args()
    decrypt(args.source, args.output)
