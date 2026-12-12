"""Render or master the app's Mandarin coach recordings, offline."""

import argparse
import re
import wave
from pathlib import Path

import numpy as np
import pyloudnorm
import soundfile as sf
from scipy.signal import butter, sosfilt

ROOT = Path(__file__).resolve().parents[1]
SPEAKERS = {"warm": "Vivian", "calm": "Ryan"}


def prompts():
    source = (ROOT / "lib/movement_guide.dart").read_text(encoding="utf-8")
    enum = re.search(r"enum GuideVoice\s*\{(.*?);", source, re.DOTALL)
    cues = re.findall(r"^\s*(\w+)\('([^']+)'\)", enum[1], re.MULTILINE) if enum else []
    if not cues:
        raise SystemExit("No GuideVoice cues found")
    return cues


def synthesize(directory, pending):
    """Produce draft takes. Pre-edited, named takes are always preferred."""
    import torch
    from qwen_tts import Qwen3TTSModel

    torch.set_num_threads(min(6, torch.get_num_threads()))
    torch.manual_seed(126)
    model = Qwen3TTSModel.from_pretrained(
        str(directory.resolve()), device_map="cpu", dtype=torch.float32,
        attn_implementation="sdpa", local_files_only=True,
    )
    for offset in range(0, len(pending), 8):
        batch = pending[offset:offset + 8]
        waves, rate = model.generate_custom_voice(
            text=[words for _, words, _ in batch],
            speaker=[speaker for _, _, speaker in batch],
            language="Chinese",
            instruct="用自然的语调清晰流畅地朗读这句话。",
            temperature=0.75, subtalker_temperature=0.75,
            max_new_tokens=70, non_streaming_mode=False,
        )
        for (file, _, _), samples in zip(batch, waves, strict=True):
            sf.write(file, samples, rate, subtype="PCM_16")
            print(f"Draft: {file.name}")


def master(file, destination):
    samples, rate = sf.read(file)
    if samples.ndim != 1 or rate != 24000 or not np.isfinite(samples).all():
        raise ValueError(f"{file.name}: expected mono, 24 kHz, finite samples")
    samples = sosfilt(butter(2, 65, "highpass", fs=rate, output="sos"), samples)
    voiced = np.flatnonzero(np.abs(samples) >= 0.003)
    if not voiced.size:
        raise ValueError(f"{file.name}: silent take")

    # Leave space for soft consonants at the start and the end of each cue.
    first = max(0, voiced[0] - round(rate * 0.025))
    last = min(len(samples), voiced[-1] + round(rate * 0.045))
    samples = samples[first:last]
    ramp = np.linspace(0, 1, round(rate * 0.005))
    samples[:len(ramp)] *= ramp
    samples[-len(ramp):] *= ramp[::-1]
    loudness = pyloudnorm.Meter(rate, block_size=0.25).integrated_loudness(samples)
    samples *= 10 ** ((-18 - loudness) / 20)
    samples *= min(1, 0.90 / np.max(np.abs(samples)))

    with wave.open(str(destination), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", ""))
        stream.writeframes(np.rint(samples * 32767).astype("<i2").tobytes())
    return len(samples) / rate


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--model-dir", type=Path, help="Local Qwen3-TTS 1.7B CustomVoice")
    parser.add_argument("--takes", required=True, type=Path, help="Input WAVs and draft cache")
    parser.add_argument("--output", required=True, type=Path, help="Mastered, audition-ready WAVs")
    parser.add_argument("--coach", choices=SPEAKERS)
    args = parser.parse_args()
    if args.takes.resolve() == args.output.resolve():
        parser.error("Keep the original takes separate from mastered audio")
    args.takes.mkdir(parents=True, exist_ok=True)
    args.output.mkdir(parents=True, exist_ok=True)
    tasks = [
        (args.takes / f"guide_{coach}_{cue.lower()}.wav", words, speaker)
        for cue, words in prompts()
        for coach, speaker in SPEAKERS.items()
        if not args.coach or args.coach == coach
    ]
    missing = [task for task in tasks if not task[0].exists()]
    if missing:
        if not args.model_dir:
            parser.error(f"Supply {missing[0][0]} or specify --model-dir to generate drafts")
        synthesize(args.model_dir, missing)
    for source, words, _ in tasks:
        duration = master(source, args.output / source.name)
        print(f"{source.name:34} {duration:.3f}s  {words}")


if __name__ == "__main__":
    main()
