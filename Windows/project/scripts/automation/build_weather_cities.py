#!/usr/bin/env python3
"""Build the offline weather city index from the GeoNames CC BY 4.0 exports."""

import argparse
from pathlib import Path
import struct
import unicodedata
from zipfile import ZipFile


def normalize(value):
    return "".join(
        char for char in unicodedata.normalize("NFD", value.strip().lower())
        if not unicodedata.combining(char)
    )


def string(value):
    encoded = value.encode("utf-8")
    return struct.pack("<I", len(encoded)) + encoded


def lookup(path, value_index):
    rows = (line.split("\t") for line in path.read_text(encoding="utf-8").splitlines()
            if line and not line.startswith("#"))
    return {row[0]: row[value_index] for row in rows}


def build(source, output):
    countries = lookup(source / "countryInfo.txt", 4)
    regions = lookup(source / "admin1CodesASCII.txt", 1)
    cities = bytearray()
    entries = []
    with ZipFile(source / "cities500.zip") as archive, archive.open("cities500.txt") as lines:
        for line in lines:
            row = line.decode("utf-8").rstrip("\r\n").split("\t")
            name, ascii_name, aliases = row[1:4]
            latitude, longitude = map(float, row[4:6])
            country = countries.get(row[8], row[8])
            region = regions.get(f"{row[8]}.{row[10]}", "")
            label = ", ".join(dict.fromkeys(part for part in (name, region, country) if part))
            offset = len(cities)
            cities.extend(string(label) + struct.pack("<ff", latitude, longitude))
            keys = {normalize(alias) for alias in [name, ascii_name, *aliases.split(",")] if alias}
            population = int(row[14])
            entries.extend((key, -population, offset) for key in keys if key)
    entries.sort()
    index = bytearray()
    names = bytearray()
    index_end = 8 + 8 * len(entries)
    last_key = None
    for key, _, city_offset in entries:
        if key != last_key:
            name_offset = index_end + len(names)
            names.extend(string(key))
            last_key = key
        index.extend(struct.pack("<II", name_offset, city_offset))
    output.parent.mkdir(parents=True, exist_ok=True)
    with output.open("wb") as stream:
        stream.write(struct.pack("<II", len(entries), index_end + len(names)))
        stream.write(index)
        stream.write(names)
        stream.write(cities)
    print(f"{len(entries):,} searchable names, {output.stat().st_size:,} bytes")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="Directory with the three GeoNames downloads.")
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    build(args.source, args.output)
