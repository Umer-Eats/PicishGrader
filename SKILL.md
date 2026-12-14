---
name: picish-grader
description: >-
  Grade photographed or scanned student tests against a multi-page answer key and
  produce upright, round-marker-font annotated PNG files. Use when the user asks
  to grade tests, check student papers against an answer key, or annotate test
  images and export them as PNGs.
---

# PicishGrader — Test Grading & PNG Annotation Skill

Follow this workflow whenever grading student tests from an Answer Key (1 or more pages/sides) and returning annotated `.png` files. This skill is portable across any user account, device, or OS.

## Step 1: Inspect the Answer Key First
1. List all image files in the active test folder (never hardcode user-specific paths).
2. View **every side/page** of the Answer Key first (`read_file` on images, or inspect attached images in chat).
3. Transcribe the complete Answer Key in order:
   - Numbered questions / fill-in-the-blanks / ordering questions.
   - Diagram labels (record both the label text and its visual location on the diagram).
   - Extra credit criteria, if present.

## Step 2: Inspect & Grade Each Student Test
1. View each student's pages (e.g., Page 1 and Page 2).
2. Check **image orientation**:
   - Phone/camera photos are often rotated `90` or `270` degrees.
   - Note the clockwise rotation needed (`0`, `90`, `180`, or `270`) to make the page upright before placing coordinates.
3. Compare each student response against the Answer Key:
   - If a student test has a slightly different question or diagram than the Answer Key, note the difference explicitly and grade using standard subject-matter accuracy consistent with the rest of the test.
   - Respect any existing teacher score/marks if already present, while still annotating missed items with the correct answer.
   - Record for each item:
     - `green` `"OK"` (or `"OK (<clarification>)"`) for correct answers.
     - `red` `"X <Correct Answer>"` for incorrect or blank answers.
     - `blue` for page headers, partial credit notes, or extra credit feedback.

## Step 3: Build `annotations.json`
Create an `annotations.json` file in the test folder (or scratch directory) using relative filenames or the current workspace path:

```json
{
  "workspace": ".",
  "font": "Arial Rounded MT Bold",
  "pages": [
    {
      "input": "student_1_page1.jpeg",
      "output": "Student 1.1 - Annotated.png",
      "rotate": 270,
      "annotations": [
        { "text": "Graded: 27/35 + 1 EC", "x": 630, "y": 120, "color": "green", "size": "med" },
        { "text": "X Creatine phosphate", "x": 755, "y": 250, "color": "red", "size": "small" },
        { "text": "OK", "x": 755, "y": 268, "color": "green", "size": "small" }
      ]
    }
  ]
}
```

### Coordinate & Styling Rules
- **Font:** Default to `"Arial Rounded MT Bold"` (round marker font); the scripts automatically fall back to another rounded/marker font if unavailable on the device.
- **Colors:** `"green"` (correct), `"red"` (incorrect / correction), `"blue"` (headers / partial / extra credit notes).
- **Sizes:** `"small"`, `"med"`, `"large"`.
- **Placement:** Place coordinates relative to the **post-rotation upright** image dimensions (e.g., `1024x768` for a `768x1024` photo rotated `270` degrees). Place line-item tags in the right margin next to the blank so they do not cover student handwriting.

## Step 4: Render & Visually Verify the PNGs
1. Run the appropriate script from this skill's `scripts/` directory:
   - **Windows (PowerShell, no dependencies):**
     ```powershell
     powershell -ExecutionPolicy Bypass -File "<skill-dir>/scripts/annotate_tests.ps1" -ConfigPath "<path-to>/annotations.json"
     ```
   - **macOS / Linux / Cross-platform (Python 3 + Pillow):**
     ```bash
     python3 "<skill-dir>/scripts/annotate_tests.py" --config "<path-to>/annotations.json"
     ```
   *(If running in a chat model without terminal access, output `annotations.json` and give the user the command above to run locally.)*
2. **Always inspect** at least one Page 1 and one Page 2 output `.png` to verify:
   - The page is upright.
   - Annotations align cleanly with their corresponding questions/diagram boxes without overlapping student text.
3. If any tags are shifted, adjust the `x`/`y` values in `annotations.json`, re-run the script, and re-verify.
