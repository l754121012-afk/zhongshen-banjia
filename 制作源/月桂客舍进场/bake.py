"""Bake the project's two-scale aggregate from ambientCG Ground032 (1K JPG)."""
import argparse
import io
from pathlib import Path
from zipfile import ZipFile

from PIL import Image, ImageFilter, ImageOps

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("source", type=Path, help="Path to Ground032_1K-JPG.zip")
parser.add_argument("output", type=Path, help="Destination for lodge_gravel.jpg")
args = parser.parse_args()
with ZipFile(args.source) as archive:
    def tone(channel):
        filename = f"Ground032_1K-JPG_{channel}.jpg"
        with Image.open(io.BytesIO(archive.read(filename))) as image:
            return ImageOps.autocontrast(image.convert("L"), cutoff=2)

    grit = tone("Color")
    relief = tone("Displacement")
    soft = grit.filter(ImageFilter.GaussianBlur(12))
    texture = Image.merge("RGB", (
        Image.blend(grit, relief, .24),
        Image.blend(soft, grit, .18),
        relief,
    ))
    texture.save(args.output, quality=90)
