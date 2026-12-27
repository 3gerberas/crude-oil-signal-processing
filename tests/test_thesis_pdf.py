"""The committed PDFs are what their sources compile to.

`thesis.pdf` is committed so the deliverable is wanted without a local Typst
install, which means it can go stale against its
sources. It did on 18 October: the merge that closed THS-37 carried a PDF built
before that issue's review fixes, and nothing noticed for a day. This compiles each document with the
pinned timestamp and compares the bytes, so a PDF left behind by an edit fails
here. It is skipped where Typst is not installed.
"""

from __future__ import annotations

import os
import re
import shutil
import subprocess

import pytest
from pypdf import PdfReader

import config
from reports.build_thesis import screen_links

#: Each committed PDF and the source it is built from.
DOCUMENTS = [
    (config.THESIS / "main.typ", config.THESIS / "thesis.pdf", None),
]


@pytest.mark.skipif(shutil.which("typst") is None, reason="typst is not installed")
@pytest.mark.parametrize(
    ("source", "committed", "root"), DOCUMENTS, ids=lambda p: getattr(p, "name", "")
)
def test_the_committed_pdf_is_what_the_sources_compile_to(
    source, committed, root, tmp_path
):
    built = tmp_path / "built.pdf"
    flags = ["--root", str(root)] if root else []
    subprocess.run(
        ["typst", "compile", *flags, str(source), str(built)],
        env={**os.environ, "SOURCE_DATE_EPOCH": "1767200400"},
        check=True,
    )
    expected = built.read_bytes()
    actual = committed.read_bytes()
    if source.parent == config.THESIS:
        # The original pinned Typst document must be intact, byte for byte.
        assert actual.startswith(expected), (
            "Rebuild with uv run reports/build_thesis.py"
        )
        expected = screen_links(expected)
    assert expected == actual, (
        f"{committed.name} is stale: rebuild it with uv run reports/build_thesis.py"
    )


def test_the_committed_pdf_names_the_candidate_and_shows_no_student_id():
    """The repository is public, so only the copy for the school carries the ID (S-030)."""
    title = PdfReader(config.THESIS / "thesis.pdf").pages[0].extract_text()
    assert "CANDIDATE" in title and "ID:" not in title


def test_thesis_citation_links_match_numbered_entries():
    """Check the final annotations against the printed labels and their destinations."""
    pdf = PdfReader(config.THESIS / "thesis.pdf")
    refs = next(
        pdf.get_destination_page_number(item)
        for item in pdf.outline
        if not isinstance(item, list) and item.title == "References"
    )
    entries = {}
    citations = []
    colours = set()
    for page_no, page in enumerate(pdf.pages):
        for obj in page.get("/Annots", []):
            link = obj.get_object()
            title = link.get("/Contents", "")
            if "/C" in link:
                colours.add(tuple(link["/C"]))
                assert link["/Border"] == [0, 0, 1]
                assert not link["/F"] & 4, "Link borders must not print"
            # Typst creates a backlink at the printed number of every reference.
            if page_no >= refs and "/C" not in link and re.fullmatch(r"\[\d+\]", title):
                number = int(title[1:-1])
                assert number == len(entries) + 1
                entries[number] = (page_no, link["/Rect"])
            if link.get("/C") == [0, 1, 0]:
                number = int(re.match(r"\[(\d+)", title)[1])
                dest = link["/Dest"]
                citations.append(
                    (
                        number,
                        pdf.get_page_number(dest[0].get_object()),
                        dest[2],
                        dest[3],
                    )
                )

    assert colours == {(1, 0, 0), (0, 1, 0), (0, 1, 1)}
    assert entries and list(dict.fromkeys(c[0] for c in citations)) == list(entries)
    for number, target, x, y in citations:
        page_no, (left, bottom, right, top) = entries[number]
        # Typst scrolls to just above the entry, leaving a small margin above
        # its backlink. The destination must still identify this exact row.
        assert target == page_no and left <= x <= right, number
        assert 0 <= y - top < (top - bottom) / 2, number


def test_the_roll_date_table_starts_with_more_than_a_row():
    """Its title and header once stood at the foot of a page with a single row under them."""
    pdf = PdfReader(config.THESIS / "thesis.pdf")
    title = "Contract identity and roll dates"
    page = next(
        text
        for text in (p.extract_text() for p in reversed(pdf.pages))
        if title in " ".join(text.split())
    )
    assert page.count("Expiration rule") >= 10
