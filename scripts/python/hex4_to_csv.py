#!/usr/bin/env python3
"""Convierte lineas de 16 digitos hex (4 palabras int16) a CSV.

Usar unicamente si se confirma que cada palabra corresponde, en este orden,
a acc_roll, gyro_roll, acc_pitch y gyro_pitch. La cadena es big-endian por
palabra; cada palabra se interpreta como signed de 16 bits.
"""
import argparse
import csv
from pathlib import Path


def as_s16(word: str) -> int:
    value = int(word, 16)
    return value - 0x10000 if value & 0x8000 else value


def main() -> None:
    p = argparse.ArgumentParser()
    p.add_argument("input", type=Path)
    p.add_argument("output", type=Path)
    args = p.parse_args()
    count = 0
    with args.input.open("r", encoding="utf-8") as src, args.output.open("w", newline="", encoding="utf-8") as dst:
        writer = csv.writer(dst)
        writer.writerow(["acc_roll", "gyro_roll", "acc_pitch", "gyro_pitch"])
        for line_num, line in enumerate(src, start=1):
            token = "".join(line.strip().split())
            if not token:
                continue
            if token.lower().startswith("0x"):
                token = token[2:]
            if len(token) != 16:
                raise ValueError(f"Linea {line_num}: se esperaban 16 digitos hex, se recibieron {len(token)}")
            try:
                words = [token[i:i+4] for i in range(0, 16, 4)]
                writer.writerow([as_s16(w) for w in words])
                count += 1
            except ValueError as exc:
                raise ValueError(f"Hexadecimal invalido en linea {line_num}") from exc
    if count == 0:
        raise ValueError("No se encontraron tramas hexadecimales.")
    print(f"Convertidas {count} muestras a {args.output}")


if __name__ == "__main__":
    main()
