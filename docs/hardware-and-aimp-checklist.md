# Чеклист железа, Windows и AIMP

Эталонная конфигурация для связки **Beyerdynamic DT 990 Pro (250 Ω) + Steinberg UR22C**.

## 1. Steinberg UR22C (железо и драйвер)
* **Ручка `MIX` (`INPUT ↔ DAW`)** на передней панели: **строго до упора вправо в `DAW`** (в положении на 12 часов теряется ~6 дБ громкости).
* **Кнопка `MONO`**: выключена.
* **Питание / USB**: прямое подключение в **USB 3.0 Root Hub** (без пассивных хабов), либо внешнее питание `5V DC` micro-USB с переключателем сзади в `5V DC`.
* **Yamaha Steinberg USB Driver**:
  * Частота: **`48 000 Hz`** (`24-bit` в Windows).
  * Буфер: `512` сэмплов (`LatencyMode = Standard/Stable`).
  * **Почему НЕ `96 000 Hz`:** YouTube (Opus), игры, Discord и фильмы нативно работают в `48 kHz`. При переходе на `96 kHz` слышимого качества до 20 кГц не прибавляется (теорема Котельникова–Найквиста), а драйвер UR22C создаёт в Windows новый endpoint (`wave172f00960000`), из-за чего отваливается привязка Equalizer APO.
* **`dspMixFx_UR-C`**: мастер-фейдер `DAW` на `0 dB`, `Loopback` выключен, лишние FX выключены.

## 2. Windows Sound Settings
* Устройство по умолчанию: **`Line (Steinberg UR22C)`**.
* Формат: **`24 bit, 48000 Hz (Studio Quality)`**.
* Громкость в Windows и в плеере YouTube: **всегда `100%`**. Реальная громкость регулируется только физической ручкой **`PHONES`** на карте.
* **Spatial Sound (Windows Sonic / Dolby)**: выключен.
* **Equalizer APO `DeviceSelector`**: галочка стоит **только** на `Playback devices → Line (Steinberg UR22C)` (после включения обязательно перезагрузить ПК). Если ползунки Peace не меняют звук — `Troubleshooting options → Install as SFX/EFX (experimental)` → перезагрузка.

## 3. AIMP
* `Sound Output → Device`: **`WASAPI: Windows Default`** (именно Shared, НЕ ASIO/Exclusive — чтобы системный Equalizer APO работал одинаково в AIMP и YouTube).
* `Parameters`: **`48000 Hz / 32 Bit / Stereo`** (AIMP автоматически использует ресемплер `SoX-Rate-VHQ` для треков 44.1 kHz).
* `DSP Manager`:
  * `FFTEqualizer`: выкл (`0`)
  * `Normalizer`: выкл (`0`)
  * `TrueBass`: **`0`** (если баса хочется как при `TrueBass 0.25–0.30` — просто включи в Peace пресет **`1B. Open Stage & Deep Bass`**).

## 4. Ограничение железа UR22C (на будущее)
* Встроенный ушной выход UR22C выдаёт всего **15 мВт @ 40 Ω** (~6–7 мВт на 250 Ω) при высоком выходном сопротивлении **~90 Ω**.
* Из-за этого на YouTube (`-14 LUFS`) ручка `PHONES` обычно стоит на `80%+`.
* Сам ЦАП у UR22C чистый и отличный — если когда-нибудь захочется железного апгрейда, достаточно подключить отдельный ушной усилитель (класса *Topping L30 II / SMSL SH-6 / Sabaj A10h / JDS Atom Amp / Schiit Magni*) в задние линейные выходы **`MAIN OUTPUT` (TRS)** карты.
