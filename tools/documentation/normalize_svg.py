#!/usr/bin/env python3
"""Convert legacy Mermaid HTML-label SVG to portable native SVG.

Preserves all geometry/transforms and all label words. The byte-exact legacy
SVG is identified by its immutable Git blob in diagram-pairs.json, not a
working-tree backup. This is a presentation conversion, not a Mermaid layout
engine. The recorded pair must be re-reviewed if its MMD changes.
"""
from pathlib import Path
from xml.etree import ElementTree as ET
import re
import sys
import unicodedata

SVG = "http://www.w3.org/2000/svg"
XHTML = "http://www.w3.org/1999/xhtml"
ET.register_namespace("", SVG)
ET.register_namespace("xlink", "http://www.w3.org/1999/xlink")


def weight(text):
    return sum(0.35 if c.isspace() or c in "ilI.,:;!|" else 1.0 if unicodedata.east_asian_width(c) in "WF" else 0.88 if c in "WMЖШЩ%" else 0.58 for c in text)


def lines_for(text, count):
    # Partition words into the measured original number of lines, minimizing
    # the maximum approximate line width. Never drop or reorder a label word.
    words = text.split()
    count = min(max(1, count), len(words))
    if count <= 1:
        return [" ".join(words)]
    n = len(words)
    dp = {(0, 0): (0, [])}
    for k in range(1, count + 1):
        for j in range(k, n + 1):
            candidates = []
            for i in range(k - 1, j):
                if (k - 1, i) in dp:
                    line = " ".join(words[i:j])
                    m, prior = dp[k - 1, i]
                    candidates.append((max(m, weight(line)), prior + [line]))
            dp[k, j] = min(candidates, key=lambda x: x[0])
    return dp[count, n][1]


def label_text(node):
    return " ".join("".join(node.itertext()).split())


def convert(data):
    tree = ET.fromstring(data)
    original = []
    converted = []
    # Explicit background works in non-browser viewers as well.
    vb = tree.attrib.get("viewBox", "").split()
    if len(vb) == 4:
        tree.insert(0, ET.Element(f"{{{SVG}}}rect", dict(zip(("x", "y", "width", "height"), vb)) | {"fill": "white"}))
    for parent in list(tree.iter()):
        for node in list(parent):
            if node.tag != f"{{{SVG}}}foreignObject":
                continue
            label = label_text(node)
            index = list(parent).index(node)
            parent.remove(node)
            if not label:
                continue
            original.append(label)
            w, h = float(node.attrib["width"]), float(node.attrib["height"])
            if w <= 0 or h <= 0:
                raise ValueError(f"zero-size nonempty label {label}")
            style = next(iter(node)).attrib.get("style", "")
            center = "text-align: start" not in style and "text-align: left" not in style
            edge = "edgeLabel" in " ".join(x.attrib.get("class", "") for x in node.iter())
            # Original Mermaid labels normally have 24 or 21 px line boxes.
            step = 21 if edge and (abs(h / 21 - round(h / 21)) < .05) else 24
            line_count = max(1, round(h / step))
            lines = lines_for(label, line_count)
            font = min(16, 14 if step == 21 else 16, h / len(lines) * .70)
            line_h = h / len(lines)
            g = ET.Element(f"{{{SVG}}}g", {"class": "portable-svg-label", "aria-label": label})
            if edge:
                ET.SubElement(g, f"{{{SVG}}}rect", {"width": str(w), "height": str(h), "fill": "white"})
            for i, line in enumerate(lines):
                x = w / 2 if center else 0
                y = line_h * (i + .5) + font * .32
                attrs = {"x": f"{x:.4f}", "y": f"{y:.4f}", "text-anchor": "middle" if center else "start",
                         "font-family": "Arial, 'Liberation Sans', sans-serif", "font-size": f"{font:.4f}",
                         "fill": "#242424", "stroke": "none"}
                # Fit long text inside its measured label box while retaining
                # every glyph. No clipping boxes are introduced.
                estimate = weight(line) * font
                if estimate > w * .95:
                    attrs["textLength"] = f"{w*.97:.4f}"
                    attrs["lengthAdjust"] = "spacingAndGlyphs"
                t = ET.SubElement(g, f"{{{SVG}}}text", attrs)
                t.text = line
            parent.insert(index, g)
            converted.append(" ".join(lines))
    if original != converted or tree.findall(f".//{{{SVG}}}foreignObject"):
        raise ValueError("foreignObject conversion lost label text")
    return ET.tostring(tree, encoding="utf-8", xml_declaration=True), len(original)


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit("usage: normalize_svg.py input.svg output.svg")
    data, labels = convert(Path(sys.argv[1]).read_bytes())
    Path(sys.argv[2]).write_bytes(data)
    print(f"Converted {labels} nonempty labels")
