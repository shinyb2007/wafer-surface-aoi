import csv
import time
from pathlib import Path

import cv2
import numpy as np

SAMPLES = Path("samples")
OUT_IMG = Path("results/annotated")
LOG = Path("results/inspection_log.csv")

BLUR_K = (5, 5)
DARK_DELTA = 10      # gray levels darker than the disc = defect
DISC_ERODE = 15      # px, ignores the bright rim and edge shadow
MIN_AREA = 30        # defect pixels, ignores dust specks
KERNEL = np.ones((7, 7), np.uint8)


def inspect(path: Path):
    t0 = time.perf_counter()

    img = cv2.imread(str(path))
    if img is None:
        raise ValueError(f"Cannot read {path}")

    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    blur = cv2.GaussianBlur(gray, BLUR_K, 0)

    # 1. Find the disc and build a mask of its interior
    _, disc = cv2.threshold(blur, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)
    cnts, _ = cv2.findContours(disc, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    big = max(cnts, key=cv2.contourArea)
    mask = np.zeros_like(gray)
    cv2.drawContours(mask, [big], -1, 255, cv2.FILLED)
    mask = cv2.erode(mask, np.ones((DISC_ERODE, DISC_ERODE), np.uint8))

    # 2. Dark pixels inside the disc = defect candidates
    disc_level = np.median(blur[mask > 0])
    dark = ((blur < disc_level - DARK_DELTA) & (mask > 0)).astype(np.uint8) * 255
    dark = cv2.morphologyEx(dark, cv2.MORPH_CLOSE, KERNEL)

    # 3. Keep blobs by pixel area, not contour area
    n, _, stats, _ = cv2.connectedComponentsWithStats(dark, connectivity=8)
    boxes = [tuple(stats[i][:4]) for i in range(1, n)
             if stats[i][cv2.CC_STAT_AREA] >= MIN_AREA]

    for x, y, w, h in boxes:
        cv2.rectangle(img, (x, y), (x + w, y + h), (0, 0, 255), 2)

    ms = (time.perf_counter() - t0) * 1000
    status = "FAIL" if boxes else "PASS"
    return img, status, len(boxes), ms


def main():
    OUT_IMG.mkdir(parents=True, exist_ok=True)
    LOG.parent.mkdir(parents=True, exist_ok=True)

    images = sorted(p for p in SAMPLES.rglob("*")
                    if p.suffix.lower() in {".jpg", ".jpeg", ".png"})

    with LOG.open("w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["file", "label", "status", "defects", "time_ms"])
        for p in images:
            img, status, n, ms = inspect(p)
            cv2.imwrite(str(OUT_IMG / f"{p.parent.name}_{p.stem}.jpg"), img)
            writer.writerow([p.name, p.parent.name, status, n, f"{ms:.2f}"])
            print(f"{p.name:30} {status:5} defects={n:<3} {ms:6.1f} ms")


if __name__ == "__main__":
    main()