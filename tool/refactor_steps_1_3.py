#!/usr/bin/env python3
"""
PlayShop - refactor steps 1 to 3 (run from the project root, next to pubspec.yaml)

  1. Delete the `*Screen extends *Page` stub files and point every import/usage
     at the real page.
  2. Reuse the existing showComingSoon, add closeOrGo, and replace the copy-pasted
     `_soon()` / `_close()` / `_goBack()` methods.
  3. Add a `PsColors` token class to tokens.dart and replace the repeated
     `Color(0x........)` literals with it.

Usage:
    python3 tool/refactor_steps_1_3.py --dry-run     # report only, writes nothing
    python3 tool/refactor_steps_1_3.py               # apply
    python3 tool/refactor_steps_1_3.py --force       # apply even if git is dirty

Afterwards:  dart fix --apply && dart format lib && flutter analyze
"""
import re
import subprocess
import sys
from pathlib import Path

DRY = "--dry-run" in sys.argv
FORCE = "--force" in sys.argv
ROOT = Path(".")
LIB = ROOT / "lib"
PKG = "playshop_app"

if not (ROOT / "pubspec.yaml").exists() or not LIB.exists():
    sys.exit("Run this from the Flutter project root (where pubspec.yaml is).")

if not DRY and not FORCE and (ROOT / ".git").exists():
    dirty = subprocess.run(["git", "status", "--porcelain"], capture_output=True, text=True).stdout.strip()
    if dirty:
        sys.exit("Git working tree is not clean. Commit/stash first (or pass --force).")


# ----------------------------------------------------------------- file utils
def read(p: Path):
    raw = p.read_bytes().decode("utf-8")
    crlf = "\r\n" in raw
    return raw.replace("\r\n", "\n"), crlf


def write(p: Path, text: str, crlf: bool):
    if DRY:
        return
    if crlf:
        text = text.replace("\n", "\r\n")
    p.write_bytes(text.encode("utf-8"))


def dart_files():
    out = []
    for base in (LIB, ROOT / "test"):
        if base.exists():
            out += [p for p in base.rglob("*.dart") if "generated" not in p.parts]
    return sorted(out)


def pkg_path(p: Path) -> str:
    return f"package:{PKG}/" + p.relative_to(LIB).as_posix()


def add_import(text: str, line: str) -> str:
    if line in text:
        return text
    matches = list(re.finditer(r"^import [^;]+;\n", text, re.M))
    if not matches:
        return line + "\n" + text
    end = matches[-1].end()
    return text[:end] + line + "\n" + text[end:]


report = {"stubs": 0, "soon": 0, "close": 0, "colors": 0, "files": set()}

# ============================================================ STEP 1: stubs
STUB_RE = re.compile(
    r"\A\s*import '(?P<imp>[^']+)';\s*(?:///[^\n]*\n|//[^\n]*\n|\s)*"
    r"class (?P<stub>\w+) extends (?P<page>\w+) \{\s*"
    r"const (?P=stub)\(\{super\.key\}\);\s*\}\s*\Z"
)

stubs = []  # (stub_file, stub_pkg_path, stub_class, page_import_line, page_class)
for f in sorted(LIB.glob("features/*/presentation/screens/*.dart")):
    text, _ = read(f)
    m = STUB_RE.match(text)
    if m:
        stubs.append((f, pkg_path(f), m["stub"], f"import '{m['imp']}';", m["page"]))

stub_files = {s[0] for s in stubs}
for f in dart_files():
    if f in stub_files:
        continue
    text, crlf = read(f)
    orig = text
    for _, spkg, scls, page_line, pcls in stubs:
        imp = f"import '{spkg}';"
        if imp in text:
            text = text.replace(imp + "\n", "") if page_line in text else text.replace(imp, page_line)
        text = re.sub(rf"\b{scls}\b", pcls, text)
    if text != orig:
        write(f, text, crlf)
        report["files"].add(f)

for f, *_ in stubs:
    if not DRY:
        f.unlink()
    report["stubs"] += 1
if not DRY:
    for d in sorted(LIB.glob("features/*/presentation/screens"), reverse=True):
        if d.is_dir() and not any(d.iterdir()):
            d.rmdir()

# ====================================================== STEP 2: shared helpers
NAV = LIB / "shared/utils/navigation.dart"
NAV_SRC = """import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Pops the current route, or goes to [fallback] when there is nothing to pop
/// (deep link, page refresh on web...).
void closeOrGo(BuildContext context, String fallback) =>
    context.canPop() ? context.pop() : context.go(fallback);
"""
if not NAV.exists() and not DRY:
    NAV.parent.mkdir(parents=True, exist_ok=True)
    NAV.write_text(NAV_SRC, encoding="utf-8")
NAV_IMPORT = f"import '{pkg_path(NAV)}';"
# showComingSoon already exists in shared/widgets/ps_coming_soon.dart: reuse it.
SOON_IMPORT = f"import 'package:{PKG}/shared/widgets/ps_coming_soon.dart';"

TOAST_CALL = (
    r"PsToast\.info\(\s*context,\s*AppLocalizations\.of\(context\)\.commonComingSoon,?\s*\)"
)
SOON_DEF = re.compile(
    r"\n[ \t]*void _soon\((?:BuildContext context)?\)\s*(?:=>\s*" + TOAST_CALL + r";|\{\s*" + TOAST_CALL + r";\s*\})[ \t]*\n"
)
CLOSE_BLOCK = re.compile(
    r"\n[ \t]*void (?P<name>_\w+)\((?P<args>(?:BuildContext context)?)\)\s*\{\s*"
    r"if \(context\.canPop\(\)\) \{\s*context\.pop\(\);\s*\} else \{\s*"
    r"context\.go\((?P<fb>[^;]+)\);\s*\}\s*\}[ \t]*\n"
)
CLOSE_ARROW = re.compile(
    r"\n[ \t]*void (?P<name>_\w+)\((?P<args>(?:BuildContext context)?)\)\s*=>\s*"
    r"context\.canPop\(\) \? context\.pop\(\) : context\.go\((?P<fb>[^;]+)\);[ \t]*\n"
)

for f in dart_files():
    if f == NAV:
        continue
    text, crlf = read(f)
    orig = text

    # ---- _soon
    if SOON_DEF.search(text):
        text = SOON_DEF.sub("\n", text)
        text = re.sub(r"\b_soon\(\s*(?:context)?\s*\)", "showComingSoon(context)", text)
        text = re.sub(r"\b_soon\b", "() => showComingSoon(context)", text)
        text = add_import(text, SOON_IMPORT)
        report["soon"] += 1

    # ---- _close / _goBack / _back
    for rx in (CLOSE_BLOCK, CLOSE_ARROW):
        while True:
            m = rx.search(text)
            if not m:
                break
            name, fb = m["name"], m["fb"].strip()
            text = text[: m.start()] + "\n" + text[m.end():]
            text = re.sub(
                rf"\b{name}\(\s*(\w*)\s*\)",
                lambda c: f"closeOrGo({c.group(1) or 'context'}, {fb})",
                text,
            )
            text = re.sub(rf"\b{name}\b", f"() => closeOrGo(context, {fb})", text)
            text = add_import(text, NAV_IMPORT)
            report["close"] += 1

    if text != orig:
        write(f, text, crlf)
        report["files"].add(f)

# ============================================================ STEP 3: colors
# name -> hex (AARRGGBB). Only literals used 3+ times in the codebase.
COLORS = {
    "textPrimary": "FFF8FAFC", "textSecondary": "FF9CA3AF", "accent": "FF7C3AED",
    "accentBlue": "FF3B82F6", "warm": "FFF5B544", "danger": "FFF43F5E",
    "slate300": "FFCBD5E1", "slate500": "FF6B7280", "violetSoft": "FF9B7CFF",
    "violet400": "FFA78BFA", "violetDeep": "FF7B3FE4", "amberDeep": "FFB45309",
    "indigoDeep": "FF1E1B4B", "indigoInk": "FF15123A",
    "surfaceGlass": "8C1A1A22", "surfaceGlassStrong": "991A1A22",
    "surfaceGlassSolid": "B31A1A22", "surfaceRaisedGlass": "942B2D37",
    "white8": "14FFFFFF", "white10": "1AFFFFFF", "white12": "1FFFFFFF",
    "white14": "24FFFFFF", "white20": "33FFFFFF", "white25": "40FFFFFF",
    "whiteClear": "00FFFFFF", "clear": "00000000",
    "black40": "66000000", "black55": "8C000000", "black80": "CC000000",
    "accent30": "4D7C3AED",
}
HEX2NAME = {v.upper(): k for k, v in COLORS.items()}
TOKENS = LIB / "app/theme/tokens.dart"
MARKER = "abstract final class PsColors"

if TOKENS.exists():
    t, crlf = read(TOKENS)
    if MARKER not in t:
        body = "\n".join(
            f"  static const {k} = Color(0x{v});" for k, v in COLORS.items()
        )
        t += (
            "\n/// Raw colour constants that used to be copy-pasted as literals across the\n"
            "/// app. Theme-agnostic on purpose (behaviour-preserving). Next step: move the\n"
            "/// ones that should follow light/dark into PsPalette.\n"
            f"{MARKER} {{\n{body}\n}}\n"
        )
        write(TOKENS, t, crlf)

LIT = re.compile(r"(?:\bconst\s+)?\bColor\(0x([0-9A-Fa-f]{8})\)")
TOKENS_IMPORT = f"import '{pkg_path(TOKENS)}';"
for f in dart_files():
    if f == TOKENS:
        continue
    text, crlf = read(f)
    n = 0

    def sub(m):
        global n
        name = HEX2NAME.get(m.group(1).upper())
        if not name:
            return m.group(0)
        n += 1
        return f"PsColors.{name}"

    new = LIT.sub(sub, text)
    if n:
        new = add_import(new, TOKENS_IMPORT)
        write(f, new, crlf)
        report["colors"] += n
        report["files"].add(f)

# ================================================================== report
print(("DRY RUN - nothing written\n" if DRY else "") +
      f"Step 1: {report['stubs']} Screen stubs removed\n"
      f"Step 2: {report['soon']} files had _soon(), {report['close']} close/back helpers replaced\n"
      f"Step 3: {report['colors']} colour literals replaced by PsColors\n"
      f"Files touched: {len(report['files'])}")

left = [f for f in dart_files() if re.search(r"\b_soon\b", read(f)[0])]
for s in stubs:
    for f in dart_files():
        if re.search(rf"\b{s[2]}\b", read(f)[0]) and f not in stub_files:
            print(f"WARNING: {f} still mentions {s[2]}")
for f in left:
    print(f"WARNING: {f} still has _soon")
print("\nNext: dart fix --apply && dart format lib && flutter analyze")