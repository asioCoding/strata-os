#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROFILE_DIR="${REPO_ROOT}/archiso"
WORK_DIR="${REPO_ROOT}/work"
OUT_DIR="${REPO_ROOT}/out"

if [[ "${EUID}" -ne 0 ]]; then
  echo "error: scripts/build.sh must be run as root (try: sudo ./scripts/build.sh)" >&2
  exit 1
fi

for cmd in mkarchiso sha256sum; do
  if ! command -v "${cmd}" >/dev/null 2>&1; then
    echo "error: missing required command '${cmd}'. Install archiso first." >&2
    exit 1
  fi
done

if command -v rsvg-convert >/dev/null 2>&1; then
  WALL_SVG="${PROFILE_DIR}/airootfs/etc/skel/.config/strataos/wallpaper.svg"
  WALL_PNG="${PROFILE_DIR}/airootfs/etc/skel/.config/strataos/wallpaper.png"
  if [[ -f "${WALL_SVG}" ]]; then
    rsvg-convert -w 2560 -h 1440 "${WALL_SVG}" -o "${WALL_PNG}"
  fi
fi

chmod +x "${PROFILE_DIR}/airootfs/root/customize_airootfs.sh"
chmod +x "${PROFILE_DIR}/airootfs/usr/local/bin/osctl"

echo "==> Cleaning previous build work directory..."
rm -rf "${WORK_DIR}"
mkdir -p "${WORK_DIR}" "${OUT_DIR}"

echo "==> Building StrataOS ISO via mkarchiso..."
mkarchiso -v -w "${WORK_DIR}" -o "${OUT_DIR}" "${PROFILE_DIR}"

ISO_FILE="$(find "${OUT_DIR}" -maxdepth 1 -type f -name 'strataos-*.iso' -printf '%T@ %p
' | sort -nr | head -n 1 | cut -d' ' -f2-)"
if [[ -z "${ISO_FILE}" ]]; then
  echo "error: mkarchiso completed but no ISO was found in ${OUT_DIR}" >&2
  exit 1
fi

ISO_NAME="$(basename "${ISO_FILE}")"
(cd "${OUT_DIR}" && sha256sum "${ISO_NAME}" > SHA256SUMS)

echo "==> Build complete:"
echo "    ISO:      ${ISO_FILE}"
echo "    Checksum: ${OUT_DIR}/SHA256SUMS"
cat "${OUT_DIR}/SHA256SUMS"
