#!/usr/bin/env python3
"""Draw this app's designed store frames from the repo's own captures and copy.

Input: store/frames_copy.json and store/raw-captures/<date>/phone/<locale>/<capture>.png
Output: fastlane/metadata/android/<locale>/images/phoneScreenshots/<n>.png

Run: python3 tools/store_frames.py [--locale en-US] [--frame 1] [--out DIR]

Rebuild is not re-shoot. This script draws from the captures committed under
store/raw-captures/ and never runs the app, so: a changed headline is an edit to
store/frames_copy.json and a re-run; a changed app is a re-capture first, because
regenerating from stale captures ages the art just as silently as not running it.
A re-capture writes a new dated folder under store/raw-captures/, and that date
belongs in store/frames_source.json with the frames it produced.

The app is light and blue, so the frames are light and blue: the palette below is
sampled from the captures themselves rather than chosen, and the accent is the
coral the severity dial uses. Until 24 December this app shipped the bare
captures as its store frames, which is the empty-screenshot look the owner
complained about on 14 December.
"""
import argparse
import glob
import importlib.util
import json
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# The copy is read from store/sheet_config.py, the same file the fleet's copy
# gates read, so a headline the compositor draws and a headline the gate checks
# cannot be two different strings. It used to live in store/frames_copy.json,
# which nothing outside this script could read.
CONFIG = os.path.join(ROOT, "store", "sheet_config.py")
CAPTURES = os.path.join(ROOT, "store", "raw-captures")
OUT = os.path.join(ROOT, "fastlane", "metadata", "android")

W, H = 1080, 2160
BG = (244, 246, 250)
GLOW = (228, 233, 243)
INK = (26, 43, 68)
ACCENT = (224, 108, 95)
SUB = (90, 106, 130)
PILL = (60, 96, 144)
PILL_INK = (255, 255, 255)

PILL_TOP, PILL_H, PILL_SIZE, PILL_PAD_X = 96, 84, 34, 60
HEAD_TOP, HEAD_SIZE, HEAD_PITCH, HEAD_MAX_W = 232, 92, 116, 940
SUB_TOP, SUB_SIZE = 452, 38
SUB_GAP = 78

# Arabic sets its own type metrics: Almarai's Arabic carries deeper descenders
# and more height per line, so the numbers that fit two English lines push the
# subtitle into the card. Measured by rendering both and reading the gap.
RTL_HEAD_SIZE, RTL_HEAD_PITCH, RTL_SUB_GAP, RTL_CARD_TOP = 84, 104, 92, 596

CARD_X0, CARD_X1 = 118, 962
CARD_TOP = 556
CARD_R = 40
SCREEN_INSET = 22
SCREEN_R = 26

FONT_BOLD = os.path.join(ROOT, "assets", "fonts", "Almarai-ExtraBold.ttf")
FONT_REG = os.path.join(ROOT, "assets", "fonts", "Almarai-Regular.ttf")
RTL = {"ar", "ur"}
MARGIN = 96


def background():
    img = Image.new("RGB", (W, H), BG)
    mask = Image.new("L", (W, H), 0)
    ImageDraw.Draw(mask).ellipse([W - 420, -260, W + 360, 520], fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(120))
    return Image.composite(Image.new("RGB", (W, H), GLOW), img, mask)


def tokens(parts):
    out = []
    for part in parts:
        colour = ACCENT if part.get("accent") else INK
        for word in part["text"].split(" "):
            if word:
                out.append((word, colour))
    return out


def wrap(toks, font, max_w):
    lines, cur, cur_w = [], [], 0
    space = font.getlength(" ")
    for word, colour in toks:
        w = font.getlength(word)
        add = w if not cur else space + w
        if cur and cur_w + add > max_w:
            lines.append(cur)
            cur, cur_w = [(word, colour)], w
        else:
            cur.append((word, colour))
            cur_w += add
    if cur:
        lines.append(cur)
    return lines


def draw_pill(d, label, locale):
    font = ImageFont.truetype(FONT_BOLD, PILL_SIZE)
    rtl = locale in RTL
    tw = font.getlength(label)
    pw = int(min(tw + PILL_PAD_X * 2, 900))
    x0 = (W - pw) // 2
    d.rounded_rectangle([x0, PILL_TOP, x0 + pw, PILL_TOP + PILL_H],
                        radius=PILL_H // 2, fill=PILL)
    d.text((W / 2.0, PILL_TOP + PILL_H / 2.0), label, font=font, fill=PILL_INK,
           anchor="mm", direction="rtl" if rtl else "ltr",
           language=locale.split("-")[0])


def draw_headline(d, parts, locale):
    rtl = locale in RTL
    font = ImageFont.truetype(FONT_BOLD, RTL_HEAD_SIZE if rtl else HEAD_SIZE)
    pitch = RTL_HEAD_PITCH if rtl else HEAD_PITCH
    y = HEAD_TOP
    for line in wrap(tokens(parts), font, HEAD_MAX_W):
        space = font.getlength(" ")
        width = sum(font.getlength(w) for w, _ in line) + space * (len(line) - 1)
        # Arabic is right-aligned rather than centred: the frame mirrors, it does
        # not merely hold Arabic words in the same box.
        x = (W - MARGIN - width) if rtl else (W - width) / 2.0
        boxes = [font.getbbox(w) for w, _ in line]
        top = min(b[1] for b in boxes)
        bottom = max(b[3] for b in boxes)
        seq = list(reversed(line)) if rtl else line
        for word, colour in seq:
            d.text((x, y - top), word, font=font, fill=colour,
                   direction="rtl" if rtl else "ltr", language=locale.split("-")[0])
            x += font.getlength(word) + space
        last_ink_bottom = y - top + bottom
        y += pitch
    return last_ink_bottom + (RTL_SUB_GAP if rtl else SUB_GAP)


def capture_path(locale, name):
    hits = sorted(glob.glob(os.path.join(CAPTURES, "*", "phone", locale, name + ".png")))
    if not hits:
        hits = sorted(glob.glob(os.path.join(CAPTURES, "*", "phone", "en", name + ".png")))
    if not hits:
        raise SystemExit("no capture %s for %s under %s" % (name, locale, CAPTURES))
    return hits[-1]


def draw_card(img, locale, capture):
    top_card = RTL_CARD_TOP if locale in RTL else CARD_TOP
    d = ImageDraw.Draw(img)
    shadow = Image.new("L", (W, H), 0)
    ImageDraw.Draw(shadow).rounded_rectangle(
        [CARD_X0, top_card + 18, CARD_X1, H], radius=CARD_R, fill=90)
    shadow = shadow.filter(ImageFilter.GaussianBlur(28))
    img.paste(Image.new("RGB", (W, H), (198, 206, 220)), (0, 0), shadow)
    d.rounded_rectangle([CARD_X0, top_card, CARD_X1, H + CARD_R],
                        radius=CARD_R, fill=(255, 255, 255))
    shot = Image.open(capture).convert("RGB")
    sx0 = CARD_X0 + SCREEN_INSET
    sx1 = CARD_X1 - SCREEN_INSET
    sw = sx1 - sx0
    shot = shot.resize((sw, int(shot.height * sw / float(shot.width))), Image.LANCZOS)
    top = top_card + SCREEN_INSET
    shot = shot.crop((0, 0, sw, min(H - top, shot.height)))
    mask = Image.new("L", shot.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, shot.width - 1, shot.height + SCREEN_R * 2],
                                           radius=SCREEN_R, fill=255)
    img.paste(shot, (sx0, top), mask)


def render(locale, index, frame, out_dir):
    img = background()
    d = ImageDraw.Draw(img)
    draw_pill(d, frame["label"], locale)
    sub_top = draw_headline(d, frame["headline"], locale)
    sub = ImageFont.truetype(FONT_REG, SUB_SIZE)
    rtl = locale in RTL
    top = sub.getbbox(frame["sub"])[1]
    # Drawn word by word, in the same order the headline uses. Raqm shapes the
    # letters but does not reorder the words here, so a whole Arabic string comes
    # out in Latin word order - which put the first word of this line at the left
    # margin while every other subtitle in the set sat right. Reversing the words
    # ourselves is the thing that actually produces an Arabic sentence.
    words = frame["sub"].split(" ")
    if rtl:
        words = list(reversed(words))
    space = sub.getlength(" ")
    width = sum(sub.getlength(w) for w in words) + space * (len(words) - 1)
    x = (W - MARGIN - width) if rtl else (W - width) / 2.0
    for word in words:
        d.text((x, sub_top - top), word, font=sub, fill=SUB,
               direction="rtl" if rtl else "ltr", language=locale.split("-")[0])
        x += sub.getlength(word) + space
    draw_card(img, locale, capture_path(locale, frame["capture"]))
    slug = frame["capture"].split("-", 1)[1].replace("-", "_")
    path = os.path.join(out_dir, "%d_%s.png" % (index, slug))
    img.save(path)
    return path


def load_config():
    """CONFIG from store/sheet_config.py, loaded by path so no package is needed."""
    spec = importlib.util.spec_from_file_location("sheet_config", CONFIG)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod.CONFIG


def as_render_frame(frame):
    """A config frame in the shape render() draws.

    The config keeps one line of headline parts; render() walks parts, so a
    frame with more than one line would need this to flatten them. Every frame
    in this app is one line, and the assertion is here so that stays true.
    """
    lines = frame["lines"]
    assert len(lines) == 1, "render() draws a single headline line; %r has %d" % (frame["capture"], len(lines))
    return {
        "label": frame["pill"],
        "headline": [{"text": text, "accent": accent} for text, accent in lines[0]],
        "sub": frame["sub"],
        "capture": frame["capture"],
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--locale")
    ap.add_argument("--frame", type=int)
    ap.add_argument("--out")
    args = ap.parse_args()
    copy = load_config()["frames"]
    locales = [args.locale] if args.locale else list(copy)
    made = []
    for locale in locales:
        frames = [as_render_frame(f) for f in copy[locale]]
        if args.frame:
            frames = [frames[args.frame - 1]]
        out_dir = args.out or os.path.join(OUT, locale, "images", "phoneScreenshots")
        os.makedirs(out_dir, exist_ok=True)
        for i, frame in enumerate(frames, start=args.frame or 1):
            made.append(render(locale, i, frame, out_dir))
    print("frames: %d" % len(made))
    for p in made[:3]:
        print("  " + os.path.relpath(p, ROOT))


if __name__ == "__main__":
    main()
