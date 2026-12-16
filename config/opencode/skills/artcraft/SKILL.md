---
name: artcraft
description: The ArtCraft desktop suite (PhotoCraft, LightCraft, PDFCraft, FilmCraft, WordCraft, GridCraft, CadCraft, DeckCraft, SoundCraft) and how to launch/update it
license: MIT
compatibility: opencode
metadata:
  audience: makers
  workflow: desktop
---

# ArtCraft

The ArtCraft suite is a set of GUI apps from nixpkgs on Linux x86_64. They are
feature modules under `modules/creative/artcraft.nix`; the flake outputs are
also named `photocraft`, `lightcraft`, etc.

| Binary       | App        | Replaces        | Typical files        |
| ------------ | ---------- | --------------- | -------------------- |
| `photocraft` | PhotoCraft | Photoshop       | PSD, PNG, JPEG, TIFF |
| `lightcraft` | LightCraft | Lightroom       | RAW, DNG, JPEG       |
| `pdfcraft`   | PDFCraft   | Acrobat         | PDF                  |
| `filmcraft`  | FilmCraft  | Premiere Pro    | MP4, MOV, ProRes     |
| `wordcraft`  | WordCraft  | Microsoft Word  | DOCX, ODT            |
| `gridcraft`  | GridCraft  | Microsoft Excel | XLSX, CSV            |
| `cadcraft`   | CadCraft   | AutoCAD         | DWG, DXF             |
| `deckcraft`  | DeckCraft  | PowerPoint      | PPTX                 |
| `soundcraft` | SoundCraft | Pro Tools       | WAV, AIFF, FLAC      |

## Usage

- On NixOS the binaries are on `$PATH`; launch with `photocraft <file>` etc.
- From the repo: `nix run $NIXCONF#photocraft -- <file>`.
- These are GUI-first; OpenCode can launch them and inspect their files, but
  cannot drive the GUI. Use the CLI/flags exposed by each app (`--help`).
- Do not delete or overwrite a user's project file without asking. Prefer
  opening the file and letting the user save.

## Updates

Versions come from nixpkgs automatically. Update with `nu` (or
`nix flake update`) and verify with `nix flake check`.
