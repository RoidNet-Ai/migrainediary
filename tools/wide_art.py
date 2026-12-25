#!/usr/bin/env python3
"""The wide art for migrainediary: header, search banner, feature graphic, icons.

Four sizes the frames do not cover, drawn from the same palette, the same fonts
and the same captures as tools/store_frames.py, so a store page cannot tell the
wide art and the frames were made by different hands.

The copy is the listing's own, not written here: the pill carries the store
title, and the headline is the first clause of short_description.txt. The Arabic
short description offers the report "مجاناً", and the order bans that word in any
image, so the clause stops before it - the listing text itself still says it, and
that is Musa's call, not something an image can fix.

Every device shown is a real capture, whole, with nothing cut: a cut word inside
a screenshot is still a cut word.

Run: python3 tools/wide_art.py [--only header|search|feature|icon]
"""
import argparse
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CAP = os.path.join(ROOT, "store", "raw-captures", "2026-12-21", "phone")
MD = os.path.join(ROOT, "fastlane", "metadata")
OUT_ANDROID = os.path.join(MD, "android")
OUT_IOS = os.path.join(ROOT, "fastlane", "screenshots")

BG = (244, 246, 250)
GLOW = (228, 233, 243)
INK = (26, 43, 68)
ACCENT = (224, 108, 95)
SUB = (90, 106, 130)
NAVY = (31, 46, 68)
NAVY_2 = (47, 74, 109)

FONT_BOLD = os.path.join(ROOT, "assets", "fonts", "Almarai-ExtraBold.ttf")
FONT_REG = os.path.join(ROOT, "assets", "fonts", "Almarai-Regular.ttf")

# locale -> (pill, headline, feature headline, capture)
COPY = {
    "en-US": ("MIGRAINE DIARY",
              "Log a migraine in 20 seconds",
              "Log an attack in one tap",
              "01-home"),
    "ar": ("مفكرة الصداع النصفي",
           "سجّل النوبة في 20 ثانية",
           "سجّل النوبة بلمسة واحدة",
           "01-home"),
}
RTL = ("ar", "ar-SA")


def cap_dir(locale):
    """Captures are filed by language, not by store locale: en, ar."""
    return os.path.join(CAP, 'en' if locale.startswith('en') else 'ar')


def font(path, size):
    return ImageFont.truetype(path, size)


def fit_text(d, text, path, max_w, size, floor=0.55):
    """The largest size at which the line fits, never below the floor."""
    while size > int(size * floor) and d.textlength(text, font=font(path, size)) > max_w:
        size -= 2
    return size


def glow(img, box, radius, colour=GLOW):
    layer = Image.new("RGB", img.size, colour)
    mask = Image.new("L", img.size, 0)
    ImageDraw.Draw(mask).ellipse(box, fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(radius))
    img.paste(layer, (0, 0), mask)


def pill(d, xy, label, locale, size):
    f = font(FONT_BOLD, size)
    w = d.textlength(label, font=f)
    x, y = xy
    pad = size
    d.rounded_rectangle([x - pad, y - pad * 0.62, x + w + pad, y + size * 1.62],
                        radius=size * 1.1, fill=(60, 96, 144))
    d.text((x, y), label, font=f, fill=(255, 255, 255),
           direction="rtl" if locale in RTL else "ltr",
           language=locale.split("-")[0])


def device(shot_path, height, radius_ratio=0.045):
    """The whole capture, scaled to a height, on a white card with a shadow."""
    shot = Image.open(shot_path).convert("RGB")
    k = height / float(shot.height)
    shot = shot.resize((int(shot.width * k), height), Image.LANCZOS)
    inset = max(10, int(shot.width * 0.028))
    r = int(shot.width * radius_ratio)
    card = Image.new("RGB", (shot.width + 2 * inset, shot.height + 2 * inset), (255, 255, 255))
    mask = Image.new("L", shot.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, shot.width - 1, shot.height - 1],
                                           radius=int(r * 0.7), fill=255)
    card.paste(shot, (inset, inset), mask)
    cmask = Image.new("L", card.size, 0)
    ImageDraw.Draw(cmask).rounded_rectangle([0, 0, card.width - 1, card.height - 1],
                                            radius=r, fill=255)
    return card, cmask


def drop(img, card, cmask, xy):
    shadow = Image.new("L", img.size, 0)
    shadow.paste(cmask, xy)
    shadow = shadow.filter(ImageFilter.GaussianBlur(26))
    img.paste(Image.new("RGB", img.size, (196, 204, 220)), (0, 0), shadow)
    img.paste(card, xy, cmask)


def header(locale, size=(3840, 1646)):
    W, H = size
    img = Image.new("RGB", size, BG)
    glow(img, [-W * 0.2, -H * 0.5, W * 0.55, H * 0.9], 220)
    d = ImageDraw.Draw(img)
    rtl = locale in RTL
    label, head, _, cap = COPY[locale]
    # the device first, so the copy can be measured against the room left
    dev_h = int(H * 0.82)
    card, cmask = device(os.path.join(cap_dir(locale), cap + ".png"), dev_h)
    dx = int(W * 0.10) if rtl else W - card.width - int(W * 0.10)
    drop(img, card, cmask, (dx, H - card.height - int(H * 0.05)))
    text_w = W * 0.50
    if rtl:
        tx = W - int(W * 0.06)
        pill_x = tx - d.textlength(label, font=font(FONT_BOLD, 52))
    else:
        tx = int(W * 0.06)
        pill_x = tx
    pill(d, (pill_x, int(H * 0.22)), label, locale, 52)
    hsize = fit_text(d, head, FONT_BOLD, text_w, 150)
    hf = font(FONT_BOLD, hsize)
    anchor = "ra" if rtl else "la"
    d.text((tx, int(H * 0.40)), head, font=hf, fill=INK, anchor=anchor,
           direction="rtl" if rtl else "ltr", language=locale.split("-")[0])
    sub = "دقيقة واحدة، بلا حساب" if rtl else "One minute, no account"
    sf = font(FONT_REG, 54)
    d.text((tx, int(H * 0.40) + int(hsize * 1.55)), sub, font=sf, fill=SUB, anchor=anchor,
           direction="rtl" if rtl else "ltr", language=locale.split("-")[0])
    ay = int(H * 0.40) + int(hsize * 1.35)
    bar = [tx - 140, ay, tx, ay + 8] if rtl else [tx, ay, tx + 140, ay + 8]
    d.rounded_rectangle(bar, radius=4, fill=ACCENT)
    out = os.path.join(OUT_IOS, locale, "header.png")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    img.save(out)
    return out


def search(locale, size=(3840, 2560)):
    W, H = size
    img = Image.new("RGB", size, BG)
    glow(img, [W * 0.15, -H * 0.35, W * 0.9, H * 0.5], 240)
    d = ImageDraw.Draw(img)
    rtl = locale in RTL
    label, head, _, cap = COPY[locale]
    hsize = fit_text(d, head, FONT_BOLD, W * 0.8, 190)
    hf = font(FONT_BOLD, hsize)
    hw = d.textlength(head, font=hf)
    pill(d, ((W - d.textlength(label, font=font(FONT_BOLD, 54))) / 2, int(H * 0.10)),
         label, locale, 54)
    d.text(((W - hw) / 2, int(H * 0.20)), head, font=hf, fill=INK,
           direction="rtl" if rtl else "ltr", language=locale.split("-")[0])
    # two whole devices, side by side, never cut
    dev_h = int(H * 0.60)
    a, am = device(os.path.join(cap_dir(locale), "01-home.png"), dev_h)
    b, bm = device(os.path.join(cap_dir(locale), "05-report.png"), dev_h)
    gap = int(W * 0.035)
    total = a.width + gap + b.width
    x = (W - total) // 2
    y = H - dev_h - int(H * 0.045)
    for card, mask, xx in ((a, am, x), (b, bm, x + a.width + gap)):
        drop(img, card, mask, (xx, y))
    out = os.path.join(OUT_IOS, locale, "search.png")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    img.save(out)
    return out


def feature(locale, size=(1024, 500)):
    """The Play feature graphic: the app's name, in that language, on navy.

    The two languages are two different images, as the order asks: different
    name, different line, and the accent moves to the side the language reads
    from.
    """
    W, H = size
    img = Image.new("RGB", size, NAVY)
    d = ImageDraw.Draw(img)
    grad = Image.new("RGB", size, NAVY_2)
    mask = Image.new("L", size, 0)
    ImageDraw.Draw(mask).ellipse([-W * 0.3, -H * 0.6, W * 0.85, H * 1.6], fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(90))
    img.paste(grad, (0, 0), mask)
    d = ImageDraw.Draw(img)
    rtl = locale in RTL
    name = "مفكرة الصداع النصفي" if rtl else "Migraine Diary"
    line = COPY[locale][2]
    nsize = fit_text(d, name, FONT_BOLD, W * 0.86, 104)
    nf = font(FONT_BOLD, nsize)
    nw = d.textlength(name, font=nf)
    d.text(((W - nw) / 2, H * 0.30), name, font=nf, fill=(255, 255, 255),
           direction="rtl" if rtl else "ltr", language=locale.split("-")[0])
    lsize = fit_text(d, line, FONT_REG, W * 0.86, 46)
    lf = font(FONT_REG, lsize)
    lw = d.textlength(line, font=lf)
    d.text(((W - lw) / 2, H * 0.30 + nsize * 1.45), line, font=lf, fill=(226, 232, 244),
           direction="rtl" if rtl else "ltr", language=locale.split("-")[0])
    # the accent bar sits on the reading side
    y = int(H * 0.30) + nsize * 1.45 + lsize * 1.9
    bx = (W + lw) / 2 - 90 if rtl else (W - lw) / 2
    d.rounded_rectangle([bx, y, bx + 90, y + 7], radius=4, fill=ACCENT)
    out = os.path.join(OUT_ANDROID, locale, "images", "featureGraphic.png")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    img.save(out)
    return out


def icon(px, out_path):
    """The mark on the app's navy, no text, drawn once at 1024 and resized down."""
    import sys
    sys.path.insert(0, os.path.join(ROOT, "store"))
    import icon_mark
    base = 1024
    img = Image.new("RGB", (base, base), icon_mark.PALETTE["bottom"])
    d = ImageDraw.Draw(img)
    top = Image.new("RGB", (base, base), icon_mark.PALETTE["top"])
    mask = Image.new("L", (base, base), 0)
    ImageDraw.Draw(mask).ellipse([-base * 0.3, -base * 0.5, base * 1.3, base * 0.9], fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(base * 0.08))
    img.paste(top, (0, 0), mask)
    icon_mark.draw(ImageDraw.Draw(img), base, icon_mark.PALETTE["accent"])
    if px != base:
        img = img.resize((px, px), Image.LANCZOS)
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    img.save(out_path)
    return out_path


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", choices=["header", "search", "feature", "icon"])
    a = ap.parse_args()
    made = []
    if a.only in (None, "header"):
        made += [header(l) for l in COPY]
    if a.only in (None, "search"):
        made += [search(l) for l in COPY]
    if a.only in (None, "feature"):
        made += [feature(l) for l in COPY]
    if a.only in (None, "icon"):
        made.append(icon(512, os.path.join(OUT_ANDROID, "en-US", "images", "icon.png")))
        made.append(icon(512, os.path.join(OUT_ANDROID, "ar", "images", "icon.png")))
        made.append(icon(1024, os.path.join(ROOT, "fastlane", "screenshots", "icon-1024.png")))
    for m in made:
        print(" ", os.path.relpath(m, ROOT))


if __name__ == "__main__":
    main()
