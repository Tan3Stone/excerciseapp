"""Render the app's Mandarin cues using a local sherpa-onnx Kokoro model."""

import argparse
import re
import wave
from pathlib import Path

import numpy as np
import sherpa_onnx

ROOT = Path(__file__).resolve().parents[1]


def prompts():
    source = (ROOT / "lib/movement_guide.dart").read_text(encoding="utf-8")
    enum = re.search(r"enum GuideVoice\s*\{(.*?);", source, re.DOTALL)
    cues = re.findall(r"^\s*(\w+)\('([^']+)'\)", enum[1], re.MULTILINE) if enum else []
    if not cues:
        raise SystemExit("No GuideVoice cues found")
    return cues


def load_model(directory):
    model = sherpa_onnx.OfflineTtsKokoroModelConfig(
        model=str(directory / "model.int8.onnx"),
        voices=str(directory / "voices.bin"),
        tokens=str(directory / "tokens.txt"),
        lexicon=",".join(
            str(directory / file) for file in ("lexicon-us-en.txt", "lexicon-zh.txt")
        ),
        data_dir=str(directory / "espeak-ng-data"),
    )
    config = sherpa_onnx.OfflineTtsConfig(
        model=sherpa_onnx.OfflineTtsModelConfig(
            kokoro=model, num_threads=2, provider="cpu"
        ),
        silence_scale=0.2,
    )
    if not config.validate():
        raise SystemExit(f"Invalid Kokoro model directory: {directory}")
    return sherpa_onnx.OfflineTts(config)


def write_cue(file, audio):
    rate = audio.sample_rate
    samples = np.array(audio.samples, dtype=np.float32)
    voiced = np.flatnonzero(np.abs(samples) >= 0.0045)
    if not voiced.size:
        raise ValueError(f"{file.name} has no speech")

    # Keep a short margin around the speech so words start on cue.
    first = max(0, voiced[0] - round(rate * 0.02))
    last = min(samples.size, voiced[-1] + round(rate * 0.035))
    samples = samples[first:last]
    peak = np.max(np.abs(samples))
    rms = np.sqrt(np.mean(samples**2))
    samples *= min(0.86 / peak, 0.16 / rms)
    fade = min(round(rate * 0.006), samples.size // 2)
    ramp = np.linspace(0, 1, fade)
    samples[:fade] *= ramp
    samples[-fade:] *= ramp[::-1]

    with wave.open(str(file), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", ""))
        stream.writeframes((samples * 32767).astype("<i2").tobytes())
    return samples.size / rate


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--model-dir", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--speaker", type=int, default=36)
    args = parser.parse_args()

    engine = load_model(args.model_dir.resolve())
    if not 0 <= args.speaker < engine.num_speakers:
        parser.error(f"--speaker must be between 0 and {engine.num_speakers - 1}")

    args.output.mkdir(parents=True, exist_ok=True)
    for cue, words in prompts():
        audio = engine.generate(words, sid=args.speaker, speed=1.0)
        file = args.output / f"guide_{cue.lower()}.wav"
        duration = write_cue(file, audio)
        print(f"{file.name:30} {duration:.3f}s  {words}")


if __name__ == "__main__":
    main()
