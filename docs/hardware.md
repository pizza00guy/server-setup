# Hardware Setup (ASRock 990FX + R9 390)

## Parts

| Part | Model | Key Specs |
|---|---|---|
| Motherboard | ASRock Fatal1ty 990FX Killer | AM3+, ATX 305x244mm, 4x DDR3, PCIe 2.0 x16 |
| GPU | MSI R9 390 Gaming 8G | 277x129x51mm, 3 slots, 8GB GDDR5, ~275W TDP |
| PSU | be quiet! Pure Power 10 CM (modular) | 160x150x86mm, ATX, modular cables |
| CPU Cooler | Scythe Mugen 3/4 (tower) | ~160mm tall |

## Compatibility Check

### GPU vs Motherboard
- R9 390 is PCIe 3.0 x16; 990FX has PCIe 2.0 x16. Backward compatible, but bandwidth halved. For a server (no gaming), this is fine.
- GPU is 277mm long. Check your case supports cards >= 280mm.
- GPU is 3 slots thick. Blocks the slot below it on the motherboard. If you need a second card, plan accordingly.
- R9 390 draws ~275W. With an FX CPU (~125W) + system, total ~450W. A 500W PSU is the minimum; 600W+ is safer.

### Cooler vs Case
- Cooler is ~160mm tall. Your case must have >= 165mm CPU cooler clearance.
- Tower cooler blows toward the rear exhaust. Make sure the case has a rear fan.

### PSU vs Case
- Standard ATX size (160x150x86mm). Fits any ATX case.
- Modular cables: only plug in what you need. Improves airflow.

### Motherboard vs Case
- ATX form factor (305x244mm). Needs a standard ATX case.

## Power Budget

| Component | Est. Wattage |
|---|---|
| AMD FX CPU (8-core) | ~125W |
| MSI R9 390 | ~275W |
| Motherboard + RAM + SSD | ~50W |
| Fans + misc | ~25W |
| **Total (load)** | **~475W** |
| **Recommended PSU** | **550W+ (600W ideal)** |

If your Pure Power 10 is 400W or 500W, consider upgrading. Check the label on the PSU.

## Thermal Considerations

- FX CPUs run hot. The Scythe Mugen 3/4 handles ~160W TDP. Fine for FX-8350 (125W) with headroom.
- R9 390 runs hot under load (~80-90C). Ensure good case airflow: front intake + rear exhaust minimum.
- Server runs 24/7. Consider undervolting the CPU and setting a lower power limit on the GPU.

## GPU Usage on Server

The R9 390 has 8GB VRAM. Options:

1. **Remove the GPU entirely** (recommended for pure server). Saves ~275W + heat. Use onboard/integrated or a cheap display adapter for console access.
2. **Keep for compute** (Ollama, ROCm). Warning: AMD ROCm support for Hawaii (R9 390 / Grenada) is deprecated. It may not work with modern ROCm. Test before relying on it.
3. **Keep as display output** for local console. Wastes power.

**Recommendation:** If you do not need local AI inference, remove the GPU. If you want local AI, test ROCm first; if it fails, use CPU-only inference (slow) or a cloud API.

## RAM

- 990FX supports DDR3 up to 32GB (4 slots, 8GB each).
- For a low-RAM server: 8GB is enough. 16GB gives headroom.
- DDR3 is cheap and plentiful. ECC is not supported on consumer 990FX boards.

## Storage

- 990FX has 6x SATA 6Gb/s. No native NVMe/M.2.
- Use a SATA SSD for the OS (20GB+). Add a second SSD for data/backups.
- If you need NVMe, use a PCIe adapter card (but it takes a slot).

## Optimization Notes

1. **CPU governor**: Set to `ondemand` or `powersave` for server use. Saves power and heat.
2. **Cool'n'Quiet**: Enable in BIOS. Reduces CPU power when idle.
3. **GPU power management**: If keeping the GPU, set a power limit and enable power saving.
4. **Disable unused services**: Bluetooth, CUPS, etc. (already in 07-tuning.sh).
5. **Fan curves**: Set a reasonable fan curve in BIOS. Server fans can be quieter at low load.
6. **Swap**: 2GB swap on SSD. Already configured.
7. **IOMMU**: Enable in BIOS if you plan to pass through the GPU to a VM (VFIO). Otherwise disable for slight performance gain.