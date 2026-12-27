"""Build the thesis with the reference document's screen-only link borders.

uv run reports/build_thesis.py                    # thesis.pdf, the committed copy, without the student ID
uv run reports/build_thesis.py --student-id <ID>  # thesis-submission.pdf, for the school; git ignores it
"""

import argparse
import io
import os
import re
import subprocess
from pathlib import Path

from pypdf import PdfReader, PdfWriter
from pypdf.generic import ArrayObject, NameObject, NumberObject, RectangleObject

THESIS = Path(__file__).resolve().parent / "thesis"
GREEN = (0, 1, 0)
RED = (1, 0, 0)
CYAN = (0, 1, 1)


CITATION = re.compile(r"\[(\d+)[,\]]")
CROSS_REF = re.compile(
    r"(?:Section|Table|Equation|Chapter|Appendix|Figure|Listing) (.+)"
)


def _number_boxes(page):
    """Collect numeric text positions using Typst's PDF text runs, including table notes."""
    boxes = []

    def visit(text, cm, tm, font, size):
        text = text.strip()
        x, y = cm[4:6]
        if match := CITATION.match(text):
            # Times New Roman uses a 1/3-em bracket and 1/2-em digits.
            x += size / 3
            end = x + len(match[1]) * size / 2
            boxes.append(("[" + match[1], x, y, end, size))
        elif text:
            # The cross-reference number ends at the right edge of its link.
            boxes.append((text, x, y, None, size))

    page.extract_text(visitor_text=visit)
    return boxes


def _number_rect(boxes, link, key):
    left, bottom, right, top = link["/Rect"]
    for text, x, y, end, size in boxes:
        if not (left - 0.1 <= x < right and bottom <= y < top):
            continue
        if text != key and not text.endswith(" " + key):
            continue
        if end is None:
            # The PDF text matrix can be shared with the word "Section".
            # Measure back from the link end using Times New Roman advances.
            widths = {
                ".": 0.25,
                "(": 0.333,
                ")": 0.333,
                "A": 0.722,
                "B": 0.667,
                "C": 0.667,
            }
            x = right - size * sum(widths.get(c, 0.5) for c in key)
        return x - 1, y - 1, (end or right) + 1, y + size * 0.69 + 1
    # Split links can also cover parts of a hyphenated label or a page locator.
    return None


def _border(link, colour, rect):
    link[NameObject("/Rect")] = RectangleObject(rect)
    link[NameObject("/Border")] = ArrayObject(map(NumberObject, (0, 0, 1)))
    link[NameObject("/C")] = ArrayObject(map(NumberObject, colour))
    # Clear the annotation's Print flag. The underlying text always prints.
    link[NameObject("/F")] = NumberObject(link.get("/F", 0) & ~4)


def screen_links(compiled: bytes) -> bytes:
    """Append only annotation changes. Keep the entire original Typst PDF intact."""
    reader = PdfReader(io.BytesIO(compiled))
    sections = {
        item.title: reader.get_destination_page_number(item)
        for item in reader.outline
        if not isinstance(item, list)
    }
    first_chapter = next(
        n for title, n in sections.items() if title.startswith("Chapter 1 ")
    )
    refs = range(
        sections["References"],
        next(n for title, n in sections.items() if title.startswith("Appendix A")),
    )
    writer = PdfWriter(reader, incremental=True)
    for index, page in enumerate(writer.pages):
        boxes = None
        for obj in page.get("/Annots", []):
            link = obj.get_object()
            if link.get("/Subtype") != "/Link":
                continue
            title = link.get("/Contents", "").strip()
            left, bottom, right, top = link["/Rect"]
            if link.get("/A", {}).get("/S") == "/URI":
                colour = CYAN
            elif index in refs:
                # The reference list has plain numbered labels with invisible backlinks.
                continue
            elif index < first_chapter:
                colour = RED
            else:
                if match := CITATION.match(title):
                    key, colour = "[" + match[1], GREEN
                elif match := CROSS_REF.fullmatch(title):
                    key, colour = match[1], RED
                else:
                    # Names in narrative citations keep their invisible link.
                    continue
                if boxes is None:
                    boxes = _number_boxes(page)
                rect = _number_rect(boxes, link, key)
                if rect:
                    _border(link, colour, rect)
                continue
            # Do not let two consecutive linked lines share a border.
            _border(link, colour, (left - 0.7, bottom + 1.2, right + 0.7, top - 1.2))

    output = io.BytesIO()
    writer.write(output)
    return output.getvalue()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--student-id", help="print this ID on the title page")
    student_id = parser.parse_args().student_id
    inputs = ["--input", f"student-id={student_id}"] if student_id else []
    name = "thesis-submission.pdf" if student_id else "thesis.pdf"
    compiled = subprocess.check_output(
        ["typst", "compile", *inputs, str(THESIS / "main.typ"), "-", "--format", "pdf"],
        env={**os.environ, "SOURCE_DATE_EPOCH": "1767200400"},
    )
    (THESIS / name).write_bytes(screen_links(compiled))


if __name__ == "__main__":
    main()
