import pathlib
import struct
import tempfile
import unittest

from parse_gsp_nvlog import parse


def make_buffer(path, records, ring_size=15):
    header = bytearray(72)
    struct.pack_into("<4I", header, 0, 27, 2, 2, 20)
    header[16:18] = b"RM"
    struct.pack_into("<I", header, 64, 1)
    ring = [0] * ring_size
    words = [word for record in records for word in record]
    for i, word in enumerate(words):
        ring[i % ring_size] = word
    path.write_bytes(header + struct.pack(f"<{ring_size+1}Q", len(words), *ring))


class ParserTests(unittest.TestCase):
    def test_two_consumer_records_and_zero_arg_record(self):
        with tempfile.TemporaryDirectory() as d:
            path = pathlib.Path(d) / "ring.bin"
            make_buffer(path, [[0x88888888, 0x03030000002971F0, 10],
                               [8, 0x0303000000297208, 11],
                               [0x030200000020DEC8, 12]])
            result = parse(path)
            self.assertEqual([r["args"] for r in result["records"]],
                             [["0x0000000088888888"], ["0x0000000000000008"], []])
            self.assertEqual(result["records"][0]["metadata_va"], "0x202971f0")
            self.assertEqual(result["records"][1]["known_site"], "SM selector 1 consumer")
            self.assertIsNone(result["stop"])

    def test_wrapped_partial_oldest_record(self):
        with tempfile.TemporaryDirectory() as d:
            path = pathlib.Path(d) / "ring.bin"
            records = [[i, 0x03030000002971F0, 100+i] for i in range(5)]
            make_buffer(path, records, ring_size=10)
            result = parse(path)
            self.assertEqual(len(result["records"]), 3)
            self.assertEqual(result["records"][0]["args"], ["0x0000000000000002"])
            self.assertEqual(result["stop"], "partial oldest record")

    def test_invalid_metadata_rejected(self):
        with tempfile.TemporaryDirectory() as d:
            path = pathlib.Path(d) / "ring.bin"
            make_buffer(path, [[0, 0, 10]])
            with self.assertRaisesRegex(ValueError, "invalid packed metadata"):
                parse(path)


if __name__ == "__main__":
    unittest.main()
