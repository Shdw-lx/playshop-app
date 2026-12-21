#!/usr/bin/env python3
"""
PlayShop - refactor round 2 (run from the project root, next to pubspec.yaml)

Steps (all on by default except --remove-fakes):
  placeholders  delete unused "TODO" placeholder pages (nothing imports them)
  rename        finish Screen -> Page: move features/*/presentation/screens/*_screen.dart
                to pages/*_page.dart and rename the classes (skips name clashes)
  split-auth    split features/auth into auth / profile / settings / onboarding
                (moves files with `git mv` and rewrites every import)
  lints         add stricter lint rules to analysis_options.yaml
  audit         write tool/audit_report.md (cross-feature imports, layer violations)

Opt-in:
  --remove-fakes   delete FakeAuthRepository / LocalProfileRepository, the
                   `if (kUseFakeApi)` branches and the kUseFakeApi flag

Usage:
    python3 tool/refactor_steps_4.py --dry-run
    python3 tool/refactor_steps_4.py
    python3 tool/refactor_steps_4.py --only=split-auth,audit
    python3 tool/refactor_steps_4.py --force            # even if git is dirty

Afterwards:  dart fix --apply && dart format lib && flutter analyze
"""
import re
import shutil
import subprocess
import sys
from collections import defaultdict
from pathlib import Path

DRY = "--dry-run" in sys.argv
FORCE = "--force" in sys.argv
REMOVE_FAKES = "--remove-fakes" in sys.argv
ONLY = next((a.split("=", 1)[1].split(",") for a in sys.argv if a.startswith("--only=")), None)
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


def wanted(step: str) -> bool:
    return ONLY is None or step in ONLY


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


def move(src: Path, dst: Path) -> bool:
    if not src.exists():
        print(f"  skip (missing): {src}")
        return False
    if dst.exists() and dst not in DELETED:
        print(f"  skip (target exists): {dst}")
        return False
    if DRY:
        return True
    dst.parent.mkdir(parents=True, exist_ok=True)
    if HAS_GIT and subprocess.run(["git", "mv", str(src), str(dst)], capture_output=True).returncode == 0:
        return True
    shutil.move(str(src), str(dst))
    return True


def rewrite_imports(mapping: dict):
    """mapping: old package path -> new package path (full 'package:...' strings)."""
    if not mapping or DRY:
        return
    rx = re.compile(r"'(package:" + re.escape(PKG) + r"/[^']+\.dart)'")
    for f in dart_files():
        text, crlf = read(f)
        new = rx.sub(lambda m: f"'{mapping.get(m.group(1), m.group(1))}'", text)
        if new != text:
            write(f, new, crlf)


def prune_empty_dirs(base: Path):
    if DRY or not base.exists():
        return
    for d in sorted((p for p in base.rglob("*") if p.is_dir()), reverse=True):
        left = [x for x in d.iterdir() if x.name != ".gitkeep"]
        if not left:
            for x in d.iterdir():
                x.unlink()
            d.rmdir()


summary = []
DELETED = set()  # placeholder files removed (or about to be, in dry-run)

# ========================================================== placeholders
if wanted("placeholders"):
    removed = []
    files = dart_files()
    texts = {f: read(f)[0] for f in files}
    for f in sorted(FEATURES.glob("*/presentation/pages/*_page.dart")):
        t = texts[f]
        if "TODO" in t and len(t.splitlines()) <= 25 and "StatelessWidget" in t:
            imp = f"'{pkg_path(f)}'"
            if not any(imp in texts[g] for g in files if g != f):
                removed.append(f)
    for f in removed:
        DELETED.add(f)
        print(f"  placeholder removed: {f}")
        if not DRY:
            f.unlink()
    summary.append(f"placeholders: {len(removed)} unused placeholder pages removed")

# ================================================================= rename
if wanted("rename"):
    done = 0
    for f in sorted(FEATURES.glob("*/presentation/screens/*_screen.dart")):
        base = f.stem[: -len("_screen")]
        camel = "".join(w.capitalize() for w in base.split("_"))
        old_cls, new_cls = f"{camel}Screen", f"{camel}Page"
        text, _ = read(f)
        dest = f.parent.parent / "pages" / f"{base}_page.dart"
        if f"class {old_cls} " not in text:
            print(f"  skip {f.name}: class {old_cls} not found")
            continue
        clash = (dest.exists() and dest not in DELETED) or any(
            re.search(rf"(?<![A-Za-z0-9_]){new_cls}(?![A-Za-z0-9_])", read(g)[0])
            for g in dart_files() if g != f and g not in DELETED
        )
        if clash:
            print(f"  skip {f.name}: name {new_cls} (or {dest.name}) already used elsewhere")
            continue
        old_pkg, new_pkg = pkg_path(f), pkg_path(dest)
        if not move(f, dest):
            continue
        if not DRY:
            rx = re.compile(rf"(?<![A-Za-z0-9])(_?){old_cls}(State)?(?![A-Za-z0-9])")
            for g in dart_files():
                t, crlf = read(g)
                n = t.replace(f"'{old_pkg}'", f"'{new_pkg}'")
                n = rx.sub(lambda m: f"{m.group(1)}{new_cls}{m.group(2) or ''}", n)
                if n != t:
                    write(g, n, crlf)
        done += 1
    prune_empty_dirs(FEATURES)
    summary.append(f"rename: {done} screens renamed to *Page and moved to pages/")

# ============================================================== split-auth
if wanted("split-auth"):
    A = FEATURES / "auth"
    plan = {}  # old path -> new path
    fixed = {
        "data/dio_profile_repository.dart": "profile/data",
        "data/handle_checker.dart": "profile/data",
        "data/profile_providers.dart": "profile/data",
        "domain/profile_repository.dart": "profile/domain",
        "data/onboarding_store.dart": "onboarding/data",
        "presentation/pages/edit_profile_page.dart": "profile/presentation/pages",
        "presentation/pages/profile_page.dart": "profile/presentation/pages",
        "presentation/pages/public_profile_page.dart": "profile/presentation/pages",
        "presentation/pages/statuses_page.dart": "profile/presentation/pages",
        "presentation/pages/security_page.dart": "settings/presentation/pages",
        "presentation/pages/settings_page.dart": "settings/presentation/pages",
        "presentation/pages/splash_page.dart": "onboarding/presentation/pages",
        "presentation/pages/welcome_page.dart": "onboarding/presentation/pages",
        "presentation/widgets/onboarding/onboarding_widgets.dart": "onboarding/presentation/widgets",
        "presentation/widgets/splash_glyphs.dart": "onboarding/presentation/widgets",
        "presentation/widgets/profile_avatar.dart": "profile/presentation/widgets",
        "presentation/widgets/profile_menu_button.dart": "profile/presentation/widgets",
    }
    for rel, dest_dir in fixed.items():
        plan[A / rel] = FEATURES / dest_dir / Path(rel).name
    for sub, dest_dir in (
        ("profile", "profile/presentation/widgets"),
        ("statuses", "profile/presentation/widgets/statuses"),
        ("settings", "settings/presentation/widgets"),
    ):
        for f in sorted((A / "presentation/widgets" / sub).glob("*.dart")):
            plan[f] = FEATURES / dest_dir / f.name

    plan = {a: b for a, b in plan.items() if a.exists()}
    if not plan:
        print("  split-auth: nothing left to move (already split?)")
    mapping, moved = {}, 0
    for src, dst in plan.items():
        if move(src, dst):
            mapping[pkg_path(src)] = pkg_path(dst)
            moved += 1
    rewrite_imports(mapping)
    prune_empty_dirs(A)
    summary.append(f"split-auth: {moved} files moved into profile / settings / onboarding")

# ================================================================= fakes
if REMOVE_FAKES:
    def cut_block(text: str, start: int) -> int:
        """Index just after the {...} block that opens at/after `start`."""
        i = text.index("{", start)
        depth = 0
        while i < len(text):
            depth += {"{": 1, "}": -1}.get(text[i], 0)
            i += 1
            if depth == 0:
                return i
        raise ValueError("unbalanced braces")

    cut = 0
    for f in dart_files():
        text, crlf = read(f)
        orig = text
        for cls in ("FakeAuthRepository", "LocalProfileRepository"):
            m = re.search(rf"^class {cls}\b", text, re.M)
            if m:
                start = m.start()
                # swallow the doc-comment lines right above the class
                while True:
                    prev = text.rfind("\n", 0, start - 1) + 1
                    if text[prev:start].lstrip().startswith("///"):
                        start = prev
                    else:
                        break
                end = cut_block(text, m.start())
                text = text[:start] + text[end:].lstrip("\n")
                cut += 1
        while True:
            m = re.search(r"[ \t]*if \(kUseFakeApi\) \{", text)
            if not m:
                break
            end = cut_block(text, m.start())
            text = text[: m.start()] + text[end:].lstrip(" \t").lstrip("\n")
            cut += 1
        if text != orig:
            write(f, text, crlf)

    cfg = LIB / "core/config/app_config.dart"
    still_used = any("kUseFakeApi" in read(f)[0] for f in dart_files() if f != cfg)
    if cfg.exists() and not still_used:
        t, crlf = read(cfg)
        t2 = re.sub(r"(?:^[ \t]*///[^\n]*\n)*^const kUseFakeApi[^\n]*\n", "", t, flags=re.M)
        if t2 != t:
            write(cfg, t2, crlf)
            cut += 1
    summary.append(f"remove-fakes: {cut} fake blocks/flags removed")

# ================================================================== lints
if wanted("lints"):
    ao = ROOT / "analysis_options.yaml"
    RULES = [
        "always_use_package_imports: true",
        "avoid_print: true",
        "directives_ordering: true",
        "prefer_single_quotes: true",
    ]
    if ao.exists():
        t, crlf = read(ao)
        if "always_use_package_imports" in t:
            summary.append("lints: already configured")
        elif re.search(r"^  rules:\s*$", t, re.M):
            block = "".join(f"    {r}\n" for r in RULES)
            t = re.sub(r"^(  rules:[ \t]*\n)", lambda m: m.group(1) + block, t, count=1, flags=re.M)
            write(ao, t, crlf)
            summary.append(f"lints: {len(RULES)} rules added (run dart fix --apply to auto-fix)")
        else:
            summary.append("lints: no `linter: rules:` block found, skipped")

# ================================================================== audit
if wanted("audit"):
    rx = re.compile(r"import '(package:" + re.escape(PKG) + r"/features/([a-z_]+)/([a-z_]+)/[^']+)';")
    cross = defaultdict(set)   # (a -> b/layer) -> files
    layer = []                 # (file, problem)
    for f in dart_files():
        if LIB not in f.parents:
            continue
        rel = f.relative_to(FEATURES).parts if FEATURES in f.parents else ()
        text, _ = read(f)
        feat = rel[0] if rel else None
        lyr = rel[1] if len(rel) > 1 else None
        for m in rx.finditer(text):
            tgt_feat, tgt_layer = m.group(2), m.group(3)
            if feat and tgt_feat != feat:
                cross[(feat, tgt_feat, tgt_layer)].add(str(f.relative_to(LIB)))
        if lyr == "domain":
            if "package:dio/" in text:
                layer.append((str(f.relative_to(LIB)), "domain imports dio"))
            if re.search(r"features/[a-z_]+/(data|presentation)/", text):
                layer.append((str(f.relative_to(LIB)), "domain imports data/presentation"))
        if lyr == "presentation" and "package:dio/" in text:
            layer.append((str(f.relative_to(LIB)), "presentation imports dio"))
        if lyr == "presentation" and re.search(r"features/%s/data/" % re.escape(feat or "-"), text):
            layer.append((str(f.relative_to(LIB)), "presentation imports its own data layer directly"))

    lines = ["# PlayShop - architecture audit", "",
             "## Cross-feature imports (feature -> feature/layer)", "",
             "| from | to | layer | files |", "|---|---|---|---|"]
    for (a, b, l), files in sorted(cross.items(), key=lambda kv: (-len(kv[1]), kv[0])):
        flag = " (presentation!)" if l == "presentation" else ""
        lines.append(f"| {a} | {b} | {l}{flag} | {len(files)} |")
    lines += ["", "## Layer violations", ""]
    by = defaultdict(list)
    for f, p in layer:
        by[p].append(f)
    for p, fs in by.items():
        lines += [f"### {p} ({len(fs)})", ""] + [f"- `{x}`" for x in sorted(fs)] + [""]
    out = ROOT / "tool" / "audit_report.md"
    if not DRY:
        out.parent.mkdir(exist_ok=True)
        out.write_text("\n".join(lines) + "\n", encoding="utf-8")
    n_cross_pres = sum(len(v) for k, v in cross.items() if k[2] == "presentation")
    summary.append(
        f"audit: {len(cross)} cross-feature links ({n_cross_pres} import lines hit another "
        f"feature's presentation), {len(layer)} layer violations -> tool/audit_report.md"
    )

# ================================================================= report
print(("DRY RUN - nothing written\n" if DRY else "") + "\n".join(summary))
print("\nNext: dart fix --apply && dart format lib && flutter analyze")