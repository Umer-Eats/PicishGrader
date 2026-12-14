# PicishGrader

**PicishGrader** is a portable AI grading skill and PNG annotation toolkit that works on **any user account, device, or OS** (Windows, macOS, Linux). It teaches **Antigravity** or **any Gemini model** how to:
1. Read a multi-page Answer Key first.
2. Grade photographed or scanned student tests item-by-item.
3. Render upright `.png` files annotated in a **round marker font** (`Arial Rounded MT Bold` with automatic fallback).

---

## Folder Contents

- `SKILL.md` — Portable agent skill instructions (Antigravity-compatible and ready for any Gemini model).
- `scripts/annotate_tests.ps1` — Windows PowerShell script (uses built-in `.NET System.Drawing`; zero dependencies).
- `scripts/annotate_tests.py` — Cross-platform Python script for macOS, Linux, or Windows (requires `pillow`).
- `annotations.example.json` — Sample `annotations.json` showing the schema Gemini outputs.
- `README.md` — Setup and usage instructions.

---

## Setup on Any Device (Antigravity)

Copy this entire `picish-grader` folder into your user skills directory:

- **Windows (PowerShell):**
  ```powershell
  New-Item -ItemType Directory -Path "$env:USERPROFILE\.agents\skills\picish-grader" -Force | Out-Null
  Copy-Item -Recurse -Force ".\*" "$env:USERPROFILE\.agents\skills\picish-grader\"
  ```
- **macOS / Linux:**
  ```bash
  mkdir -p ~/.agents/skills/picish-grader
  cp -R ./* ~/.agents/skills/picish-grader/
  ```

Once copied, Antigravity automatically discovers `picish-grader` in any workspace on that account.

### How to Use in Antigravity
1. Open any folder containing your **Answer Key** images and **Student Test** images.
2. Prompt:
   > *"Use the picish-grader skill to view the answer key, grade the student tests, and save annotated PNGs."*

---

## Using with Any Other Gemini Model (Web, AI Studio, or CLI)

1. Start a conversation with Gemini and attach/paste **`SKILL.md`**, your **Answer Key** images, and your **Student Test** images.
2. Prompt:
   > *"Follow SKILL.md to grade these student tests against the answer key and output `annotations.json`."*
3. Save the generated `annotations.json` into the folder containing your test images (with `"workspace": "."`).
4. Run the annotator script locally:
   - **Windows (no extra installs needed):**
     ```powershell
     powershell -ExecutionPolicy Bypass -File "path\to\PicishGrader\scripts\annotate_tests.ps1" -ConfigPath "path\to\annotations.json"
     ```
   - **macOS / Linux (`pip install pillow`):**
     ```bash
     python3 "path/to/PicishGrader/scripts/annotate_tests.py" --config "path/to/annotations.json"
     ```

---

## Requirements

- **Windows:** Windows 10/11 (PowerShell 5.1+ and `.NET System.Drawing` are built in).
- **macOS / Linux:** Python 3.9+ with `pillow` (`pip install pillow`).
- **Fonts:** Defaults to `Arial Rounded MT Bold` and automatically falls back to `Comic Sans MS`, `Segoe Print`, `DejaVu Sans Bold`, or `Arial` if not installed on the device.
