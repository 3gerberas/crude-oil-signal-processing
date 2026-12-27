"""Build and validate the private ET4900 review edition from its saved outputs."""

import argparse
import io
import os
import subprocess
from pathlib import Path

from pypdf import PdfReader

from reports.build_thesis import screen_links

HERE = Path(__file__).resolve().parent


def check_pdf(pdf, duplex=False):
    reader = PdfReader(io.BytesIO(pdf))
    starts = {
        node.title: reader.get_destination_page_number(node)
        for node in reader.outline
        if not isinstance(node, list)
    }
    chapters = [n for title, n in starts.items() if title.startswith("Chapter ")]
    appendices = [n for title, n in starts.items() if title.startswith("Appendix ")]
    if len(chapters) != 4 or len(appendices) != 4:
        raise ValueError("Expected four chapters and four appendices")
    order = [*chapters, starts["Conclusion"], starts["References"], *appendices]
    if order != sorted(set(order)):
        raise ValueError("Section order is inconsistent")
    body = starts["Conclusion"] - chapters[0]
    if not 70 <= body <= 80:
        raise ValueError(f"Chapters 1–4 take {body} pages")
    if duplex and chapters[0] % 2:
        raise ValueError("Chapter 1 must start on a recto for duplex printing")
    print(f"{len(reader.pages)} PDF pages, {body} body pages")
    for name, n in starts.items():
        if n >= chapters[0]:
            print(f"{n - chapters[0] + 1:3d}  {name}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--duplex", action="store_true", help="Start the body on a recto"
    )
    args = parser.parse_args()
    target = HERE / ("thesis-et4900-duplex.pdf" if args.duplex else "thesis-et4900.pdf")
    compiled = subprocess.check_output(
        [
            "typst",
            "compile",
            "--root",
            str(HERE.parent),
            "--input",
            f"duplex={str(args.duplex).lower()}",
            str(HERE / "main.typ"),
            "-",
            "--format",
            "pdf",
        ],
        env={**os.environ, "SOURCE_DATE_EPOCH": "1767200400"},
    )
    result = screen_links(compiled)
    check_pdf(result, args.duplex)
    target.write_bytes(result)


if __name__ == "__main__":
    main()
