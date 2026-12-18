"""The mark under the icon: a head, the spot where it hurts, and the line of a record.

Drawn only by the fleet icon generator (skills/tools/make_icons.py), which
renders this once at 1024 and derives every other file from that render.
Filled shapes only: a mark made of strokes closes up at 48 px.
"""

PALETTE = {
    'top': (0x2F, 0x4A, 0x6D),
    'bottom': (0x1B, 0x28, 0x3D),
    'accent': (0xE0, 0x6C, 0x5F),
}

CREAM = (0xF6, 0xF7, 0xFA)


def draw(d, size, accent):
    """Head and temple dot above a record line. Every value is a fraction of size."""
    s = size
    head_d = 0.50 * s
    head_x = (s - head_d) / 2
    head_y = 0.17 * s
    d.ellipse([head_x, head_y, head_x + head_d, head_y + head_d], fill=CREAM)

    # The spot it hurts: on the temple, inside the head so it never reads as a
    # separate blob at small sizes.
    dot_r = 0.075 * s
    dot_cx = head_x + head_d * 0.74
    dot_cy = head_y + head_d * 0.34
    d.ellipse([dot_cx - dot_r, dot_cy - dot_r, dot_cx + dot_r, dot_cy + dot_r], fill=accent)

    # The record: two lines of a page, the long one and a short one.
    line_h = 0.085 * s
    left = 0.20 * s
    right = 0.80 * s
    y1 = 0.73 * s
    d.rounded_rectangle([left, y1, right, y1 + line_h], radius=line_h / 2, fill=CREAM)
    y2 = y1 + line_h * 1.7
    d.rounded_rectangle([left, y2, left + (right - left) * 0.58, y2 + line_h * 0.75],
                        radius=line_h * 0.375, fill=accent)
