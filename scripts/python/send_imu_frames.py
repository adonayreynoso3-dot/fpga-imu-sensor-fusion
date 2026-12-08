#!/usr/bin/env python3
"""Envia muestras IMU a la DE2i-150 y registra las respuestas FPGA.

CSV de entrada: acc_roll,gyro_roll,acc_pitch,gyro_pitch
Cada campo es un entero signed de 16 bits en el mismo escalamiento fijo
usado por MATLAB/Verilog. No se convierten grados, radianes ni unidades.

Protocolo TX host->FPGA: A5 5A seq + 4x int16 big-endian + CRC8/ATM.
Protocolo RX FPGA->host: 5A A5 seq + roll int16 + pitch int16 + CRC8/ATM.
"""
from __future__ import annotations
import argparse
import csv
import sys
import time
from pathlib import Path

try:
    import serial
except ImportError:
    print("Falta pyserial. Instala con: python -m pip install pyserial", file=sys.stderr)
    raise SystemExit(2)


def crc8_atm(data: bytes) -> int:
    crc = 0
    for byte in data:
        crc ^= byte
        for _ in range(8):
            crc = ((crc << 1) ^ 0x07) & 0xFF if (crc & 0x80) else (crc << 1) & 0xFF
    return crc


def signed16(value: int) -> bytes:
    if not -32768 <= value <= 32767:
        raise ValueError(f"Muestra fuera de rango signed 16-bit: {value}")
    return int(value).to_bytes(2, byteorder="big", signed=True)


def make_input_frame(seq: int, row: tuple[int, int, int, int]) -> bytes:
    payload = b"".join(signed16(v) for v in row)
    body = bytes([seq & 0xFF]) + payload
    return b"\xA5\x5A" + body + bytes([crc8_atm(body)])


def read_response(ser: serial.Serial, timeout_s: float) -> tuple[int, int, int]:
    deadline = time.monotonic() + timeout_s
    header_state = 0
    while time.monotonic() < deadline:
        byte = ser.read(1)
        if not byte:
            continue
        value = byte[0]
        if header_state == 0:
            header_state = 1 if value == 0x5A else 0
        else:
            if value == 0xA5:
                tail = ser.read(6)
                if len(tail) != 6:
                    continue
                seq = tail[0]
                roll_b = tail[1:3]
                pitch_b = tail[3:5]
                crc_rx = tail[5]
                body = bytes([seq]) + roll_b + pitch_b
                if crc8_atm(body) == crc_rx:
                    roll = int.from_bytes(roll_b, "big", signed=True)
                    pitch = int.from_bytes(pitch_b, "big", signed=True)
                    return seq, roll, pitch
            header_state = 1 if value == 0x5A else 0
    raise TimeoutError("No se recibio una respuesta FPGA valida (timeout o CRC incorrecto).")


def load_rows(csv_path: Path) -> list[tuple[int, int, int, int]]:
    rows: list[tuple[int, int, int, int]] = []
    with csv_path.open("r", newline="", encoding="utf-8-sig") as handle:
        reader = csv.DictReader(handle)
        required = ["acc_roll", "gyro_roll", "acc_pitch", "gyro_pitch"]
        if reader.fieldnames is None or not all(name in reader.fieldnames for name in required):
            raise ValueError("El CSV debe tener encabezados: " + ",".join(required))
        for line_num, item in enumerate(reader, start=2):
            try:
                row = tuple(int(item[name]) for name in required)
            except (TypeError, ValueError) as exc:
                raise ValueError(f"Dato no entero o faltante en linea {line_num}") from exc
            if any(v < -32768 or v > 32767 for v in row):
                raise ValueError(f"Valor fuera de signed 16-bit en linea {line_num}: {row}")
            rows.append(row)  # type: ignore[arg-type]
    if not rows:
        raise ValueError("El CSV no contiene muestras.")
    return rows


def main() -> int:
    parser = argparse.ArgumentParser(description="Prueba de fusion IMU en FPGA DE2i-150")
    parser.add_argument("port", help="Puerto serie, por ejemplo COM5 o /dev/ttyUSB0")
    parser.add_argument("csv_file", type=Path, help="CSV con cuatro canales signed de 16 bits")
    parser.add_argument("--baud", type=int, default=115200)
    parser.add_argument("--timeout", type=float, default=2.0)
    parser.add_argument("--output", type=Path, default=Path("fpga_results.csv"))
    parser.add_argument("--delay", type=float, default=0.0, help="Pausa adicional entre tramas, segundos")
    args = parser.parse_args()

    rows = load_rows(args.csv_file)
    results: list[tuple[int, int, int]] = []
    print(f"Muestras a enviar: {len(rows)}")
    print(f"Puerto: {args.port} | {args.baud} baudios | 8N1")

    with serial.Serial(args.port, args.baud, timeout=0.1, write_timeout=1.0) as ser:
        time.sleep(0.2)
        ser.reset_input_buffer()
        for index, row in enumerate(rows):
            seq = index & 0xFF
            ser.write(make_input_frame(seq, row))
            ser.flush()
            got_seq, roll, pitch = read_response(ser, args.timeout)
            if got_seq != seq:
                raise RuntimeError(f"Secuencia inesperada: enviada {seq}, recibida {got_seq}")
            results.append((index, roll, pitch))
            if (index + 1) % 100 == 0 or index == len(rows) - 1:
                print(f"Procesadas {index + 1}/{len(rows)} | Roll={roll} | Pitch={pitch}")
            if args.delay > 0:
                time.sleep(args.delay)

    with args.output.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.writer(handle)
        writer.writerow(["sample", "roll_fpga_lsb", "pitch_fpga_lsb"])
        writer.writerows(results)
    print(f"Archivo guardado: {args.output.resolve()}")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (OSError, ValueError, RuntimeError, TimeoutError) as error:
        print(f"ERROR: {error}", file=sys.stderr)
        raise SystemExit(1)
