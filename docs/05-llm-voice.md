# Local voice assistant and LLM

* Pipeline: wake word (on phone) -> faster-whisper -> HA Assist (local intents first) -> Ollama (fallback) -> Piper.
* Small models (7-8B): keep tool schemas **flat**, add "answer in one short sentence" to the prompt,
  and for 8B reasoning models send `think: false`.
* A vision model (Qwen3-VL 4B) displaces the voice model from memory. After a vision call, fire an
  event that **pre-warms the voice model** again, otherwise the next voice command is slow.
* Whisper `initial_prompt`: put your device names and typical commands in it. Careful: it biases decoding
  ("dim the light *off*" came from a prompt that listed "light off" right next to "dim").
* "Dim the light" without a percentage is not a built-in sentence; a custom automation
  (`dim` -> 30 %, `brighter` -> 100 %, `off`) acting on the satellite's area (excluding `*_screen` entities) fixed it.
