# Notes for Claude

This project makes short Ward Wise videos that rank Chicago's 50 wards. Read `README.md` for the folder layout and episode file fields.

## First time on a new computer

If `renderer/node_modules` is missing, or `ffmpeg`, `node` or `uv` is not installed, run `./setup.sh` before anything else. It is safe to run again.

- It may stop to install Homebrew, which asks for the Mac password. You cannot type that. Ask the user to run this in the prompt themselves, then run `./setup.sh` again:
  `! /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"`
- The first run takes about 10 minutes (hidden Chrome, the song, the AI voice model).

To check the setup, run `renderer/make_video.sh episodes/walking-safety.json` and point the user to `output/walking-safety/walking-safety.mp4`.

## When the user asks for an episode

Follow every step in `PROMPT.md` below the line, with the topic the user gave. If they gave none, pick the highest-ranked unmade topic in `data/topics.md`. Keep its two stops: show the numbers and a fairness caveat before writing copy, and show the voice script and cues before rendering.

## Talking to the user

Users may not code. Use plain English, say where the finished video is, and open the output folder for them (`open output/<slug>`) when the video is done.
