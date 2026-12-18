#!/usr/bin/env python3
"""Draws the original question diagrams (no third-party artwork).

Run from the repo root:  python3 tool/make_diagrams.py
Writes PNGs into assets/question_bank/diagrams/.

Every figure is our own drawing in the app's muted ink (a warm grey on an
off-white card) so it reads in both themes. The questions referencing them
carry the caption and alt text; the image itself never holds text that the
question needs.
"""
import json
import math
import os
import sys
from PIL import Image, ImageDraw, ImageFont

OUT = os.path.join('assets', 'question_bank', 'diagrams')
FONT_PATH = '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
INK = (85, 85, 95)
ACCENT = (109, 94, 160)
CARD = (255, 255, 255)
GRID = (200, 196, 210)
W, H = 800, 420


def font(size):
    return ImageFont.truetype(FONT_PATH, size)


def canvas():
    img = Image.new('RGB', (W, H), CARD)
    return img, ImageDraw.Draw(img)


def save(img, name):
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, name)
    img.save(path, optimize=True)
    print('wrote', path)


def right_triangle():
    img, d = canvas()
    f = font(30)
    fs = font(24)
    a = (160, 340)   # right-angle vertex
    b = (660, 340)   # end of adjacent
    c = (160, 90)    # end of opposite
    d.line([a, b, c, a], fill=INK, width=4)
    # right-angle mark
    d.rectangle([a[0], a[1] - 36, a[0] + 36, a[1]], outline=INK, width=3)
    # angle at b
    d.arc([b[0] - 90, b[1] - 90, b[0] + 90, b[1] + 90], 180, 216, fill=ACCENT, width=4)
    d.text((b[0] - 74, b[1] - 62), 'θ', font=f, fill=ACCENT)
    d.text((380, 350), 'adjacent', font=fs, fill=INK)
    d.text((62, 200), 'opposite', font=fs, fill=INK)
    d.text((430, 160), 'hypotenuse', font=fs, fill=INK)
    save(img, 'right_triangle.png')


def punnett():
    img, d = canvas()
    f = font(30)
    fs = font(26)
    left, top, cell = 240, 130, 110
    # header letters
    d.text((left + 40, top - 44), 'A', font=f, fill=ACCENT)
    d.text((left + cell + 40, top - 44), 'a', font=f, fill=ACCENT)
    d.text((left - 44, top + 42), 'A', font=f, fill=ACCENT)
    d.text((left - 44, top + cell + 42), 'a', font=f, fill=ACCENT)
    for r in range(3):
        d.line([(left, top + r * cell), (left + 2 * cell, top + r * cell)], fill=INK, width=3)
    for c in range(3):
        d.line([(left + c * cell, top), (left + c * cell, top + 2 * cell)], fill=INK, width=3)
    cells = [['AA', 'Aa'], ['Aa', 'aa']]
    for r in range(2):
        for c in range(2):
            d.text((left + c * cell + 22, top + r * cell + 36), cells[r][c], font=f, fill=INK)
    save(img, 'punnett_aa.png')


def series_circuit():
    img, d = canvas()
    fs = font(26)
    # outer loop
    d.rectangle([120, 90, 680, 330], outline=INK, width=4)
    # battery on the left side
    d.line([(120, 190), (120, 230)], fill=CARD, width=8)
    d.line([(100, 196), (140, 196)], fill=INK, width=5)
    d.line([(110, 224), (130, 224)], fill=INK, width=3)
    d.text((60, 196), 'V', font=fs, fill=ACCENT)
    # resistor boxes top and bottom
    d.rectangle([300, 74, 420, 106], outline=INK, width=4)
    d.text((330, 34), 'R1', font=fs, fill=INK)
    d.rectangle([300, 314, 420, 346], outline=INK, width=4)
    d.text((330, 356), 'R2', font=fs, fill=INK)
    save(img, 'series_circuit.png')


# --- spec-style figures ------------------------------------------------------
#
# Every figure below is a spec built from the same primitive vocabulary, so a
# variant (labels omitted, an arrow dropped, a brand-new setup) is data, not a
# new hand-drawn file. `--check` regenerates everything in memory and compares
# pixels with the files on disk, so an asset can never silently drift.


class Figure:
    """Primitive vocabulary shared by every generated diagram."""

    def __init__(self, width=W, height=H):
        self.img = Image.new('RGB', (width, height), CARD)
        self.draw = ImageDraw.Draw(self.img)
        self._text_boxes = []

    def line(self, points, width=3, fill=INK, dashed=False):
        if not dashed:
            if len(points) > 2:
                for a, b in zip(points[:-1], points[1:]):
                    self.draw.line([a, b], fill=fill, width=width)
            else:
                self.draw.line(points, fill=fill, width=width)
            return
        for a, b in zip(points[:-1], points[1:]):
            dx, dy = b[0] - a[0], b[1] - a[1]
            dist = math.hypot(dx, dy)
            if dist == 0:
                continue
            ux, uy = dx / dist, dy / dist
            pos, dash, gap = 0.0, 14.0, 10.0
            while pos < dist:
                end = min(pos + dash, dist)
                self.draw.line(
                    [(a[0] + ux * pos, a[1] + uy * pos),
                     (a[0] + ux * end, a[1] + uy * end)],
                    fill=fill, width=width)
                pos = end + gap

    def _head(self, tip, angle, fill, size=16):
        spread = math.radians(24)
        for sign in (-1, 1):
            p = (tip[0] - size * math.cos(angle + sign * spread),
                 tip[1] - size * math.sin(angle + sign * spread))
            self.draw.line([tip, p], fill=fill, width=3)

    def arrow(self, a, b, width=3, fill=INK):
        self.draw.line([a, b], fill=fill, width=width)
        self._head(b, math.atan2(b[1] - a[1], b[0] - a[0]), fill)

    def ray(self, points, width=2, fill=ACCENT, head=True):
        for a, b in zip(points[:-1], points[1:]):
            self.draw.line([a, b], fill=fill, width=width)
        if head and len(points) >= 2:
            self._head(points[-1],
                       math.atan2(points[-1][1] - points[-2][1],
                                  points[-1][0] - points[-2][0]), fill, size=12)

    def label(self, text, xy, size=24, fill=INK, backdrop=False):
        f = font(size)
        box = self.draw.textbbox(xy, text, font=f)
        if backdrop:
            # A label over graph lines/shading stays readable: clear its box.
            self.draw.rectangle(
                [box[0] - 2, box[1] - 1, box[2] + 2, box[3] + 1], fill=CARD)
        self.draw.text(xy, text, font=f, fill=fill)
        self._text_boxes.append((text, box))

    def resistor(self, center, horizontal=True, length=110, breadth=34,
                 label=None):
        cx, cy = center
        if horizontal:
            box = [cx - length // 2, cy - breadth // 2,
                   cx + length // 2, cy + breadth // 2]
        else:
            box = [cx - breadth // 2, cy - length // 2,
                   cx + breadth // 2, cy + length // 2]
        self.draw.rectangle(box, outline=INK, width=4)
        if label:
            spot = ((cx - 14, cy - breadth // 2 - 34) if horizontal
                    else (cx + breadth // 2 + 8, cy - 14))
            self.label(label, spot)

    def battery(self, center, vertical=True, label=None):
        cx, cy = center
        if vertical:
            self.draw.line([(cx - 22, cy - 12), (cx + 22, cy - 12)],
                           fill=INK, width=5)
            self.draw.line([(cx - 11, cy + 12), (cx + 11, cy + 12)],
                           fill=INK, width=3)
        else:
            self.draw.line([(cx - 12, cy - 22), (cx - 12, cy + 22)],
                           fill=INK, width=5)
            self.draw.line([(cx + 12, cy - 11), (cx + 12, cy + 11)],
                           fill=INK, width=3)
        if label:
            self.label(label, (cx + 26, cy - 14), fill=ACCENT)

    def capacitor(self, center, vertical=True, label=None):
        cx, cy = center
        if vertical:
            self.draw.line([(cx - 20, cy - 8), (cx + 20, cy - 8)],
                           fill=INK, width=4)
            self.draw.line([(cx - 20, cy + 8), (cx + 20, cy + 8)],
                           fill=INK, width=4)
        if label:
            self.label(label, (cx + 26, cy - 14), fill=ACCENT)

    def lens(self, center, height=180, convex=True, label=None):
        cx, cy = center
        top, bottom = cy - height // 2, cy + height // 2
        if convex:
            self.draw.arc([cx - 44, top, cx + 44, bottom], -90, 90,
                          fill=INK, width=4)
            self.draw.arc([cx - 44, top, cx + 44, bottom], 90, 270,
                          fill=INK, width=4)
        else:
            self.draw.arc([cx - 84, top, cx - 4, bottom], -90, 90,
                          fill=INK, width=4)
            self.draw.arc([cx + 4, top, cx + 84, bottom], 90, 270,
                          fill=INK, width=4)
        if label:
            self.label(label, (cx - 62, top - 36))

    def principal_axis(self, y, x0=60, x1=740):
        self.line([(x0, y), (x1, y)], width=2, dashed=True)

    def _check_layout(self):
        """Labels must stay on the canvas and never overlap each other."""
        width, height = self.img.size
        problems = []
        for text, box in self._text_boxes:
            if box[0] < 0 or box[1] < 0 or box[2] > width or box[3] > height:
                problems.append(f'"{text}" leaves the canvas: {box}')
        for i in range(len(self._text_boxes)):
            for j in range(i + 1, len(self._text_boxes)):
                (t1, b1), (t2, b2) = self._text_boxes[i], self._text_boxes[j]
                pad = 2
                if (b1[0] - pad < b2[2] and b2[0] - pad < b1[2]
                        and b1[1] - pad < b2[3] and b2[1] - pad < b1[3]):
                    problems.append(f'"{t1}" overlaps "{t2}": {b1} vs {b2}')
        if problems:
            raise ValueError('layout problems: ' + '; '.join(problems))

    def save(self, name):
        self._check_layout()
        save(self.img, name)


def _circuit(omitted=frozenset(), parallel=False):
    f = Figure()
    f.line([(140, 110), (660, 110), (660, 320), (140, 320), (140, 110)],
           width=4)
    f.battery((140, 215))
    if 'battery_label' not in omitted:
        f.label('V', (66, 200), fill=ACCENT)
    if parallel:
        f.resistor((400, 110), horizontal=True,
                   label=None if 'r1_label' in omitted else 'R1')
        f.line([(330, 110), (330, 220), (470, 220), (470, 110)], width=4)
        f.resistor((400, 220), horizontal=True,
                   label=None if 'r2_label' in omitted else 'R2')
    else:
        f.resistor((400, 110), horizontal=True,
                   label=None if 'r1_label' in omitted else 'R1')
        f.resistor((400, 320), horizontal=True,
                   label=None if 'r2_label' in omitted else 'R2')
    if 'switch' not in omitted:
        f.line([(560, 320), (600, 320)], width=4)
        f.line([(600, 320), (640, 296)], width=4)
        f.draw.ellipse([634, 290, 646, 302], outline=INK, width=3)
        f.draw.ellipse([554, 314, 566, 326], outline=INK, width=3)
    return f


def _lens_figure(omitted=frozenset(), concave=False):
    """Thin-lens ray diagram with geometry that actually adds up.

    Object O at 200 px from the lens, focal distance 120 px, object height
    60 px. Convex: image at v = uf/(u-f) = 300 px, inverted, 90 px tall, so
    all three standard rays meet exactly at its tip. Concave: virtual image
    75 px on the object side, upright, 22.5 px tall, where the backward
    extensions of the diverging rays meet.
    """
    f = Figure()
    axis_y = 210
    lens_x = 400
    focal = 120
    obj_x, obj_h = 200, 60
    top = axis_y - obj_h
    f.principal_axis(axis_y)
    f.lens((lens_x, axis_y), height=200, convex=not concave)
    f.arrow((obj_x, axis_y), (obj_x, top))
    if 'object' not in omitted:
        f.label('O', (obj_x - 34, top - 34))
    near_f, far_f = lens_x - focal, lens_x + focal
    if 'focal' not in omitted:
        for x in (near_f, far_f):
            f.draw.ellipse([x - 5, axis_y - 5, x + 5, axis_y + 5], fill=INK)
            f.label('F', (x - 8, axis_y + 14), size=20)
    if 'rays' not in omitted:
        u = lens_x - obj_x
        if concave:
            v = -u * focal / (u + focal)       # -75
            img_h = obj_h * abs(v) / u         # 22.5
            img_x = lens_x + v                # 325
            tip_y = axis_y - img_h
            # Parallel ray: diverges as if it came from the near F.
            slope = (top - axis_y) / (lens_x - near_f)
            f.ray([(obj_x, top), (lens_x, top),
                   (640, top + (640 - lens_x) * slope)])
            # Centre ray: straight through, then diverges.
            slope2 = (axis_y - top) / (lens_x - obj_x)
            f.ray([(obj_x, top), (lens_x, axis_y),
                   (640, axis_y + (640 - lens_x) * slope2)])
            # Backward extensions meet at the virtual image tip.
            f.line([(lens_x, top), (img_x, tip_y)], width=1, dashed=True,
                   fill=GRID)
            f.line([(lens_x, axis_y), (img_x, tip_y)], width=1, dashed=True,
                   fill=GRID)
            f.line([(img_x, axis_y), (img_x, tip_y)], width=2, fill=GRID)
        else:
            v = u * focal / (u - focal)        # 300
            img_h = obj_h * v / u             # 90
            img_x = lens_x + v                # 700
            tip_y = axis_y + img_h            # 300 (inverted)
            # 1) parallel in, through the far F.
            f.ray([(obj_x, top), (lens_x, top), (img_x, tip_y)])
            # 2) through the lens centre, undeviated.
            f.ray([(obj_x, top), (lens_x, axis_y), (img_x, tip_y)])
            # 3) through the near F, then parallel to the axis.
            hit_y = top + (lens_x - obj_x) * (axis_y - top) / (near_f - obj_x)
            f.ray([(obj_x, top), (lens_x, hit_y), (img_x, hit_y)])
            f.arrow((img_x, axis_y), (img_x, tip_y), fill=GRID)
            if 'image' not in omitted:
                f.label('I', (img_x + 8, tip_y + 8), size=20)
    return f


def circuit_full():
    return _circuit()


def circuit_omitted():
    return _circuit(omitted={'r2_label', 'switch'})


def circuit_new():
    return _circuit(parallel=True)


def lens_full():
    return _lens_figure()


def lens_omitted():
    return _lens_figure(omitted={'focal'})


def lens_new():
    return _lens_figure(concave=True)


SPEC_FIGURES = {
    'circuit_series_full.png': (circuit_full, {'family': 'circuit',
        'caption': 'Series circuit: battery V, resistors R1 and R2, switch.',
        'omitted': []}),
    'circuit_series_omit.png': (circuit_omitted, {'family': 'circuit',
        'caption': 'The same series circuit with the R2 label and the switch '
                   'left out - name what is missing.',
        'omitted': ['R2 label', 'switch']}),
    'circuit_parallel_new.png': (circuit_new, {'family': 'circuit',
        'caption': 'New setup: R1 and R2 in parallel across the battery.',
        'omitted': []}),
    'ray_convex_full.png': (lens_full, {'family': 'ray-optics',
        'caption': 'Convex lens with object O, focal points F and three rays.',
        'omitted': []}),
    'ray_convex_omit.png': (lens_omitted, {'family': 'ray-optics',
        'caption': 'Convex lens with the focal points left out - locate F '
                   'from the ray paths.',
        'omitted': ['focal points']}),
    'ray_concave_new.png': (lens_new, {'family': 'ray-optics',
        'caption': 'New setup: concave lens, rays diverging after refraction.',
        'omitted': []}),
}


def _incline(omitted=frozenset(), applied_force=False):
    f = Figure()
    base_y = 330
    apex = (640, 120)
    if not applied_force:
        f.line([(120, base_y), apex, (apex[0], base_y)], width=4)
    if applied_force:
        # New setup: block on a horizontal surface, force at an angle.
        f.line([(120, 330), (700, 330)], width=4)
        f.draw.rectangle([300, 250, 420, 330], outline=INK, width=4)
        f.arrow((360, 290), (360 + 120, 290 - 90))
        if 'labels' not in omitted:
            f.label('F', (492, 214), fill=ACCENT)
            f.label('θ', (398, 270), size=20, fill=ACCENT)
            f.arrow((360, 290), (360, 170), fill=ACCENT)
            f.label('N', (330, 140), fill=ACCENT)
            f.arrow((360, 290), (360, 390), fill=ACCENT)
            f.label('mg', (330, 380), fill=ACCENT)
        f.draw.arc([300, 250, 420, 330], 0, 37, fill=ACCENT, width=3)
        return f
    # The block sits ON the incline: a rectangle rotated to the ramp angle,
    # centred on the incline line, so the ramp is never drawn through it.
    import math as _m
    a = (120, base_y)
    b = apex
    dx, dy = b[0] - a[0], b[1] - a[1]
    length = _m.hypot(dx, dy)
    ux, uy = dx / length, dy / length          # up the slope
    nx, ny = uy, -ux                           # surface normal (up-left)
    centre = (a[0] + dx * 0.5, a[1] + dy * 0.5)
    half_len, half_thick = 62, 34
    corners = []
    for sl, st in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
        corners.append((
            centre[0] + sl * half_len * ux + st * half_thick * nx,
            centre[1] + sl * half_len * uy + st * half_thick * ny,
        ))
    f.draw.polygon(corners, outline=INK, width=4)
    # Weight (down), normal (perpendicular to the ramp), friction (up the
    # slope: the block is ready to slide down).
    f.arrow(centre, (centre[0] + 20, centre[1] + 110))
    f.arrow(centre, (centre[0] + nx * 120, centre[1] + ny * 120))
    f.arrow(centre, (centre[0] + ux * 130, centre[1] + uy * 130))
    if 'labels' not in omitted:
        f.label('mg', (centre[0] + 30, centre[1] + 112), fill=ACCENT)
        f.label('N', (centre[0] + nx * 120 - 24, centre[1] + ny * 120 - 30),
                fill=ACCENT)
        f.label('f', (centre[0] + ux * 130 + 8, centre[1] + uy * 130 - 22),
                fill=ACCENT)
        # theta is the angle between the ramp and the horizontal base.
        f.draw.arc([a[0], a[1] - 90, a[0] + 180, a[1] + 90], -22, 0,
                   fill=ACCENT, width=3)
        f.label('θ', (a[0] + 68, a[1] - 78), size=22, fill=ACCENT)
    return f


def _wave_figure(omitted=frozenset(), beats=False):
    f = Figure()
    axis_y = 210
    f.arrow((80, axis_y), (720, axis_y), fill=INK)
    f.arrow((80, axis_y), (80, 80), fill=INK)
    if beats:
        points = []
        for x in range(120, 700, 4):
            envelope = math.cos((x - 120) * math.pi / 260)
            points.append((x, axis_y - 90 * envelope * math.sin((x - 120) * math.pi / 60)))
    else:
        points = [
            (x, axis_y - 90 * math.sin((x - 120) * math.pi / 150))
            for x in range(120, 700, 4)
        ]
    f.line(points, width=3, fill=ACCENT)
    if 'labels' not in omitted and not beats:
        f.line([(120, axis_y + 118), (420, axis_y + 118)], width=2, fill=INK)
        f.label('λ', (256, axis_y + 92), size=22, backdrop=True)
        f.arrow((112, axis_y), (112, axis_y - 90), fill=INK)
        f.label('A', (46, axis_y - 60), size=20)
    return f


def _graph(omitted=frozenset(), pv=False):
    f = Figure()
    origin = (120, 340)
    f.arrow(origin, (660, 340), fill=INK)
    f.arrow(origin, (120, 90), fill=INK)
    if pv:
        f.line([(160, 300), (160, 160), (520, 160), (520, 300), (160, 300)], width=4, fill=ACCENT)
        if 'labels' not in omitted:
            f.label('p', (80, 90), size=24)
            f.label('V', (650, 350), size=24)
            f.label('1', (140, 310), size=18)
            f.label('2', (500, 310), size=18)
        return f
    f.line([(120, 340), (600, 130)], width=4, fill=ACCENT)
    if 'labels' not in omitted:
        f.label('V', (80, 90), size=24)
        f.label('I', (650, 350), size=24)
        f.label('R = slope', (330, 180), size=20, fill=ACCENT)
    return f


def _levels(omitted=frozenset()):
    f = Figure()
    # E1 is the ground state: the lowest line. E3 is the highest.
    levels = [(320, 'E1'), (240, 'E2'), (140, 'E3')]
    for y, name in levels:
        f.line([(220, y), (560, y)], width=4)
        if 'labels' not in omitted:
            f.label(name, (170, y - 12), size=20)
    # Emission: the electron falls from the excited E3 to the ground E1.
    f.arrow((390, 140), (390, 320), fill=ACCENT)
    if 'photon' not in omitted:
        f.label('hν', (404, 184), size=20, fill=ACCENT)
    return f


def incline_full():
    return _incline()


def incline_omit():
    return _incline(omitted={'labels'})


def incline_new():
    return _incline(applied_force=True)


def wave_full():
    return _wave_figure()


def wave_omit():
    return _wave_figure(omitted={'labels'})


def wave_new():
    return _wave_figure(beats=True)


def graph_vi():
    return _graph()


def graph_pv():
    return _graph(pv=True)


def levels_full():
    return _levels()


def levels_omit():
    return _levels(omitted={'photon'})


SPEC_FIGURES_EXTRA = {
    'freebody_incline_full.png': (incline_full, {'family': 'free-body', 'caption': 'Block on a rough incline with weight, normal and friction drawn.', 'omitted': []}),
    'freebody_incline_omit.png': (incline_omit, {'family': 'free-body', 'caption': 'The same block with every force label left out - name each force.', 'omitted': ['force labels']}),
    'freebody_force_angle_new.png': (incline_new, {'family': 'free-body', 'caption': 'New setup: a block on flat ground with a pulling force at angle theta.', 'omitted': []}),
    'wave_snapshot_full.png': (wave_full, {'family': 'waves', 'caption': 'A wave snapshot with amplitude A and wavelength lambda marked.', 'omitted': []}),
    'wave_snapshot_omit.png': (wave_omit, {'family': 'waves', 'caption': 'The same wave with the A and lambda marks left out.', 'omitted': ['amplitude mark', 'wavelength mark']}),
    'wave_beats_new.png': (wave_new, {'family': 'waves', 'caption': 'New setup: two close frequencies produce a beats envelope.', 'omitted': []}),
    'graph_vi.png': (graph_vi, {'family': 'graph', 'caption': 'V-I characteristic: a straight line through the origin, slope R.', 'omitted': []}),
    'graph_pv_cycle.png': (graph_pv, {'family': 'graph', 'caption': 'A rectangular p-V cycle 1 -> 2 -> 1.', 'omitted': []}),
    'energy_levels_full.png': (levels_full, {'family': 'energy-levels', 'caption': 'Three energy levels with a photon emitted in a downward transition.', 'omitted': []}),
    'energy_levels_omit.png': (levels_omit, {'family': 'energy-levels', 'caption': 'The same levels with the photon label left out - what is the arrow?', 'omitted': ['photon label']}),
}


def _magnetic(omitted=frozenset(), loop=False):
    f = Figure()
    centre = (400, 210)
    if loop:
        # New setup: field of a current loop - circles crossing the plane.
        f.draw.ellipse([centre[0] - 120, centre[1] - 60, centre[0] + 120,
                        centre[1] + 60], outline=INK, width=4)
        f.arrow((centre[0] + 120, centre[1]), (centre[0] + 160, centre[1] - 40))
        if 'labels' not in omitted:
            f.label('I', (centre[0] + 124, centre[1] - 60), fill=ACCENT)
            f.label('B out of the page', (180, 330))
        return f
    f.draw.ellipse([centre[0] - 6, centre[1] - 6, centre[0] + 6, centre[1] + 6],
                   fill=INK)
    # Current OUT of the page: the field circles are anticlockwise as seen by
    # the reader. At the top of a circle the tangent points LEFT; on the right
    # side it points UP (image y grows downward).
    f.arrow((centre[0], centre[1] - 6), (centre[0] - 60, centre[1] - 6))
    for radius in (70, 130, 190):
        f.draw.ellipse([centre[0] - radius, centre[1] - radius,
                        centre[0] + radius, centre[1] + radius],
                       outline=ACCENT, width=3)
        f.arrow((centre[0] + radius, centre[1] + 12),
                (centre[0] + radius, centre[1] - 12), fill=ACCENT)
        f.arrow((centre[0] + 12, centre[1] - radius),
                (centre[0] - 12, centre[1] - radius), fill=ACCENT)
    if 'labels' not in omitted:
        f.label('I (out of page)', (60, 34), fill=ACCENT)
        f.label('r', (centre[0] + 26, centre[1] - 96))
    return f


def _motion_graph(omitted=frozenset(), position=False):
    f = Figure()
    origin = (120, 330)
    f.arrow(origin, (660, 330), fill=INK)
    f.arrow(origin, (120, 80), fill=INK)
    if position:
        # New setup: x-t for uniformly accelerated motion (parabola), kept
        # inside the plot area.
        points = [
            (120 + 5 * t, 330 - 220 * (t / 100) ** 2)
            for t in range(0, 101, 3)
        ]
        f.line(points, width=4, fill=ACCENT)
    else:
        f.line([(120, 330), (560, 120)], width=4, fill=ACCENT)
        # Shaded area under the line = distance.
        for x in range(130, 560, 14):
            y = 330 - (x - 120) * 210 / 440
            f.line([(x, 330), (x, y)], width=1, fill=GRID)
        if 'labels' not in omitted:
            f.label('area = distance', (250, 300), size=20, fill=ACCENT,
                    backdrop=True)
    if 'labels' not in omitted:
        f.label('x' if position else 'v', (80, 80), size=24)
        f.label('t', (650, 340), size=24)
    return f


def _titration(omitted=frozenset(), weak=False):
    f = Figure()
    origin = (120, 330)
    f.arrow(origin, (660, 330), fill=INK)
    f.arrow(origin, (120, 70), fill=INK)
    # pH curve: steep near the equivalence volume.
    eq = 380
    points = []
    for x in range(130, 650, 3):
        t = (x - eq) / 45
        ph = 12.0 / (1 + math.exp(-t))
        if weak:
            # A weak acid starts higher (pH ~3 for 0.1 M acetic acid) and
            # has a shorter jump whose equivalence pH is basic (~9).
            ph = 3 + 8.5 / (1 + math.exp(-(t + 1)))
        points.append((x, 330 - ph * 17))
    f.line(points, width=4, fill=ACCENT)
    if 'labels' not in omitted:
        f.label('pH', (80, 70), size=22)
        f.label('volume added', (560, 340), size=20)
        f.line([(eq, 330), (eq, 160)], width=2, dashed=True, fill=GRID)
        f.label('equivalence', (eq - 108, 130), size=18)
    return f


def magnetic_full():
    return _magnetic()


def magnetic_omit():
    return _magnetic(omitted={'labels'})


def magnetic_new():
    return _magnetic(loop=True)


def motion_vt():
    return _motion_graph()


def motion_xt_new():
    return _motion_graph(position=True)


def titration_full():
    return _titration()


def titration_weak():
    return _titration(weak=True)


SPEC_FIGURES_EXTRA.update({
    'magnetic_wire_full.png': (magnetic_full, {'family': 'magnetism', 'caption': 'A straight wire carrying current out of the page, with concentric field lines and the radius r marked.', 'omitted': []}),
    'magnetic_wire_omit.png': (magnetic_omit, {'family': 'magnetism', 'caption': 'The same field lines with the labels left out - which way do they point?', 'omitted': ['current and radius labels']}),
    'magnetic_loop_new.png': (magnetic_new, {'family': 'magnetism', 'caption': 'New setup: the field of a current loop.', 'omitted': []}),
    'motion_vt.png': (motion_vt, {'family': 'graph', 'caption': 'A v-t graph: the shaded area under the line is the distance.', 'omitted': []}),
    'motion_xt_new.png': (motion_xt_new, {'family': 'graph', 'caption': 'New setup: an x-t graph for uniformly accelerated motion (a parabola).', 'omitted': []}),
    'titration_strong.png': (titration_full, {'family': 'titration', 'caption': 'pH against volume added for a strong acid-base titration; the equivalence point is marked.', 'omitted': []}),
    'titration_weak_new.png': (titration_weak, {'family': 'titration', 'caption': 'New setup: the same titration with a weak acid - a lower starting pH and a shorter jump.', 'omitted': []}),
})


def main():
    right_triangle()
    punnett()
    series_circuit()
    for name, (render, _) in SPEC_FIGURES.items():
        render().save(name)
    # The three legacy hand-drawn figures are not built from Figure specs,
    # but the manifest must still describe them (questions reference them).
    manifest = {
        'right_triangle.png': {
            'family': 'geometry',
            'caption': 'Right triangle with the opposite side 3 and the '
                       'adjacent side 4.',
            'omitted': [],
        },
        'punnett_aa.png': {
            'family': 'genetics',
            'caption': 'Punnett square for the cross Aa x Aa.',
            'omitted': [],
        },
        'series_circuit.png': {
            'family': 'circuit',
            'caption': 'Series circuit: a 20 V battery with R1 = 4 ohm and '
                       'R2 = 6 ohm.',
            'omitted': [],
        },
    }
    manifest.update({name: meta for name, (_, meta) in SPEC_FIGURES.items()})
    for name, (render, meta) in SPEC_FIGURES_EXTRA.items():
        render().save(name)
    manifest.update({name: meta for name, (_, meta) in SPEC_FIGURES_EXTRA.items()})
    os.makedirs(OUT, exist_ok=True)
    with open(os.path.join(OUT, 'manifest.json'), 'w') as handle:
        json.dump(manifest, handle, indent=2)
        handle.write('\n')
    print('wrote', os.path.join(OUT, 'manifest.json'))


def check():
    """Regenerates every spec figure in memory and compares pixels with disk."""
    drift = []
    for name, (render, _) in {**SPEC_FIGURES, **SPEC_FIGURES_EXTRA}.items():
        path = os.path.join(OUT, name)
        if not os.path.exists(path):
            drift.append(name + ' (missing)')
            continue
        before = Image.open(path).convert('RGB').tobytes()
        after = render().img.convert('RGB').tobytes()
        if before != after:
            drift.append(name + ' (pixels differ)')
    if drift:
        print('DRIFT:', ', '.join(drift))
        raise SystemExit(1)
    print('all spec figures match disk')


if __name__ == '__main__':
    if '--check' in sys.argv:
        check()
    else:
        main()
