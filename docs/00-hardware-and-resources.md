# Hardware, overall setup and real-world resource use

Everything runs at home on **one small Proxmox box**. Numbers below were measured on the running
system (December 2026). "Estimate" marks values I derived but did not test.

## Overall setup

```
 Proxmox VE on ONE mini-PC (Ryzen 7 255, Radeon 780M iGPU, 32 GB RAM, NVMe)
 +-----------------------------------------------------------------------+
 | VM   Home Assistant OS: core, Assist, MQTT                            |
 |        apps: Whisper, Piper, Music Assistant                          |
 | LXC  Ollama: qwen3:8b (voice), qwen3-vl:4b (vision), Vulkan on iGPU   |
 | LXC  voice satellite for the server room (USB microphone, optional)  |
 | Docker on the host: Frigate + go2rtc, face recognition, VAAPI iGPU    |
 +-----------------------------------------------------------------------+
 3 old Android phones (Kiosk Satellite) | 1 IP camera (RTSP) | 1 BT receiver
```

The same host also runs unrelated services (NAS, photo library, DNS, backups). Their usage is **not**
included in the figures below; only the parts of this project are.

## Hardware used

| Role | Device |
|---|---|
| Server | Minisforum N5 Air (AMD Ryzen 7 255, Radeon 780M iGPU, 32 GB RAM, NVMe system pool) |
| LLM acceleration | the iGPU through **Vulkan** (ROCm is not an option for this iGPU); BIOS iGPU memory 2 GB, the rest comes from shared memory (GTT, ~15 GB visible) |
| Satellites | Poco X3 NFC (Android 12), Poco X4 Pro (Android 13), Le Max 2 on LegionOS (Android 13); always on power |
| Camera | Wi-Fi/Ethernet IP camera with RTSP (Tapo class), 2304x1296 |
| Music output | **optional:** a Bluetooth receiver (hooked to existing speakers/amp) **or a plain Bluetooth speaker** paired to the satellite phone; a Mac for AirPlay in a second room. Without either, music plays from the phone's small speaker, which is fine for voice but thin for music. |
| Server-room satellite (optional) | USB microphone on the host passed to an LXC |

## Real-world resource use (project parts only)

| Component | RAM (measured) | Disk (measured) | Notes |
|---|---|---|---|
| Home Assistant VM | **3.7 GB used of 5.9 GB** | 32 GB virtual disk, ~20 GB used (incl. apps and backups) | |
| - Whisper app (STT) | ~1.4 GB | model files | the largest app |
| - Piper app (TTS) | ~0.5 GB | small | |
| - Music Assistant app | ~0.5 GB | small cache | |
| Ollama LXC | **1.2 GB** idle process + the model | models **13.2 GB** (3 models) | see below |
| - `qwen3:8b` (voice) | **5.6 GB** loaded (8192 ctx), 100 % on the iGPU | 5.2 GB | stays loaded (`keep_alive -1`) |
| - `qwen3-vl:4b` (vision) | ~3.3 GB when loaded | 3.3 GB | loads on demand and evicts the voice model on small setups |
| Frigate (Docker) | **1.5 GB** typical (3 GB limit) | **~6.4 GB** for 30 days: 4.8 GB recordings + 1.6 GB clips | 1 camera, motion-only retention 30 days; face recognition `large` needs headroom |
| go2rtc | ~10 MB | none | |
| Voice-satellite LXC | ~180 MB (512 MB limit) | 1.8 GB | |
| Satellite phones | n/a | n/a | the app runs on old phones; they are not the bottleneck |

**Sum for the voice + vision + camera parts: roughly 13-14 GB RAM and ~35 GB disk** (of which 13 GB
are model files). The Ollama box is the only part that needs real hardware.

## Minimum to recommended

| | Minimum (estimate) | Recommended (what I run) |
|---|---|---|
| CPU | 4 cores, x86-64 | 8 cores / 16 threads |
| RAM | **16 GB** if you accept no vision model and a smaller voice model (3-4B) | **32 GB** (voice 8B always loaded + vision on demand + Frigate + HA) |
| LLM | CPU only: works but a voice answer takes many seconds | iGPU (Vulkan) or a GPU with >= 8 GB VRAM |
| Disk | 128 GB SSD | **NVMe 500 GB+**, models and Frigate recordings on SSD |
| Phones | any Android phone that runs the app on a stable Wi-Fi (I used Android 12-13; older versions untested) | one per room, on power |
| Network | Wi-Fi 5 | wired server, phones on a stable 2.4/5 GHz Wi-Fi with fixed DHCP leases |

## What I learned about sizing

* **Put model files on an SSD.** The first load of an 8B model from a spinning disk took 50-60 s and made the
  voice pipeline time out. On NVMe it is quick.
* **Keep the voice model resident.** A cold voice request took ~45 s in my setup; HA warms the model after start
  and after every vision call.
* **Page cache counts as "used" for Ollama.** Reading a second model's GGUF filled the cache and pushed out the
  voice model. A small timer that drops the container's page cache fixed it; adding more RAM did not.
* **Do not run heavy extra jobs inside the Frigate container** (face mining was OOM-killed three times at a 3 GB limit).
  Use a separate, memory-limited container.
* **A memory guard is worth it:** the Home Assistant VM was OOM-killed once on a host that was too full. Since then
  a small service unloads all models when host free memory drops under ~3 GB, and the VM is protected by a hook script.
* The Home Assistant VM sits at ~64 % RAM with Whisper, Piper and Music Assistant; **6 GB is the practical minimum** for it.
* iGPU: VAAPI for Frigate video decoding and Vulkan for the LLM at the same time worked without trouble.
