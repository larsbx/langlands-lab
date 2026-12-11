"""Check documentation structure, not truth or priority of the conjectures.

The literature status can evolve. These tests prevent duplicate tracking IDs,
lost references, malformed rows and disappearing entry points, not status changes.
"""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REGISTER = ROOT / "docs" / "conjectures.md"
ID = r"LG-[ALGFUR][0-9]{2}"


def register_rows():
    for line in REGISTER.read_text(encoding="utf-8").splitlines():
        if line.startswith("| LG-"):
            yield [part.strip() for part in line.strip("|").split("|")]


def test_register_ids_and_status_boundaries():
    """Verify register IDs and explicit literature/local status structure."""
    rows = list(register_rows())
    assert rows, "missing conjecture register rows"
    ids = [row[0] for row in rows]
    assert len(ids) == len(set(ids))
    assert {entry[3] for entry in ids} == set("ALGFUR")
    for row in rows:
        entry = row[0]
        assert re.fullmatch(ID, entry), row
        kind = entry[3]
        assert len(row) == (3 if kind == "U" else 4), row
        assert all(row), row
        if kind == "R":
            # Lab obligations have an acceptance boundary and a link to the
            # literature map; they do not inherit its proof status.
            assert re.search(ID, row[3]), row
        else:
            status = row[1 if kind == "U" else 2]
            assert status.startswith(
                ("ESTABLISHED", "PARTIAL", "OPEN", "ANNOUNCED", "PREPRINT CLAIM")
            ), row
            if kind == "F":
                assert status.startswith(("ANNOUNCED", "PREPRINT CLAIM")), row
                assert "https://" in status, row


def test_register_references_and_entry_points():
    """Verify relative documentation links and non-dangling tracking IDs."""
    ids = {row[0] for row in register_rows()}
    docs = (REGISTER, ROOT / "README.md", ROOT / "docs" / "roadmap.md",
            ROOT / "docs" / "dossier.md")
    for doc in docs:
        text = doc.read_text(encoding="utf-8")
        assert set(re.findall(ID, text)) <= ids, doc
        if doc != REGISTER:
            link = "docs/conjectures.md" if doc.parent == ROOT else "conjectures.md"
            assert f"]({link})" in text, doc
    for target in re.findall(r"\]\(([^)]+\.md)(?:#[^)]*)?\)",
                             REGISTER.read_text(encoding="utf-8")):
        if "://" not in target:
            assert (REGISTER.parent / target).is_file(), target
