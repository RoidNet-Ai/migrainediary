#!/usr/bin/env python3
"""Draw this app's designed store frames from the repo's own captures and copy.

Input: store/sheet_config.py (CONFIG["frames"]) and store/raw-captures/<date>/phone/<locale>/<capture>.png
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


def head_font(parts, locale):
    """The largest headline size at which no line is left holding one word.

    The order's titles are longer than the wording this set used to carry, and
    at the base size one of them breaks with its last word alone on the second
    line - "one tap" in English, and the same in Arabic. Tightening that frame's
    headline is the fix, not shrinking the whole set: every other frame keeps
    the size the fleet uses.
    """
    rtl = locale in RTL
    base = RTL_HEAD_SIZE if rtl else HEAD_SIZE
    size = base
    font = ImageFont.truetype(FONT_BOLD, size)
    lines = wrap(tokens(parts), font, HEAD_MAX_W)
    while size > int(base * 0.66) and len(lines) > 1:
        size -= 2
        font = ImageFont.truetype(FONT_BOLD, size)
        lines = wrap(tokens(parts), font, HEAD_MAX_W)
    return font, lines


def draw_headline(d, parts, locale):
    rtl = locale in RTL
    font, lines = head_font(parts, locale)
    pitch = int(round(font.size * 1.26))
    y = HEAD_TOP
    for line in lines:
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


def trim_capture(im, rows):
    """Cut the capture at a card boundary and fill the rows below with the page's own colour.

    The app draws the next card under the last one, so a frame that ends inside it
    carries an orphan heading or a sliced card. Cutting at the gap above that card
    ends the page where a page can end; the rows below are filled with the colour
    sampled from the gap itself, so the device keeps its size and nothing is invented
    beyond the background the page already shows.
    """
    if not rows:
        return im
    w, h = im.size
    if rows >= h:
        raise SystemExit("trim %d is not inside a %dx%d capture" % (rows, w, h))
    fill = im.crop((int(w * 0.05), max(0, rows - 20), int(w * 0.15), max(1, rows - 6)))
    px = list(fill.getdata())
    colour = tuple(int(sum(c[i] for c in px) / len(px)) for i in range(3))
    out = Image.new("RGB", (w, h), colour)
    out.paste(im.crop((0, 0, w, rows)), (0, 0))
    return out


def capture_path(locale, name):
    hits = sorted(glob.glob(os.path.join(CAPTURES, "*", "phone", locale, name + ".png")))
    if not hits:
        hits = sorted(glob.glob(os.path.join(CAPTURES, "*", "phone", "en", name + ".png")))
    if not hits:
        raise SystemExit("no capture %s for %s under %s" % (name, locale, CAPTURES))
    return hits[-1]



NAV_FLOOR = 0.22     # the bottom share of a capture searched for a clean row
NAV_RUN = 8          # rows of plain background that make a cut safe


def fit_screen(shot, box_w, box_h):
    """Scale the whole screen into the card, never cutting it.

    The card is not the screen's aspect, so scaling the capture to the card's
    width made it taller than the card and the last rows were cut - and those
    rows are the tab bar's labels. A store frame may not cut a word, even one
    inside the screenshot. Scaling to whichever of width or height runs out
    first keeps the whole screen: the width gives up about a percent, which is
    invisible, and nothing is clipped at any edge.
    """
    k = min(box_w / float(shot.width), box_h / float(shot.height))
    size = (max(1, int(shot.width * k)), max(1, int(shot.height * k)))
    return shot.resize(size, Image.LANCZOS)


CARD_MAX_W = 1000     # a phone-shaped screen needs the width to fill the height
CARD_BOTTOM = H - 132   # the card ends above the canvas edge: a screen that
                        # runs off the bottom of the image ends in a half word,
                        # and a store frame may not cut a word, even at the edge


def draw_card(img, locale, capture, trim=0):
    """The screen, whole, in a card whose width follows the screen.

    The card used to be a fixed 844 wide and as tall as the canvas, so the
    screen was scaled to that width and cut at the card's bottom edge - through
    the tab bar's labels - and the canvas edge finished the job. Now the screen
    is fitted inside the height the card can give it, the card is as wide as
    that screen plus its inset, and the whole phone is on the canvas: nothing is
    cut at any edge, and no white column is left beside a narrow screen.
    """
    top_card = RTL_CARD_TOP if locale in RTL else CARD_TOP
    top = top_card + SCREEN_INSET
    bottom = H - int(H * 0.047)      # read from the canvas this run draws on
    avail_h = bottom - SCREEN_INSET - top
    shot = fit_screen(trim_capture(Image.open(capture).convert("RGB"), trim),
                      CARD_MAX_W - 2 * SCREEN_INSET, avail_h)
    card_w = shot.width + 2 * SCREEN_INSET
    cx = W // 2
    x0, x1 = cx - card_w // 2, cx + card_w // 2
    d = ImageDraw.Draw(img)
    shadow = Image.new("L", (W, H), 0)
    ImageDraw.Draw(shadow).rounded_rectangle(
        [x0, top_card + 18, x1, bottom], radius=CARD_R, fill=90)
    shadow = shadow.filter(ImageFilter.GaussianBlur(28))
    img.paste(Image.new("RGB", (W, H), (198, 206, 220)), (0, 0), shadow)
    d.rounded_rectangle([x0, top_card, x1, bottom],
                        radius=CARD_R, fill=(255, 255, 255))
    sx0 = x0 + SCREEN_INSET
    mask = Image.new("L", shot.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, shot.width - 1, shot.height - 1], radius=SCREEN_R, fill=255)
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
    draw_card(img, locale, capture_path(locale, frame["capture"]), frame.get("trim", 0))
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

    The config keeps one line of headline parts; render() walks parts, so a frame
    with more than one line would need this to flatten them. Every frame in this
    app is one line, and the assertion keeps that true rather than assumed.
    """
    lines = frame["lines"]
    assert len(lines) == 1, "render() draws a single headline line; %r has %d" % (
        frame["capture"], len(lines))
    return {
        "label": frame["pill"],
        "headline": [{"text": text, "accent": accent} for text, accent in lines[0]],
        "sub": frame["sub"],
        "capture": frame["capture"],
        "trim": frame.get("trim", 0),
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
