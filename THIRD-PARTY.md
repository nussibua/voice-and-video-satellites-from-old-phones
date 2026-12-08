# Third-party software and licenses

This repository contains **only my own documentation, configuration examples and scripts** (MIT, see
[LICENSE](LICENSE)). It does **not** contain any third-party code, app packages (APK), model weights, voices
or face data. The software below is only described and linked.

This is a plain-language overview, **not legal advice**. Check each project's own license before you rely on it.

## Kiosk Satellite - read this first

[jxlarrea/kiosk-satellite](https://github.com/jxlarrea/kiosk-satellite) is licensed under
**CC BY-NC-ND 4.0** (Creative Commons Attribution-NonCommercial-NoDerivatives). It is source-available, not OSI open source.

* **Non-commercial use only.** The README says: "Commercial use of the application and redistribution of modified
  application builds are not permitted." Home use is fine; this guide is therefore for **private, non-commercial setups**.
* **No modified builds may be distributed.** Unmodified copies may be shared with attribution.
* I do not ship the app or its code here. Download it from the project's own releases.
* The settings tables in this repo list setting names and the values that worked for me; they are my own notes.
* Plugin interfaces of the app are separately licensed (Apache-2.0) and have an additional plugin exception; see
  the project's `PLUGIN-EXCEPTION.md`.

## Face recognition (Frigate)

* [Frigate](https://github.com/blakeblackshear/frigate): MIT.
* Frigate's `large` face model is an ArcFace model. Third-party sources state that the widely used InsightFace/ArcFace
  pretrained weights are released for **non-commercial research** only
  ([InsightFace model zoo](https://github.com/deepinsight/insightface/blob/e68b8b076fb11e9f75c87244d234385f0f318181/model_zoo/README.md)).
  Frigate's documentation does not state a license for the weights it downloads. Fine for private use; check before any commercial use.
* Face data is biometric personal data. Keep it local and out of git (see [`.gitignore`](.gitignore)); get consent from
  the people who are recognised.

## Text-to-speech (Piper)

Piper moved from MIT to **GPL-3.0** ([OHF-Voice/piper1-gpl](https://github.com/OHF-Voice/piper1-gpl)). Individual voices
have **their own licenses** ([voices](https://huggingface.co/rhasspy/piper-voices/blob/main/README.md)). This repo ships no voices.

## Others (from memory, not verified for this document)

| Software | License (to my knowledge) |
|---|---|
| Home Assistant | Apache-2.0 |
| Music Assistant | Apache-2.0 |
| Ollama | MIT |
| Whisper / faster-whisper | MIT |
| go2rtc | MIT |
| Qwen3 / Qwen3-VL models | Apache-2.0 (see the model card of the exact model you download) |

## Services

Spotify and Audible are used through Music Assistant. Music Assistant itself warns that the Audible integration is based on
interfaces that are not officially supported and may stop working; use of these services is also subject to their terms
of service. Never put credentials or tokens into this repository.

## Trademarks

Product names (Home Assistant, Frigate, Spotify, Audible, ...) belong to their owners and are used here only to describe
what the setup works with.
