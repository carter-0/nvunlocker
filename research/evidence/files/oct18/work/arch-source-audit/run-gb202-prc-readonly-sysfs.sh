#!/usr/bin/env bash
set -euo pipefail

# Safely brackets gb202_prc_readonly.py with a per-device NVIDIA-driver
# unbind/rebind.  It never calls the write-capable gpu-admin-tools CLI.

if [[ $EUID -ne 0 ]]; then
    echo "run as root (sudo preserves neither BDF nor GPU_ADMIN_TOOLS_DIR by default)" >&2
    exit 64
fi

BDF=${BDF:-}
if [[ ! $BDF =~ ^[0-9a-fA-F]{4}:[0-9a-fA-F]{2}:[0-1][0-9a-fA-F]\.[0-7]$ ]]; then
    echo "set BDF to the full GPU address, for example BDF=0000:01:00.0" >&2
    exit 64
fi
BDF=${BDF,,}

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
PROBE=$SCRIPT_DIR/gb202_prc_readonly.py
DEV=/sys/bus/pci/devices/$BDF

if [[ ! -d $DEV ]]; then
    echo "PCI device $BDF does not exist" >&2
    exit 66
fi

read_hex() { printf '%x' "$(( $(<"$1") ))"; }
[[ $(read_hex "$DEV/vendor") == 10de ]] || { echo "vendor gate failed" >&2; exit 65; }
[[ $(read_hex "$DEV/device") == 2b85 ]] || { echo "device gate failed" >&2; exit 65; }
[[ $(read_hex "$DEV/subsystem_vendor") == 1043 ]] || { echo "subsystem-vendor gate failed" >&2; exit 65; }
[[ $(read_hex "$DEV/subsystem_device") == 89e3 ]] || { echo "subsystem-device gate failed" >&2; exit 65; }

if [[ ! -L $DEV/driver ]]; then
    echo "$BDF is already unbound; rebind it manually before using this lifecycle helper" >&2
    exit 65
fi
ORIGINAL_DRIVER=$(basename -- "$(readlink -f -- "$DEV/driver")")
if [[ $ORIGINAL_DRIVER != nvidia ]]; then
    echo "$BDF is bound to $ORIGINAL_DRIVER, expected nvidia" >&2
    exit 65
fi

ORIGINAL_POWER=
if [[ -r $DEV/power/control ]]; then
    ORIGINAL_POWER=$(<"$DEV/power/control")
    printf '%s\n' on > "$DEV/power/control"
fi

UNBOUND=0
recover() {
    local status=$?
    trap - EXIT INT TERM

    if [[ $UNBOUND -eq 1 && ! -L $DEV/driver ]]; then
        modprobe "$ORIGINAL_DRIVER" || true
        printf '%s\n' "$BDF" > /sys/bus/pci/drivers_probe || true
    fi
    if [[ $UNBOUND -eq 1 ]]; then
        local now=unbound
        [[ -L $DEV/driver ]] && now=$(basename -- "$(readlink -f -- "$DEV/driver")")
        if [[ $now != "$ORIGINAL_DRIVER" ]]; then
            echo "RECOVERY REQUIRED: $BDF is $now; run:" >&2
            echo "  sudo modprobe $ORIGINAL_DRIVER" >&2
            echo "  echo $BDF | sudo tee /sys/bus/pci/drivers_probe" >&2
            status=70
        fi
    fi
    if [[ -n $ORIGINAL_POWER && -w $DEV/power/control ]]; then
        printf '%s\n' "$ORIGINAL_POWER" > "$DEV/power/control" || true
    fi
    exit "$status"
}
trap recover EXIT INT TERM

# A successful unbind requires callers to have stopped CUDA jobs and display
# users first.  We deliberately do not kill processes or unload modules here.
printf '%s\n' "$BDF" > "$DEV/driver/unbind"
UNBOUND=1
if [[ -L $DEV/driver ]]; then
    echo "unbind did not detach $BDF" >&2
    exit 69
fi

python3 "$PROBE" \
    --bdf "$BDF" \
    --mmio-access-type sysfs \
    "$@"
