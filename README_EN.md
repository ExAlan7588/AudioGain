<h1 align="center">Audio Volume Gain Tool</h1>

<p align="center">
  <a href="README.md">中文</a> | <strong>英文</strong>
</p>

A Windows batch + PowerShell tool that applies a dB volume gain to every audio file under `Target`, writes the results to `Output`, and reports whether the post-gain peak exceeds 0 dBFS (clipping).

## Features

- Applies a specified dB gain to all supported audio files under `Target`, including subfolders (relative paths are preserved in `Output`)
- Measures the post-gain peak in dBFS using FFmpeg `volume` + `astats`; files peaking above 0 dBFS are marked as clipped and listed in the summary
- In interactive mode, positive gains are pre-checked by scanning source peaks in `Target`; if any file is predicted to exceed 0 dBFS, the affected files and projected peaks are listed and you are asked whether to continue (defaults to No, changing nothing)
- Preserves format quality: lossless formats stay lossless, lossy formats are re-encoded with high-quality settings
- Writes to a temporary file before moving it into place, so failed conversions leave no partial files and never overwrite originals in `Target`
- Interactive panel with **single-key selection (1 / 2 / 3 / 4 / 0) — no Enter required**
- Option 4 switches the interface language instantly (中文 ↔ English), including the panel, prompts, summaries, and error messages
- Automatically creates the `Target` and `Output` folders on startup
- CLI mode: `AudioGain.cmd -Db 6`

## Folders and paths

`Target` and `Output` are fixed to the folder containing `AudioGain.cmd` (and `AudioGain.ps1`), regardless of the working directory:

```
AudioGain/
├─ AudioGain.cmd
├─ AudioGain.ps1
├─ Target/   ← put source audio files here (subfolders allowed)
└─ Output/   ← converted files are written here
```

- Missing `Target` / `Output` folders are created automatically when the tool starts
- The subfolder structure inside `Target` is mirrored to `Output`
- Advanced CLI usage can override the defaults with `-TargetDir` and `-OutputDir`

## Interactive menu

| Key | Action |
|---|---|
| `1` | Apply volume gain (enter dB, output to `Output`) |
| `2` | View the `Target` audio file list |
| `3` | Open the `Output` folder |
| `4` | Switch language (中文 ↔ English) |
| `0` / `Q` | Exit |

- **Menu options react to a single key press; Enter is not required**
- Only text inputs such as the dB value and overwrite confirmation (`y/N`) require Enter
- "Press any key to return" also accepts any key
- When `Output` already contains files, interactive mode asks before overwriting; answering `n` changes nothing
- Language selection lasts for the current session only; the tool starts in Chinese next time

## Command-line mode

```bat
AudioGain.cmd -Db 6
```

- Applies +6 dB to `Target`, writes to `Output`; exit code 0 means all files succeeded, 1 means some failed
- Negative values lower the volume: `AudioGain.cmd -Db -3.5`
- Optional parameters: `-TargetDir "path"`, `-OutputDir "path"`
- CLI mode does not ask for overwrite confirmation; existing output files are overwritten

## Usage

1. Prepare FFmpeg (either way): place `ffmpeg.exe` and `ffprobe.exe` next to `AudioGain.cmd`, or install FFmpeg and add its `bin` folder to the system PATH
2. Put audio files into `Target` (subfolders are supported)
3. Double-click `AudioGain.cmd`
4. Press `1`, enter the desired dB value, and press Enter
5. Check the results in `Output`

## Requirements

- Windows (tested with Windows PowerShell 5.1)
- FFmpeg with both `ffmpeg.exe` and `ffprobe.exe`, either way:
  1. **No setup (recommended)**: place `ffmpeg.exe` and `ffprobe.exe` directly next to `AudioGain.cmd`; the script checks this folder first
  2. Install FFmpeg and add its `bin` folder to the system PATH
  - Official download page: <https://ffmpeg.org/download.html>
  - Windows builds (gyan.dev): <https://www.gyan.dev/ffmpeg/builds/>
    - The `essentials` build includes the required encoders (`libmp3lame`, `libvorbis`, `libopus`, etc.)
    - After extracting, copy `ffmpeg.exe` and `ffprobe.exe` next to `AudioGain.cmd`, or add the `bin` folder to the system PATH

## Supported formats and encoder settings

| Extension | Output settings |
|---|---|
| `.wav` | Keeps the original PCM codec (s16/s24/s32/f32/f64/u8/mulaw/alaw); otherwise converts to `pcm_s16le` / `pcm_s24le` based on bit depth |
| `.aif` / `.aiff` | Converts to `pcm_s16be` / `pcm_s24be` / `pcm_s32be` based on bit depth |
| `.flac` | Lossless FLAC (uses `s16` for 16-bit or lower sources) |
| `.mp3` | `libmp3lame -q:a 0` (highest-quality VBR) |
| `.m4a` | Keeps ALAC when the source is ALAC; otherwise AAC 256k |
| `.aac` | AAC 256k |
| `.ogg` / `.oga` | `libopus 192k` if the source is Opus; otherwise `libvorbis -q:a 6` |
| `.opus` | `libopus 192k` |
| `.wma` | `wmav2 192k` |

- Only the first audio stream is used; output is audio-only (cover art, subtitles, data streams, and metadata are not kept)

## When FFmpeg is missing

- The FFmpeg line in the panel turns red: `ffmpeg / ffprobe not found (place them in this folder or add to PATH)`, with the download URL shown below
- Pressing `1` shows an error message with the download URL and returns to the panel without processing any files
- CLI mode with `-Db` prints an error and exits with code `2`
- Fix: place `ffmpeg.exe` and `ffprobe.exe` next to `AudioGain.cmd`, or install FFmpeg and add its `bin` folder to PATH

## Notes

- Interactive mode pre-checks clipping risk before processing; if you continue, the full gain is still applied and clipping may occur, and the summary lists affected files and peaks in yellow so you can lower the dB value and re-run
- CLI mode does not ask for clipping confirmation; it only lists clipped files in the result summary
- Only positive gains (> 0 dB) trigger the pre-check; 0 dB and negative gains skip it
- Re-encoding lossy formats causes generation loss; use lossless sources when best quality matters
- Files are processed in sorted filename order with progress output
- The console uses UTF-8 (`chcp 65001`) to render the Chinese and English interface correctly

## License

This project is licensed under the [MIT License](LICENSE).
