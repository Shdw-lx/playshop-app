#!/usr/bin/env python3
"""
PlayShop - refactor round 3: promote cross-feature widgets to lib/shared/

Finds presentation files (not pages) that OTHER features import, and moves them
to shared/ when they are "pure UI": the file and everything it imports inside
features/ are presentation widgets (no data/, domain/ or pages/ involved).
Files that need providers or entities stay where they are and are listed.

Usage:
    python3 tool/refactor_steps_5.py --dry-run
    python3 tool/refactor_steps_5.py
    python3 tool/refactor_steps_5.py --force      # even if git is dirty

Afterwards:  dart fix --apply && dart format lib && flutter analyze
"""
import re
import shutil
import subprocess
import sys
from pathlib import Path

DRY = "--dry-run" in sys.argv
FORCE = "--force" in sys.argv
ROOT = Path(".")
LIB = ROOT / "lib"
FEATURES = LIB / "features"
PKG = "playshop_app"
HAS_GIT = (ROOT / ".git").exists()

if not (ROOT / "pubspec.yaml").exists() or not LIB.exists():
    sys.exit("Run this from the Flutter project root (where pubspec.yaml is).")
if not DRY and not FORCE and HAS_GIT:
    dirty = subprocess.run(["git", "status", "--porcelain"], capture_output=True, text=True).stdout.strip()
    if dirty:
        sys.exit("Git working tree is not clean. Commit/stash first (or pass --force).")


def dart_files():
    out = []
    for base in (LIB, ROOT / "test"):
        if base.exists():
            out += [p for p in base.rglob("*.dart") if "generated" not in p.parts]
    return sorted(out)


def read(p: Path):
    raw = p.read_bytes().decode("utf-8")
    return raw.replace("\r\n", "\n"), "\r\n" in raw


def write(p: Path, text: str, crlf: bool):
    if not DRY:
        p.write_bytes((text.replace("\n", "\r\n") if crlf else text).encode("utf-8"))


def pkg_path(p: Path) -> str:
    return f"package:{PKG}/" + p.relative_to(LIB).as_posix()


FEAT_IMPORT = re.compile(r"'package:" + PKG + r"/(features/([a-z_]+)/([a-z_]+)/[^']*\.dart)'")
files = dart_files()
texts = {f: read(f)[0] for f in files}
by_rel = {f.relative_to(LIB).as_posix(): f for f in files if LIB in f.parents}


def feature_deps(rel: str):
    return {m.group(1) for m in FEAT_IMPORT.finditer(texts[by_rel[rel]])}


def is_pure_ui(rel: str) -> bool:
    parts = rel.split("/")
    return parts[2] == "presentation" and "pages" not in parts


# 1) files in features/*/presentation (not pages) imported by ANOTHER feature
candidates = set()
for f in files:
    if FEATURES not in f.parents:
        continue
    feat = f.relative_to(FEATURES).parts[0]
    for m in FEAT_IMPORT.finditer(texts[f]):
        rel, tgt_feat = m.group(1), m.group(2)
        if tgt_feat != feat and rel in by_rel and is_pure_ui(rel):
            candidates.add(rel)

# 2) keep a candidate only if its whole feature-import closure is pure UI
memo = {}


def closure(rel: str, seen=()):
    if rel in memo:
        return memo[rel]
    if rel in seen:
        return set()
    out = {rel}
    for d in feature_deps(rel):
        if d in by_rel:
            if not is_pure_ui(d):
                memo[rel] = None
                return None
            sub = closure(d, seen + (rel,))
            if sub is None:
                memo[rel] = None
                return None
            out |= sub
    memo[rel] = out
    return out


move_set, stay = set(), []
for c in sorted(candidates):
    cl = closure(c)
    if cl is None:
        stay.append(c)
    else:
        move_set |= cl

# 3) plan destinations (flat), skipping name clashes
plan, clashes = {}, []
for rel in sorted(move_set):
    src = by_rel[rel]
    sub = "widgets" if "/widgets/" in rel else "utils"
    dst = LIB / "shared" / sub / src.name
    if dst.exists() or dst in plan.values():
        clashes.append(rel)
        continue
    plan[src] = dst

print(("DRY RUN - nothing written\n" if DRY else "") + f"Moving {len(plan)} files to shared/:")
for s, d in plan.items():
    print(f"  {s.relative_to(LIB).as_posix()}  ->  {d.relative_to(LIB).as_posix()}")
for c in clashes:
    print(f"  CLASH, left in place: {c}")

if not DRY:
    mapping = {}
    for src, dst in plan.items():
        dst.parent.mkdir(parents=True, exist_ok=True)
        if not (HAS_GIT and subprocess.run(["git", "mv", str(src), str(dst)], capture_output=True).returncode == 0):
            shutil.move(str(src), str(dst))
        mapping[pkg_path(src)] = pkg_path(dst)
    rx = re.compile(r"'(package:" + PKG + r"/[^']+\.dart)'")
    for f in dart_files():
        t, crlf = read(f)
        n = rx.sub(lambda m: f"'{mapping.get(m.group(1), m.group(1))}'", t)
        if n != t:
            write(f, n, crlf)
    # prune empty dirs left behind
    for d in sorted((p for p in FEATURES.rglob("*") if p.is_dir()), reverse=True):
        if not [x for x in d.iterdir() if x.name != ".gitkeep"]:
            for x in d.iterdir():
                x.unlink()
            d.rmdir()

print(f"\nStill cross-imported but NOT movable (need providers/entities): {len(stay)}")
for s in stay:
    print(f"  {s}")
print("\nNext: dart fix --apply && dart format lib && flutter analyze")