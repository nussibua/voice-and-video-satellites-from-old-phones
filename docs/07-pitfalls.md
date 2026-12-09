# Pitfalls (the short list)

**Wake word**
* Noise gate on -> phone does not wake in a quiet room. It is *wake-word only*, not a call-audio filter.
* Wake-word arbitration between several phones made things worse; leave it off.
* Wake-word sensitivity: tune per phone/room. A phone woke up on another phone's wake word until fine-tuned.

**Audio / intercom**
* Feedback ("echo") on hands-free calls came from one phone with a boomy speaker. Test **every pair** of
  phones; the culprit is usually a single device.
* Lowest effort fixes first: lower intercom volume, then bass EQ, then a few dB less mic gain.
* GTCRN (AI echo filter) was worse than AEC3 on these old phones.
* Bluetooth speakers for calls add 150-300 ms of delay and make echo cancellation worse.

**Home Assistant**
* Connect the phones by mDNS hostname, not by DHCP IP.
* `shell_command` runs without a shell: use `bash -c '...'`.
* Editing `.storage/*` files while HA runs is overwritten on restart: stop, edit, start.
* Conversation sentences: a trigger that matches only part of a sentence makes the LLM answer "done" without
  doing anything. Check results (state after delay) before answering.
* HA conversation debug: the WS command `conversation/agent/homeassistant/debug` tests sentence matching without executing it.

**Kiosk Satellite API**
* PATCH with a list body returns 200 and is ignored. Use a flat `{"key": value}` body.
* `GET /api/settings` contains secrets. Never print it.

**LLM**
* A vision model evicts the voice model from RAM -> pre-warm it again after vision calls.
* Short answers: put the limit into the prompt *and* `max_tokens`.

**Voice sentences that "do nothing"**
* A conversation-trigger sentence only matches if the *whole* transcript fits. Whisper sometimes keeps the wake word
  ("Okay Nabu, play radio ...") or a filler word at the start. Allow both as optional words in front of the command,
  e.g. `[so|also|ok|okay] [nabu|jarvis|computer] (play|start) radio {name}`. Each `[...]` group allows only **one** word,
  so use two groups for "okay" + wake word.
* Put names of radio stations, audiobooks etc. into Whisper's word list (not whole sentences, see above).
* Test a sentence without side effects: `conversation.process` with a non-existing name ("start radio Zzyzx") must answer
  "not found"; "no intent match" means the sentence shape itself does not fit.

**Privacy / publishing**
* Before publishing anything from your own setup: replace IPs, hostnames, names, chat ids, tokens, keys;
  start a **fresh repo without history**; scan with `gitleaks`; read every file once.
