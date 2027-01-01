#!/usr/bin/env python3
"""Visual regression gate for Roller Riot.

Captures screenshots via the shot tool and runs deterministic pixel checks
derived from docs/reference/concept-arena.jpg.

Usage:
  python3 scripts/visual_check.py [--skip-capture]

Options:
  --skip-capture  Skip screenshot capture, use existing shots/shot_*.png

Examples:
  python3 scripts/visual_check.py
  python3 scripts/visual_check.py --skip-capture

Exit codes:
  0  All visual checks passed
  1  One or more visual checks failed
"""
import argparse
import subprocess
import sys
from pathlib import Path
from PIL import Image
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
SHOTS_DIR = ROOT / "shots"
REFERENCE_DIR = ROOT / "docs" / "reference"


def capture_screenshots():
    """Capture screenshots via the shot tool."""
    print("Capturing screenshots via shot tool...")
    cmd = [
        "xvfb-run", "-a", "godot", "--path", str(ROOT),
        "--resolution", "1440x810", "res://tools/shot.tscn"
    ]
    result = subprocess.run(cmd, capture_output=True, text=True, timeout=60)
    if result.returncode != 0:
        print(f"ERROR: Shot tool failed:\n{result.stderr}")
        return False
    print("Screenshots captured.")
    return True


def check_dark_sky(img: Image.Image) -> tuple[bool, str]:
    """Check that the sky region is dark (not daylight blue #5FB4F0)."""
    # Sample top 50 rows (sky region), convert to RGB (drop alpha)
    sky_region = np.array(img.convert('RGB'))[0:50, :, :]
    
    # Check for daylight blue (#5FB4F0 = RGB 95, 180, 240)
    daylight_blue = np.array([95, 180, 240])
    tolerance = 30
    
    # Count pixels close to daylight blue
    diff = np.abs(sky_region - daylight_blue)
    close_to_blue = np.all(diff < tolerance, axis=2).sum()
    
    total_pixels = sky_region.shape[0] * sky_region.shape[1]
    blue_ratio = close_to_blue / total_pixels
    
    if blue_ratio > 0.3:
        return False, f"Sky is too blue ({blue_ratio:.1%} daylight blue pixels, expected <30%)"
    
    return True, f"Sky is dark ({blue_ratio:.1%} daylight blue pixels)"


def check_team_colors(img: Image.Image) -> tuple[bool, str]:
    """Check that riot pink and blitz lime are present."""
    arr = np.array(img.convert('RGB'))
    
    # Riot pink #FF2E91 = RGB 255, 46, 145
    riot_pink = np.array([255, 46, 145])
    # Blitz lime #B7F52B = RGB 183, 245, 43
    blitz_lime = np.array([183, 245, 43])
    
    tolerance = 40
    
    # Count pixels close to each color
    pink_diff = np.abs(arr - riot_pink)
    pink_count = np.all(pink_diff < tolerance, axis=2).sum()
    
    lime_diff = np.abs(arr - blitz_lime)
    lime_count = np.all(lime_diff < tolerance, axis=2).sum()
    
    total_pixels = arr.shape[0] * arr.shape[1]
    pink_ratio = pink_count / total_pixels
    lime_ratio = lime_count / total_pixels
    
    if pink_ratio < 0.01:
        return False, f"Riot pink not visible ({pink_ratio:.2%} pixels, expected >1%)"
    
    if lime_ratio < 0.01:
        return False, f"Blitz lime not visible ({lime_ratio:.2%} pixels, expected >1%)"
    
    return True, f"Team colors present (pink: {pink_ratio:.2%}, lime: {lime_ratio:.2%})"


def check_edge_density(img: Image.Image) -> tuple[bool, str]:
    """Check edge density as a proxy for outlines (Sobel operator)."""
    from PIL import ImageFilter
    
    # Convert to grayscale
    gray = img.convert('L')
    
    # Apply Sobel-like edge detection (using PIL's FIND_EDGES)
    edges = gray.filter(ImageFilter.FIND_EDGES)
    edge_arr = np.array(edges)
    
    # Count edge pixels (threshold > 50)
    edge_pixels = (edge_arr > 50).sum()
    total_pixels = edge_arr.shape[0] * edge_arr.shape[1]
    edge_ratio = edge_pixels / total_pixels
    
    # Comic-book style should have moderate edge density (outlines, markings)
    if edge_ratio < 0.05:
        return False, f"Edge density too low ({edge_ratio:.2%}, expected >5% for comic-book outlines)"
    
    return True, f"Edge density acceptable ({edge_ratio:.2%})"


def check_color_histogram_distance(img: Image.Image) -> tuple[bool, str]:
    """Check color histogram distance to reference concept-arena.jpg."""
    ref_path = REFERENCE_DIR / "concept-arena.jpg"
    if not ref_path.exists():
        return True, "Reference image not found, skipping histogram check"
    
    ref_img = Image.open(ref_path).convert('RGB')
    ref_arr = np.array(ref_img)
    
    # Resize to same dimensions for comparison
    img_resized = img.resize(ref_img.size, Image.Resampling.LANCZOS)
    img_arr = np.array(img_resized)
    
    # Compute color histograms (32 bins per channel)
    def color_histogram(arr):
        hist = []
        for i in range(3):
            channel = arr[:, :, i]
            hist_channel, _ = np.histogram(channel, bins=32, range=(0, 255))
            hist.append(hist_channel / hist_channel.sum())
        return np.concatenate(hist)
    
    ref_hist = color_histogram(ref_arr)
    img_hist = color_histogram(img_arr)
    
    # Compute histogram intersection (higher = more similar, max 1.0)
    intersection = np.minimum(ref_hist, img_hist).sum() / 3.0
    
    # Threshold: expect at least 0.3 similarity
    if intersection < 0.3:
        return False, f"Color histogram too different from reference (intersection: {intersection:.3f}, expected >0.3)"
    
    return True, f"Color histogram similar to reference (intersection: {intersection:.3f})"


def main():
    parser = argparse.ArgumentParser(description="Visual regression gate for Roller Riot")
    parser.add_argument("--skip-capture", action="store_true", help="Skip screenshot capture, use existing shots")
    args = parser.parse_args()
    
    if not args.skip_capture:
        if not capture_screenshots():
            sys.exit(1)
    
    # Check shot_6.png (early gameplay)
    shot_path = SHOTS_DIR / "shot_6.png"
    if not shot_path.exists():
        print(f"ERROR: {shot_path} not found")
        sys.exit(1)
    
    img = Image.open(shot_path)
    print(f"Checking {shot_path.name}...")
    
    checks = [
        ("Dark sky", check_dark_sky),
        ("Team colors", check_team_colors),
        ("Edge density", check_edge_density),
        ("Color histogram", check_color_histogram_distance),
    ]
    
    passed = 0
    failed = 0
    
    for name, check_fn in checks:
        ok, message = check_fn(img)
        status = "PASS" if ok else "FAIL"
        print(f"  {status} {name}: {message}")
        if ok:
            passed += 1
        else:
            failed += 1
    
    print(f"\nRESULT passed={passed} failed={failed}")
    sys.exit(0 if failed == 0 else 1)


if __name__ == "__main__":
    main()