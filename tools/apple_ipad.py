#!/usr/bin/env python3
"""Apple iPad frames for migrainediary, from the iPad captures the repo holds.

The iPad captures are 2048x2732, the same aspect as Apple's iPad canvas, so the
device is shown whole inside a bezel with the copy above it - never a phone
stretched to a tablet, and never a capture cut at an edge. The copy is the
order's list, the same titles as the iPhone set.

Run: python3 tools/apple_ipad.py [--locale en-US] [--frame N] [--out DIR]
"""
import argparse
import glob
import os
import sys

from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import store_frames as F  # noqa: E402
from apple_frames import FRAMES, fit  # noqa: E402
from store_frames import trim_capture  # noqa: E402

ROOT = F.ROOT
W, H = 2048, 2732

BG = F.BG
GLOW = F.GLOW
INK = F.INK
ACCENT = F.ACCENT
SUB = F.SUB
PILL = F.PILL
PILL_INK = F.PILL_INK

PILL_TOP, PILL_H, PILL_SIZE, PILL_PAD_X = 96, 74, 30, 54
HEAD_TOP, HEAD_SIZE, HEAD_PITCH, HEAD_MAX_W = 210, 104, 126, 1760
SUB_TOP = 470
SUB_SIZE = 40
MARGIN = 150
BEZEL = 26
RADIUS = 64


def background():
    img = Image.new('RGB', (W, H), BG)
    mask = Image.new('L', (W, H), 0)
    ImageDraw.Draw(mask).ellipse([W - 700, -420, W + 500, 820], fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(180))
    return Image.composite(Image.new('RGB', (W, H), GLOW), img, mask)


def draw_pill(d, label, locale):
    from PIL import ImageFont
    font = ImageFont.truetype(F.FONT_BOLD, PILL_SIZE)
    rtl = locale in F.RTL
    pw = int(min(font.getlength(label) + PILL_PAD_X * 2, W * 0.8))
    x0 = (W - pw) // 2
    d.rounded_rectangle([x0, PILL_TOP, x0 + pw, PILL_TOP + PILL_H],
                        radius=PILL_H // 2, fill=PILL)
    d.text((W / 2.0, PILL_TOP + PILL_H / 2.0), label, font=font, fill=PILL_INK,
           anchor='mm', direction='rtl' if rtl else 'ltr',
           language=locale.split('-')[0])


def draw_headline(d, text, locale, size):
    from PIL import ImageFont
    rtl = locale in F.RTL
    font = ImageFont.truetype(F.FONT_BOLD, size)
    words = text.split(' ')
    lines, cur = [], []
    for w in words:
        trial = ' '.join(cur + [w])
        if cur and font.getlength(trial) > HEAD_MAX_W:
            lines.append(cur)
            cur = [w]
        else:
            cur.append(w)
    if cur:
        lines.append(cur)
    y = HEAD_TOP
    for line in lines:
        s = ' '.join(line)
        width = font.getlength(s)
        x = (W - MARGIN - width) if rtl else (W - width) / 2.0
        d.text((x, y), s, font=font, fill=INK, direction='rtl' if rtl else 'ltr',
               language=locale.split('-')[0])
        y += HEAD_PITCH
    return y


def draw_sub(d, text, locale):
    from PIL import ImageFont
    rtl = locale in F.RTL
    font = ImageFont.truetype(F.FONT_REG, SUB_SIZE)
    words = list(reversed(text.split(' '))) if rtl else text.split(' ')
    width = sum(font.getlength(w) for w in words) + font.getlength(' ') * (len(words) - 1)
    x = (W - MARGIN - width) if rtl else (W - width) / 2.0
    for w in words:
        d.text((x, SUB_TOP), w, font=font, fill=SUB,
               direction='rtl' if rtl else 'ltr', language=locale.split('-')[0])
        x += font.getlength(w) + font.getlength(' ')


def tablet(screen, outer_h):
    bez = BEZEL
    inner_h = outer_h - 2 * bez
    inner_w = round(inner_h * screen.width / float(screen.height))
    outer_w = inner_w + 2 * bez
    frame = Image.new('RGBA', (outer_w, outer_h), (0, 0, 0, 0))
    d = ImageDraw.Draw(frame)
    d.rounded_rectangle([0, 0, outer_w - 1, outer_h - 1], radius=RADIUS,
                        fill=(14, 14, 18, 255))
    shot = screen.convert('RGB').resize((inner_w, inner_h), Image.LANCZOS)
    mask = Image.new('L', (inner_w, inner_h), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, inner_w - 1, inner_h - 1],
                                           radius=max(RADIUS - bez, 10), fill=255)
    frame.paste(shot, (bez, bez), mask)
    return frame


# Captures whose page runs into the next card at the frame edge. The rows
# are where the gap above that card sits, checked per language: Arabic wraps
# differently, so the same screen needs a different row.
TRIMS = {('en-US', '05-report'): 2495, ('ar', '05-report'): 2495}


def capture_path(locale, name):
    # the capture folders are named by UI language (en, ar), the frames by
    # store locale (en-US, ar); the same mapping the phone path uses
    lang = 'en' if locale.startswith('en') else locale
    hits = sorted(glob.glob(os.path.join(
        ROOT, 'store', 'raw-captures', '*', 'ipad', lang, name + '.png')))
    if not hits:
        raise SystemExit('no ipad capture %s for %s' % (name, locale))
    return hits[-1]


def render(locale, index, entry, out_dir):
    label, headline, sub, capture = entry
    img = background()
    d = ImageDraw.Draw(img)
    draw_pill(d, label, locale)
    size = 104 if locale not in F.RTL else 92
    draw_headline(d, headline, locale, size)
    draw_sub(d, sub, locale)
    device_h = 1960
    shot = trim_capture(Image.open(capture_path(locale, capture)),
                        TRIMS.get((locale, capture), 0))
    tab = tablet(shot, device_h)
    x = (W - tab.width) // 2
    shadow = Image.new('L', (W, H), 0)
    ImageDraw.Draw(shadow).rounded_rectangle(
        [x + 10, 600 + 24, x + tab.width - 10, 600 + device_h], radius=RADIUS, fill=90)
    shadow = shadow.filter(ImageFilter.GaussianBlur(40))
    img.paste(Image.new('RGB', (W, H), (198, 206, 220)), (0, 0), shadow)
    img.paste(tab, (x, 600), tab)
    os.makedirs(out_dir, exist_ok=True)
    path = os.path.join(out_dir, '%d_%s.png' % (index, capture.split('-', 1)[1]))
    img.save(path)
    return path


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--locale')
    ap.add_argument('--frame', type=int)
    ap.add_argument('--out')
    args = ap.parse_args()
    locales = [args.locale] if args.locale else list(FRAMES)
    made = []
    for locale in locales:
        entries = FRAMES[locale]
        if args.frame:
            entries = [entries[args.frame - 1]]
        out_dir = args.out or os.path.join(
            ROOT, 'fastlane', 'screenshots', locale, 'apple-ipad')
        for i, entry in enumerate(entries, start=args.frame or 1):
            made.append(render(locale, i, entry, out_dir))
    print('frames: %d' % len(made))
    for p in made[:3]:
        print('  ' + os.path.relpath(p, ROOT))


if __name__ == '__main__':
    main()
