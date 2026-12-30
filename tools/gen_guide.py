"""tools/gen_guide.py: embed AGENTS.md into boot/guide.blood so `xampl guide` can print it.
Run after editing AGENTS.md (tools/build.sh runs it automatically)."""
import pathlib
root = pathlib.Path(__file__).resolve().parent.parent
text = (root / "AGENTS.md").read_text(encoding="utf-8")
esc = text.replace("\\", "\\\\").replace('"', '\\"').replace("$", "\\$").replace("\r", "").replace("\n", "\\n")
(root / "boot" / "guide.blood").write_text(
    "namespace xampl\n\n"
    "// boot/guide.blood: GENERATED from AGENTS.md by tools/gen_guide.py; do not edit by hand.\n"
    "// `xampl guide` prints this text: the whole language on one page, for AI agents.\n\n"
    f'pub fn guide_text() -> str {{\n    "{esc}"\n}}\n', encoding="utf-8")
print("boot/guide.blood written")
