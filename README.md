# Mind Toolkit (Local-First CBT & DBT App)

Cross-platform, offline-first CBT & DBT skills app targeting **Windows, Linux, macOS, and Android**.
All user data (Diary Cards, Thought Records, and Personal Safety Plans) is stored locally in SQLite with zero cloud accounts or telemetry.

## Features
- **SOS / Grounding Mode:** Animated Box (4-4-4-4) & 4-7-8 breathing timer, interactive 5-4-3-2-1 sensory grounding checklist, DBT TIPP cards, one-tap 988 call/text links, and a customizable local Safety Plan.
- **30-Second Diary Card:** 0–5 emotion sliders, DBT/CBT skill tagging, quick notes, and a live 7-day `fl_chart` trend graph.
- **CBT Thought Reframer:** 4-step guided reframing workflow with cognitive distortion chips, optional 0–100 before/after distress rating, and searchable history.
- **Offline Skills & Info Library:** Searchable DBT/CBT reference cards and plain-English psychoeducation (no DSM-5 diagnostic checklists).
- **Local JSON Backup:** Export and import your entire SQLite database as a portable `.json` file to move data between PC and Android.

## Quick Start

This archive contains the complete Flutter app source (`lib/`, `assets/`, `pubspec.yaml`, `build.yaml`, and CI workflow). To generate the native platform runners for your OS without overwriting the source files:

```bash
# 1. Unzip and enter the directory
cd mind_toolkit

# 2. Generate native runners for Windows, Linux, macOS, and Android
flutter create --platforms=windows,linux,macos,android .

# 3. Install dependencies
flutter pub get

# 4. Generate Drift SQLite code (lib/core/database/app_database.g.dart)
dart run build_runner build --delete-conflicting-outputs

# 5. Run on your current device
flutter run
```

## Platform Build Notes
- **Linux:** Ensure `clang`, `cmake`, `ninja-build`, `pkg-config`, `libgtk-3-dev`, and `libsqlite3-dev` are installed (`flutter build linux --release`), or run `./run.sh` to build (if needed) and launch the Linux desktop bundle (`build/linux/x64/release/bundle/mind_toolkit`).
- **Windows:** Requires Visual Studio with the "Desktop development with C++" workload (`flutter build windows`).
- **Android:** Add `<queries>` entries for `tel` and `sms` in `android/app/src/main/AndroidManifest.xml` so `url_launcher` can launch 988 on Android 11+:
  ```xml
  <queries>
    <intent>
      <action android:name="android.intent.action.DIAL" />
      <data android:scheme="tel" />
    </intent>
    <intent>
      <action android:name="android.intent.action.SENDTO" />
      <data android:scheme="sms" />
    </intent>
  </queries>
  ```
- **macOS:** Use the included `.github/workflows/release.yml` on GitHub Actions (`macos-latest`) to build `.dmg` / `.app` bundles without needing local Apple hardware.


## Optional Local LLM Companion (Off by Default)
Mind Toolkit includes an opt-in local LLM client (`lib/core/llm/local_llm_service.dart`) using Dart's built-in `HttpClient` (no extra dependencies), with first-class **LM Studio** and **Ollama** integration plus OpenAI-compatible servers (`llama-server`, vLLM).
- Open **Settings (gear icon)** → toggle **Local LLM Companion**.
- **Auto-Detection & Loaded Model Priority:** On opening Settings (or tapping **Detect Local Servers**), Mind Toolkit probes LM Studio (`:1234` via `/api/v0/models`) and Ollama (`:11434` via `/api/tags` + `/api/ps`), showing online status, loaded-model badges, parameter size / quantization metadata, and filtering out embedding models. Both fall back to `GET /v1/models` if needed, and `/v1` is appended automatically if omitted from a base URL.
- **Presets & Custom Endpoints:** Pick **LM Studio (`:1234`)**, **Ollama (`:11434`)**, **llama-server (`:8080`)**, or **Custom** (e.g., a LAN or Tailscale IP like `http://100.x.y.z:1234/v1`), pick any discovered model from the full scrollable dropdown, and verify end-to-end generation with **Test Prompt**.
- **Reasoning Model Handling:** Automatically strips `<think>...</think>` and `<thought>...</thought>` blocks (and unclosed thinking tails) and uses a 1024-token / 90s budget so reasoning models can finish their final response cleanly.
- **Thought Reframer & 7-Day Diary Reflection:** In the **Thought Reframer**, tap **Brainstorm** for 2–3 grounded alternative perspectives and an evidence-checking question. In the **Diary Card**, tap **Reflect (Local LLM)** in the 7-Day Emotion Trend section for a concise pattern summary and DBT/CBT skill suggestions. Crisis keywords in thoughts or diary notes automatically pause AI generation and direct to the **SOS / 988** screen.

## Disclaimer
Mind Toolkit is a self-guided wellness and educational skills tool. It is not medical advice, therapy, or a diagnostic instrument.
