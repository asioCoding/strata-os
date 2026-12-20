#!/usr/bin/env bash
set -euo pipefail

ISO_PATH="${1:-}"
if [[ -z "${ISO_PATH}" || ! -f "${ISO_PATH}" ]]; then
  ISO_PATH="$(find out -maxdepth 1 -type f -name 'strataos-*.iso' 2>/dev/null | head -n 1 || true)"
fi

if [[ -z "${ISO_PATH}" || ! -f "${ISO_PATH}" ]]; then
  echo "usage: ./scripts/test-qemu.sh <path-to-strataos.iso>" >&2
  exit 1
fi

ACCEL_ARGS=("-accel" "tcg")
CPU_MODEL="qemu64"
if [[ -w /dev/kvm ]]; then
  ACCEL_ARGS=("-enable-kvm")
  CPU_MODEL="host"
fi

OVMF_CODE=""
for candidate in   /usr/share/edk2/x64/OVMF_CODE.4m.fd   /usr/share/edk2-ovmf/x64/OVMF_CODE.fd   /usr/share/OVMF/OVMF_CODE.fd; do
  if [[ -f "${candidate}" ]]; then
    OVMF_CODE="${candidate}"
    break
  fi
done

EFI_ARGS=()
if [[ -n "${OVMF_CODE}" ]]; then
  TMP_VARS="/tmp/strataos-ovmf-vars.fd"
  OVMF_VARS_SRC="${OVMF_CODE/CODE/VARS}"
  if [[ -f "${OVMF_VARS_SRC}" ]]; then
    cp "${OVMF_VARS_SRC}" "${TMP_VARS}"
    EFI_ARGS=(
      -drive "if=pflash,format=raw,readonly=on,file=${OVMF_CODE}"
      -drive "if=pflash,format=raw,file=${TMP_VARS}"
    )
  fi
fi

echo "==> Booting ${ISO_PATH} in QEMU (${CPU_MODEL})..."
exec qemu-system-x86_64   -machine q35   "${ACCEL_ARGS[@]}"   -cpu "${CPU_MODEL}"   -smp 4   -m 4096   -vga virtio   -display gtk,gl=off   -device qemu-xhci   -device usb-tablet   -audiodev pa,id=snd0 -device ich9-intel-hda -device hda-duplex,audiodev=snd0   "${EFI_ARGS[@]}"   -cdrom "${ISO_PATH}"   -boot d
