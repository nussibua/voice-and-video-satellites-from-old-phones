# Voice and video satellites from old phones (Home Assistant + Kiosk Satellite)

A write-up of a fully local, German-speaking smart-home voice setup built from
**three old Android phones**, with intercom calls between rooms, music/audiobooks/radio
by voice, a local LLM, and a door camera that **wakes the satellite displays on motion**
and answers **"Who was at the door last?"** by voice.

> **A German-language setup.** The household speaks German, so the voice commands, conversation sentences,
> assistant replies, wake-word aliases and speech-recognition tuning in this repo are **German** ("Ruf das Wohnzimmer an",
> "Wer war als letzter an der Haustür?"). The documentation is in English. To use another language, translate the
> sentences in the automations and re-tune wake words and the Whisper `initial_prompt` for it.
>
> This is documentation plus sanitized examples, not a turn-key package.
> Entity names, IPs and people are placeholders (`satellite_living`, `192.168.x.x`, `Person A`).

![Overview of the setup: three phones, one Proxmox mini-PC with Home Assistant, Ollama and Frigate, plus camera and music services](docs/img/architecture.svg)

## What it does

| Feature | How | Doc |
|---|---|---|
| Wake word + local voice assistant | Kiosk Satellite app (microWakeWord) -> ESPHome-style API -> HA Assist, faster-whisper, Piper, Ollama | [05](docs/05-llm-voice.md) |
| Room-to-room intercom ("call the kitchen") | Kiosk Satellite intercom + HA conversation triggers | [03](docs/03-intercom.md) |
| Spotify / Audible / podcasts / radio by voice | Music Assistant, Sendspin player on the phone, Bluetooth receiver | [04](docs/04-music-assistant.md) |
| **Display wakes on door motion** | Frigate -> HA automation -> satellite dashboard view | [06](docs/06-frigate-door-display.md) |
| **"Who was at the door?"** | Frigate events + face recognition + vision LLM description | [06](docs/06-frigate-door-display.md) |
| Backups of satellite settings | REST API + systemd timer | [scripts](scripts/) |

## Hardware in one line

One mini-PC running Proxmox (Ryzen 7, 32 GB RAM, NVMe) with a Home Assistant VM, an Ollama LXC, Frigate in Docker,
plus 3 old Android phones, 1 IP camera and a Bluetooth receiver. Details and measured RAM/disk use:
[Hardware and resources](docs/00-hardware-and-resources.md).

## Start here

0. [Hardware, overall setup, real resource use](docs/00-hardware-and-resources.md)
1. [Architecture](docs/01-architecture.md)
2. [Kiosk Satellite settings that worked](docs/02-kiosk-satellite-settings.md) (audio tuning is the hard part)
3. [Pitfalls](docs/07-pitfalls.md) - read this before you spend an evening on echo or false wake-ups

## Privacy note

Face recognition is biometric data. If you copy the Frigate part, get the consent of everyone
who is recognised, keep the face library and snapshots off the public internet and out of git
(see [`.gitignore`](.gitignore)).

## License

Everything in this repository (documentation, examples, scripts) is under the [MIT License](LICENSE).

**Third-party software is not covered by it.** In particular, the Kiosk Satellite app is licensed
CC BY-NC-ND 4.0 (non-commercial use only), so this guide is meant for private setups. See
[THIRD-PARTY.md](THIRD-PARTY.md).
