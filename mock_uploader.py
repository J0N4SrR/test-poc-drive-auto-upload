#!/usr/bin/env python3
import sys
import os
import time
from pathlib import Path

mount_path = sys.argv[1] if len(sys.argv) > 1 else "/tmp"
drive_name = os.path.basename(mount_path)

print("\n" + "=" * 65)
print(" 🚀 SIMULAÇÃO SLACK BOT (#jackson) — DISPOSITIVO DETECTADO")
print("=" * 65)
print(f"Drive: {drive_name}")
print(f"Ponto de Montagem: {mount_path}")

# Varredura simples de arquivos no mount point
files = list(Path(mount_path).glob("**/*"))
files_only = [f for f in files if f.is_file()]
mcaps = [f for f in files_only if f.suffix == ".mcap"]

print(f":arrow_up: NAS Upload started: *{drive_name}*")
print(f"• Total de arquivos encontrados: {len(files_only)}")
print(f"• Arquivos .mcap detectados: {len(mcaps)}")
print("-" * 65)

# Simulação de progresso
print("Enviando dados para LocalStack/S3 (Mock)...")
time.sleep(2)

print("-" * 65)
print(f":white_check_mark: NAS Upload Finished: *{drive_name}*")
print(f"Status: Sucesso (100% concluído)")
print(f"Arquivos processados: {len(files_only)}/{len(files_only)}")
print("=" * 65 + "\n")

sys.exit(0)