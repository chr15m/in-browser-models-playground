# browser-ai-demos

A collection of 100% client-side, on-device AI demos running directly in the
browser using WebAssembly and WebGL. No cloud APIs, no backend inference, and no
data leaves the device.

[Setup](#setup) | [Demos](#demos) | [Models](#models) | [Tradeoffs](#tradeoffs)

## Setup

Download the Cactus WASM runtime and pinned model weights:

```bash
chmod +x ./download-needle.sh
./download-needle.sh
```

This populates `vendor/needle/` with the pinned WebAssembly binary, runtime, and
model files (`needle3.cact`, `needle2.cact`, `whistle.cact`).

## Demos

### 1. On-Device Tool Calling (`needle-playground.html`)

Small on-device language models executing structured JSON tool calls directly in
the browser to drive interactive UI widgets (power switch, dial gauge, neon
sign, mood avatar, and audio tone generator).

- **File**: `needle-playground.html` (streamlined) or
  `needle-playground-v2.html` (with model selector and telemetry)
- **Model**: Needle 3 (121M Ladder, ~33.6 MB) or Needle 2 (45M, ~13.7 MB)
- **Runtime**: Cactus WASM engine (`cactus.wasm` + `cactus.js`)
- **Capabilities**: Compiles tool schemas to constrained grammars locally and
  produces deterministic JSON function calls from natural language commands.

### 2. Speech Recognition & Wake Words (`speech-recognition-whistle.html`)

Streaming on-device speech-to-text directly from the microphone.

- **File**: `speech-recognition-whistle.html`
- **Model**: Whistle (~16.9 MB)
- **Runtime**: Cactus WASM engine
- **Capabilities**: Client-side audio resampling to 16 kHz, RMS voice activity
  detection (VAD), interim partial transcripts, word-level timestamps, and wake
  phrase detection (e.g. "hi bot", "Winston").

### 3. Face Recognition & Gaze Detection (`face-api-demo.html`)

Real-time facial detection, 68-point landmark tracking, gaze direction
estimation, and face enrollment.

- **File**: `face-api-demo.html`
- **Model**: TinyFaceDetector, FaceLandmark68Net, and FaceRecognitionNet
- **Runtime**: `@vladmandic/face-api` (TensorFlow.js WebGL backend)
- **Capabilities**: Camera feed selection, yaw and pitch head/gaze orientation
  metrics, 128D face descriptor generation, FNV-1a face hashing, and local face
  matching.

## Models

All weights and runtimes are downloaded to `vendor/needle/` or loaded via CDN:

- **Needle 3 (`needle3.cact`)**: 121M parameter tool-calling model (~33.6 MB).
- **Needle 2 (`needle2.cact`)**: 45M parameter lightweight model (~13.7 MB).
- **Whistle (`whistle.cact`)**: Whisper-derived compact ASR model (~16.9 MB).
- **Cactus Runtime (`cactus.wasm`)**: Standalone WebAssembly inference engine
  for Cactus/Needle models (v4.2.2).
- **Face API Nets**: TinyFaceDetector, Landmark68, and Recognition models loaded
  from CDN.

## Tradeoffs

Running machine learning models directly inside client browser sandboxes has
distinct tradeoffs:

- **Zero Cloud Latency & Privacy**: All inference runs locally. Audio, video,
  and prompts never leave the machine.
- **Initial Download**: First-page load requires fetching model binaries (from
  14 MB up to 34 MB). Subsequent loads can be cached.
- **Client Hardware Dependency**: Performance (tokens/sec and transcription
  latency) depends on client CPU/WASM speed and memory availability.
- **Model Scope**: Highly specialized, compact models are used rather than
  general-purpose large LLMs.
