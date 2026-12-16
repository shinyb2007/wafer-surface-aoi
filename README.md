# wafer-surface-aoi

Python + OpenCV automated optical inspection (AOI) that detects cracks on a circular substrate, modelled on wafer and glass panel inspection in semiconductor manufacturing.

## Important: AI-generated test images

All 40 images in `samples/` are **AI-generated synthetic images**, not photographs of physical parts. Each shows a uniform grey disc on a dark background. The "defective" images have a simulated dark crack drawn on the disc.

I used AI-generated images because I don't yet have a physical sample and capture setup. They let me test the code, logging, and metrics with known ground truth. The results show the pipeline works on this controlled data. They do **not** show real-world performance.

## Project structure

```
wafer-surface-aoi/
├── cad/
│   ├── drawings/          # assembly dimensions (PDF)
│   ├── solidworks/        # rig build macro and notes
│   ├── step/              # base plate, camera arm, post, full stand
│   ├── stl/               # print-ready meshes
│   └── render.png
├── docs/
│   ├── demo/              # demo video
│   └── ipr_novelty_notes.md
├── results/
│   ├── annotated/         # images with red boxes
│   └── inspection_log.csv
├── samples/
│   ├── defective/         # defect_01.jpg to defect_20.jpg
│   └── good/              # good_01.jpg to good_20.jpg
├── .gitignore
├── aoi_inspect.py
├── README.md
└── requirements.txt
```

## Pipeline

1. Grayscale conversion
2. Gaussian blur (5×5)
3. Otsu threshold to find the disc, then mask its interior (erode 15 px to skip the rim)
4. Defect candidates = pixels darker than the disc median by `DARK_DELTA = 10` gray levels
5. Morphological closing (7×7) to join crack fragments
6. Connected components; keep blobs ≥ `MIN_AREA = 30` pixels
7. Red bounding box on each defect; PASS/FAIL, defect count, and time (ms) logged to CSV

## Setup

```bash
pip install -r requirements.txt
```

## Usage

Place images in `samples/good/` and `samples/defective/`, then run:

```bash
python aoi_inspect.py
```

Outputs:
- `results/annotated/`: images with red boxes
- `results/inspection_log.csv`: file, label, status, defects, time_ms

## Results

| Metric | Value |
|---|---|
| Overall accuracy | 97.5% (39/40) |
| Defect detection rate | 95% (19/20) |
| False alarm rate | 0% (0/20) |
| Average time | 11.1 ms per image |

Missed: `defect_13` (faint crack). It was still missed after lowering `DARK_DELTA` to 10.

## Tuning history

1. Canny edge detection with an area filter found 0 defects. Cracks are thin, so their contour area was too small.
2. An intensity-based check (pixels darker than the disc) found 19/20 defects but split each crack into up to 4 boxes.
3. A larger closing kernel (7×7) merged the fragments into one box per crack.
4. Lowering `DARK_DELTA` from 30 to 10 kept all good samples passing, but did not recover defect_13.

## Limitations

- Synthetic images only; no real lighting, texture, or sensor noise.
- Small sample (40 images).
- Thresholds were tuned on this same dataset, so the results are optimistic.

## Roadmap

- Replace synthetic images with photos of real samples from the rig in `cad/`
- Test on a separate validation set
- Add per-defect-type evaluation