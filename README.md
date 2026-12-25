# DT 990 Pro (250 Ω) + Steinberg UR22C — Personal Audio Setup

Готовый портативный набор пресетов **Equalizer APO + Peace GUI**, PowerShell-скриптов установки/верификации и шпаргалок по настройке звука под связку **Beyerdynamic DT 990 Pro (250 Ohm) + Steinberg UR22C** (и универсальные принципы под любой ПК/ОС).

## Быстрый старт на новом Windows-ПК

```powershell
git clone https://github.com/Yokhan/dt990-audio-setup.git
cd dt990-audio-setup
powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1
```

Что делает `setup.ps1`:
1. Если `Equalizer APO` / `Peace GUI` ещё не установлены — скачивает официальные установщики с SourceForge в `downloads\` и подсказывает точные шаги установки (`DeviceSelector` → выбрать карту → перезагрузка).
2. Копирует все 5 пресетов из `presets\peace\` напрямую в `C:\Program Files\EqualizerAPO\config\`.
3. Активирует главный пресет **`DT990 - 1. Open Stage & Punch (MAIN)`** (или можно передать `-DefaultPreset DeepBass` для `1B`).
4. Запускает `scripts\verify-audio.ps1` и проверяет через родной `Benchmark.exe` от Equalizer APO, что **ноль ошибок и ноль клиппинга** (`peak <= -0.04 dB`).

---

## Пресеты (и когда какой включать)

| Пресет | PreAmp | Назначение |
| :--- | :---: | :--- |
| **`DT990 - 1. Open Stage & Punch (MAIN)`** | `-3.5 dB` | **Базовый на каждый день (AIMP + YouTube + игры).** Сохраняет 100% открытой сцены и воздуха DT 990 Pro (`10–20 kHz` не тронуты), убирает мутность (`175 Hz -1.5 dB`), добавляет упругий саббас (`80 Hz +3.5 dB`) и хирургически режет только резкую «пилу» `5.9 / 8.3 kHz`. |
| **`DT990 - 1B. Open Stage & Deep Bass`** | `-5.5 dB` | **Сочный бас под настроение** (эквивалент AIMP `TrueBass 0.25–0.30`, но чище и на всю систему — работает и в YouTube, и в AIMP). `90 Hz +5.5 dB`, чистка `180 Hz -1.8 dB`, сцена полностью открыта. |
| **`DT990 - 2. YouTube Smooth & Loud`** | `-2.5 dB` | **Максимум громкости (+4.2 dB к Harman)** для тихих видео/стримов/подкастов на слабом ушном выходе UR22C + мягче сжатые верха Opus без эффекта «бочки». |
| **`DT990 - 3. Studio Balanced (Harman Lite)`** | `-4.2 dB` | **Сбалансированная студийная середина (~55% от Harman):** теплее и ровнее, но без одеяла на верхах. |
| **`DT990 - 4. Oratory1990 Strict Harman`** | `-6.7 dB` | **Официальный строгий AutoEq / Oratory1990** — референс для A/B сравнения (тёмный/ровный, сильно режет `10 kHz`). |

> Все пресеты также продублированы в универсальном текстовом формате [`presets/apo-txt/`](presets/apo-txt/) — их можно импортировать на **macOS** (*eqMac / SoundSource*), **Linux** (*EasyEffects / PipeWire*) и **Android** (*Wavelet / Poweramp Equalizer*).

---

## Синхронизация и проверка на рабочем ПК

* **Синхронизировать пресеты из репо → в Peace:**
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\scripts\sync-presets.ps1
  ```
* **Забрать свои подкрученные в Peace пресеты обратно в репо (перед `git commit`):**
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\scripts\sync-presets.ps1 -Pull
  ```
* **Проверить тракт, APO-хуки и отсутствие клиппинга:**
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\scripts\verify-audio.ps1
  ```

---

## Документация и чеклисты

* [Принципы «моего вкуса» — как настроить любые наушники без «бочки»](docs/sound-taste-principles.md)
* [Чеклист железа (UR22C + DT 990 Pro 250 Ω), Windows 24-bit/48 kHz и AIMP](docs/hardware-and-aimp-checklist.md)
