# -----------------------------------------------------------------------------
# DataQualityLab
# A jamovi module for questionnaire data-quality screening and evidence-based
# methodological decision support on careless responding and person fit.
#
# Copyright (C) 2026 Arquímedes De León Chacón Chacón
#
# This file is part of DataQualityLab.
#
# DataQualityLab is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License,
# or (at your option) any later version.
#
# DataQualityLab is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
# See the GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with DataQualityLab.
# If not, see https://www.gnu.org/licenses/.
# -----------------------------------------------------------------------------

"""
DataQualityLab logo: builds the module icon, the jamovi ribbon icon and the
light/dark README logos as SVG, in the suite's visual system (MokkenLab,
EGAnetLab, PLSsemLab): a 256 px rounded tile (#F4F7FB), white shapes with
thick strokes in blue (#6B9DE8) and amber (#E6AC40), a grey handle (#9F9F9F)
with round caps, and the wordmark with the method name in blue.

The mark is a magnifying glass over three data cells (the top-left one is
left empty): two are ordinary (blue) and one is flagged (amber), the screening the module does before any
analysis. Cases are flagged, never deleted.

ES: Logo de DataQualityLab: genera el icono del módulo, el icono de la cinta
de jamovi y los logos claro y oscuro del README con el sistema visual de la
suite. El símbolo es una lupa sobre tres celdas de datos (la de arriba a la
izquierda queda vacía): dos normales (azul) y una señalada (ámbar).

Run: python3 docs/logo/build_logo.py   (writes the SVGs next to this file and
jamovi/icons/dataqualitylab.svg)
"""
from pathlib import Path

OUT = Path(__file__).resolve().parent
ICONS = OUT.parent.parent / "jamovi" / "icons"
BLUE, AMBER, GREY = "#6B9DE8", "#E6AC40", "#9F9F9F"
FONT = "Segoe UI, Helvetica Neue, Arial, sans-serif"
THEMES = {
    "light": dict(fill="#FFFFFF", text="#1F2A44", accent="#4A86E0", tagline="#5B6B85"),
    "dark": dict(fill="#1E2533", text="#E8EDF5", accent="#7FA9EC", tagline="#A9B4C7"),
}
TAGLINE = "Questionnaire data quality screening for jamovi"


def mark(fill, k=1.0):
    """Magnifying glass in a 256 x 256 frame; k thickens strokes for small sizes.
    ES: Lupa en un marco de 256 x 256; k engruesa los trazos en tamaños pequeños."""
    cx, cy, r = 112, 112, 62
    out = [f'<line x1="{cx + 50}" y1="{cy + 50}" x2="212" y2="212" stroke="{GREY}" '
           f'stroke-width="{20 * k:.1f}" stroke-linecap="round"/>',
           f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{fill}" stroke="{BLUE}" stroke-width="{13 * k:.1f}"/>']
    for (dx, dy), col in (((19, -19), BLUE), ((-19, 19), BLUE), ((19, 19), AMBER)):
        out.append(f'<rect x="{cx + dx - 12}" y="{cy + dy - 12}" width="24" height="24" fill="{fill}" '
                   f'stroke="{col}" stroke-width="{9 * k:.1f}"/>')
    return out


def head(w, h):
    return ('<?xml version="1.0" encoding="UTF-8"?>\n'
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" '
            'role="img" aria-label="DataQualityLab">\n  <title>DataQualityLab</title>\n')


def icon():
    return (head(256, 256)
            + '  <rect x="6" y="6" width="244" height="244" rx="52" fill="#F4F7FB" stroke="#D5DEEA" stroke-width="2"/>\n'
            + "".join(f"  {e}\n" for e in mark("#FFFFFF")) + "</svg>\n")


def ribbon():
    # jamovi's Analyses ribbon (menuIcons): viewBox 74 x 44, plain SVG with no metadata.
    # ES: Cinta de análisis de jamovi: 74 x 44, sin metadatos.
    s = 44 / 256 * 1.12
    t = (74 - 256 * s) / 2, (44 - 256 * s) / 2
    return ('<svg version="1.1" viewBox="0 0 74 44" xmlns="http://www.w3.org/2000/svg">\n'
            f'<g transform="translate({t[0]:.2f} {t[1]:.2f}) scale({s:.4f})">'
            + "".join(mark("#FFFFFF", k=1.35)) + "</g>\n</svg>\n")


def logo(theme):
    t = THEMES[theme]
    # Long name: 64 px wordmark, close to ItemSemanticLab (68 px), instead of 94 px.
    # The mark is kept small (about 104 px) so it does not compete with the
    # wordmark, sits about 22 px from it and is centred on the two text lines;
    # the whole logo is shifted left, as MokkenLab does with translate(-48 0).
    # ES: El símbolo es pequeño (unos 104 px) para no competir con el título,
    # queda a unos 22 px de él y centrado en las dos líneas de texto.
    s = 0.58
    tx, ty = 228 - 222 * s, 127 - 133 * s
    return (head(780, 230)
            + '  <g transform="translate(-48 0)">\n'
            + f'  <g transform="translate({tx:.1f} {ty:.1f}) scale({s})">' + "".join(mark(t["fill"])) + "</g>\n"
            + f'  <text x="250" y="128" font-family="{FONT}" font-size="64" font-weight="700" textLength="510" '
            f'lengthAdjust="spacing" fill="{t["text"]}" letter-spacing="-1"><tspan fill="{t["accent"]}">DataQuality</tspan>Lab</text>\n'
            f'  <text x="254" y="172" font-family="{FONT}" font-size="27" fill="{t["tagline"]}" textLength="514" '
            f'lengthAdjust="spacing">{TAGLINE}</text>\n  </g>\n</svg>\n')


if __name__ == "__main__":
    (OUT / "dataqualitylab-icon.svg").write_text(icon(), encoding="utf-8")
    (OUT / "dataqualitylab-logo.svg").write_text(logo("light"), encoding="utf-8")
    (OUT / "dataqualitylab-logo-dark.svg").write_text(logo("dark"), encoding="utf-8")
    ICONS.mkdir(parents=True, exist_ok=True)
    (ICONS / "dataqualitylab.svg").write_text(ribbon(), encoding="utf-8")
