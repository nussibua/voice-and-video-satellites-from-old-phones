# Kiosk Satellite settings that worked

App: [jxlarrea/kiosk-satellite](https://github.com/jxlarrea/kiosk-satellite). Settings are per device;
the remote API (port 2324) lets you read and patch them (see bottom).

## Audio (tuned over one evening on three different phones)

| Setting | Value | Why |
|---|---|---|
| `audio.mic_capture_mode` | `mic` (raw) | The docs call raw mic right for almost every phone. `voice_communication` did **not** bring Android's own AEC: the app switches those off. Use it only if the mic stays silent. |
| `audio.software_echo_cancellation` | `true` | Required for hands-free intercom. |
| `audio.echo_cancellation_method` | `aec3` | `auto` tries GTCRN first. GTCRN gave **hiss on one phone and feedback ("howling") on another**. AEC3 was clean. |
| `audio.mic_noise_suppression` | `true` | Removed the remaining hiss on intercom calls. Check wake-word reliability afterwards. |
| `audio.mic_gain_db` | `0` (`-3` on the phone that fed back) | A little less gain on the phone with the boomy speaker stopped the loop. |
| `audio.equalizer_*` | bass `-6..-9`, low-mid `-3` | Feedback in small speakers builds up in the bass. The EQ also affects the assistant voice, chimes and music played through the phone speaker. |
| `intercom.volume` | `30-40` | The docs say hands-free works better at lower volume. Lowering this was the single most effective step. |
| `intercom.video` | `false` | Video was encoded on every call although nobody looked at it; on old phones that competes with audio processing. |
| `intercom.talk_mode` | `handsfree` | Push-to-talk never needs AEC and is the safest, but was not acceptable for daily use. |

## Wake word

| Setting | Value | Notes |
|---|---|---|
| `voice.noise_gate` | `false` | **Skips wake-word detection in quiet rooms.** Killed wake-ups on two of three phones. It has no effect on call audio. |
| `voice.seamless_wake` | `true` | No confirmation beep; the assistant listens immediately. |
| `voice.wake_arbitration` | `false` | With 3 phones in earshot, arbitration made wake-ups worse. |
| sensitivity | per phone | Differs by phone (`Slightly` .. `Very`). Tune by room, not globally. |
| `btproxy.enabled` | `true` | Turns each phone into a Bluetooth proxy for HA. |

## Music player

| Setting | Value |
|---|---|
| `sendspin.enabled` / `sendspin.esphome_entities` | `true` |
| `sendspin.sync_offset_ms` | `-75` for a phone grouped with a Mac (AirPlay); measure your own |

## Remote API cheat sheet

```bash
# log in with the remote-API password you set in the app, then use the returned token
TOKEN=$(curl -s -X POST http://<phone>:2324/api/login -H 'Content-Type: application/json' \
        -d '{"password":"<remote-api-password>"}' | jq -r .token)
curl -s -H "Authorization: Bearer $TOKEN" http://<phone>:2324/api/settings        # read
# PATCH needs a FLAT body. A list body returns 200 and is silently ignored!
curl -s -X PATCH -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' \
     -d '{"intercom.volume": 30}' http://<phone>:2324/api/settings
```

`GET /api/settings` also returns the intercom key and the Bluetooth-proxy key. Never paste its raw
output into chats or logs.
