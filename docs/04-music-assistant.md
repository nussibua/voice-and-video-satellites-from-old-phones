# Music, audiobooks, radio by voice

* **Music Assistant** as HA app. Providers: Spotify (Premium), Audible, built-in radio / podcasts.
* Each phone is a **Sendspin** player. **Optional:** pair a Bluetooth receiver (on existing speakers) or a simple
  Bluetooth speaker to the phone, so music does not come from the tiny phone speaker. **Caution:** Android sends *all* audio to a connected Bluetooth
  device by default, so the assistant voice and intercom calls came out of the Bluetooth speaker too (observed on a phone
  paired to a receiver). Bluetooth adds 150-300 ms of delay, which is bad for calls and for echo cancellation.
  The app has a `Speaker device` setting (`audio.speaker_device`, "output for Voice Satellite sounds; media playback
  follows the system route"); selecting the phone's built-in speaker there is the intended way to keep voice on the
  phone. Whether it also covers intercom calls is not documented - test it.
* Groups ("kitchen + living") need a **sync offset** per player (negative ms for the faster one).
* Radio stations: add the stream URLs to the MA library through the MA API (`music/library/add_item`),
  then they are found by voice. A long-lived MA access token is needed; keep it in a secrets file, never in git.

Example: [`homeassistant/automations/music_by_voice.yaml`](../homeassistant/automations/music_by_voice.yaml)

Lessons:

* **Spotify rate-limits MA** hard right after setup (HTTP 429, retries ~30 s). A voice command that waits
  for `music_assistant.play_media` then feels frozen. Fix: answer immediately and start playback through an
  **event handled by a second automation** (`mode: restart`). Long-term fix: your own Spotify developer client ID.
* Search **across media types** (playlist first). "80s playlist" was searched as an *artist* and found nothing.
* Verify success (player state `playing` after a delay) instead of always answering "done".
* Audible: tick *sync audiobooks* **and** pick the right marketplace/locale, otherwise the library stays empty.
* Assistant volume vs. media volume: TTS was twice as loud as the podcast; set the assistant volume
  (`number.<phone>_assistant_volume`) to ~70.
