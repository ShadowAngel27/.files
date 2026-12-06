#!/usr/bin/env bash
# Waybar module: NVIDIA GPU usage, temperature and VRAM. Hidden when there is no NVIDIA GPU.

# Find the NVIDIA GPU on the PCI bus (vendor 0x10de, display class 0x03xxxx)
dev=""
for d in /sys/bus/pci/devices/*; do
    [[ "$(cat "$d/vendor" 2>/dev/null)" == "0x10de" ]] || continue
    [[ "$(cat "$d/class" 2>/dev/null)" == 0x03* ]] || continue
    dev="$d"
    break
done
if [[ -z "$dev" ]]; then
    printf '{"text":""}\n'
    exit 0
fi

if ! command -v nvidia-smi &>/dev/null; then
    printf '{"text":"NV N/A","tooltip":"nvidia-smi not found","class":"normal"}\n'
    exit 0
fi

# If the GPU is asleep, do not wake it up by calling nvidia-smi
if [[ "$(cat "$dev/power/runtime_status" 2>/dev/null)" == "suspended" ]]; then
    printf '{"text":"NV sleep","tooltip":"NVIDIA GPU is asleep (saving battery)","class":"normal"}\n'
    exit 0
fi

# usage, temperature, VRAM used (MiB), VRAM total (MiB), name (last, because it contains spaces)
IFS=, read -r usage temp vram_used vram_total name < <(
    nvidia-smi --query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total,name \
               --format=csv,noheader,nounits 2>/dev/null | sed 's/, */,/g'
)
if [[ -z "$usage" ]]; then
    printf '{"text":"NV N/A","tooltip":"nvidia-smi failed","class":"normal"}\n'
    exit 0
fi

class="normal"
if [[ -n "$temp" && "$temp" -ge 90 ]]; then
    class="critical"
elif [[ -n "$temp" && "$temp" -ge 75 ]]; then
    class="warning"
fi

vram_used_g=$(awk -v v="$vram_used" 'BEGIN {printf "%.1f", v / 1024}')
vram_total_g=$(awk -v v="$vram_total" 'BEGIN {printf "%.1f", v / 1024}')

printf '{"text":"NV %s%% %s°","tooltip":"%s | Usage: %s%% | Temp: %s°C | VRAM: %s/%sG","class":"%s"}\n' \
    "$usage" "$temp" "$name" "$usage" "$temp" "$vram_used_g" "$vram_total_g" "$class"
