#!/usr/bin/env python3
"""Make a portable source ZIP without credentials, hosting identity or Git internals."""
from pathlib import Path
import zipfile

ROOT = Path(__file__).resolve().parents[1]
DIRECTORIES = ("BioLean", "data", "scripts", "tests", "web", "docs", ".github")
FILES = ("README.md", "CONTRIBUTING.md", "LICENSE", "BioLean.lean", "lakefile.toml", "lake-manifest.json", "lean-toolchain", "package.json", ".gitignore")


def package_source(output: Path | None = None) -> Path:
    target = output or ROOT / "dist/biolean-review-source.zip"
    target.parent.mkdir(parents=True, exist_ok=True)
    paths = [ROOT / f for f in FILES if (ROOT / f).is_file()]
    for directory in DIRECTORIES:
        paths.extend(p for p in (ROOT / directory).rglob("*") if p.is_file() and not p.is_symlink() and "__pycache__" not in p.parts and p.suffix != ".pyc")
    for name in ("verification.json", "lean-audit.txt"):
        p = ROOT / "build" / name
        if p.is_file(): paths.append(p)
    with zipfile.ZipFile(target, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for path in sorted(set(paths)):
            archive.write(path, "biolean-review/" + path.relative_to(ROOT).as_posix())
    return target


if __name__ == "__main__": print(package_source())
