#!/usr/bin/env python3
"""Apple iPhone frames for migrainediary, from the same captures and design.

The Play set is drawn by tools/store_frames.py at 1080x2160. Apple wants
1290x2796, which is the same design at another size: every metric below is the
Play constant scaled by 1290/1080, so a headline, a pill and a card sit where
they sit in the Play frame, only larger.

The copy is the order's own list, verbatim, not the wording the Play set chose
for itself: the store review asked for these titles, in this order, and frame 9
and 10 exist on Apple only.

Run: python3 tools/apple_frames.py [--locale en-US] [--frame N] [--out DIR]
"""
import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import store_frames as F  # noqa: E402

ROOT = F.ROOT
W, H = 1290, 2796
K = W / 1080.0

for _name in ('PILL_TOP', 'PILL_H', 'PILL_SIZE', 'PILL_PAD_X', 'HEAD_TOP',
              'HEAD_SIZE', 'HEAD_PITCH', 'HEAD_MAX_W', 'SUB_TOP', 'SUB_SIZE',
              'SUB_GAP', 'RTL_HEAD_SIZE', 'RTL_HEAD_PITCH', 'RTL_SUB_GAP',
              'RTL_CARD_TOP', 'CARD_X0', 'CARD_X1', 'CARD_TOP', 'CARD_R',
              'SCREEN_INSET', 'SCREEN_R', 'MARGIN'):
    setattr(F, _name, int(round(getattr(F, _name) * K)))
F.W, F.H = W, H

# The crop rows live in store/sheet_config.py, one source for the copy and the
# crops: a frame drawn from the same capture as a Play frame must end where that
# frame ends, or the two sets disagree about the same screen.
# fit() sets the shared F attributes for the frame it is sizing and leaves them
# there, so a frame rendered in a set inherited the sizes of the frames before it
# and the same frame rendered alone came out different. Snapshot the values and
# restore them per frame: one frame, one render, whatever ran before it.
BASE_ATTRS = {n: getattr(F, n) for n in ('HEAD_SIZE', 'HEAD_PITCH', 'SUB_TOP',
                                         'RTL_HEAD_SIZE', 'RTL_HEAD_PITCH',
                                         'RTL_SUB_GAP') if hasattr(F, n)}

TRIMS = {(loc, f['capture']): f.get('trim', 0)
         for loc, fs in F.load_config()['frames'].items() for f in fs}

# The order's titles, frame by frame. A frame with no capture is a screen the
# capture set does not contain, and it is not invented here.
FRAMES = {
    'en-US': [
        ('MIGRAINE DIARY', 'Log an attack in one tap', 'Start it when it begins, add detail later', '01-home'),
        ('SEVERITY AND SYMPTOMS', 'Rate pain and symptoms', 'A dial in plain words, then what you felt', '02-entry'),
        ('THE MONTH AT A GLANCE', 'See your month at a glance', 'Colour shows how severe each attack was', '03-calendar'),
        ('EVERY ENTRY, KEPT', 'Every day, every entry', 'Time, severity and duration in one place', '04-day'),
        ('FOR YOUR DOCTOR', 'A clear report for your doctor', 'Eight weeks, ready to show or print', '05-report'),
        ('URGENT SIGNS', 'Know the urgent signs', 'The red flags that mean get help now', '06-urgent-signs'),
        ('PATTERNS OVER MONTHS', 'See patterns over months', 'Frequency and severity, month by month', '07-analysis'),
        ('MIDAS, FILLED IN', 'MIDAS grade, added for you', 'The published questionnaire, totalled', '08-midas'),
        ('TRIGGERS AND NOTES', 'Triggers, medicine and notes', 'What set it off, what you took', '09-triggers-medicine-notes'),
        ('YOUR DATA STAYS HERE', 'Your data stays on your phone', 'No account, no cloud, nothing leaves this phone', '10-privacy'),
    ],
    'ar': [
        ('مفكرة الصداع النصفي', 'سجّل النوبة بلمسة واحدة', 'ابدأ المؤقّت الآن وأضف التفاصيل لاحقًا', '01-home'),
        ('الشدة والأعراض', 'قيّم الألم والأعراض', 'قرص بكلمات واضحة، ثم ما شعرت به', '02-entry'),
        ('شهرك في نظرة', 'شاهد شهرك بنظرة واحدة', 'اللون يبيّن شدة كل نوبة', '03-calendar'),
        ('كل إدخال محفوظ', 'كل يوم وكل إدخال', 'الوقت والشدة والمدة في مكان واحد', '04-day'),
        ('تقرير لطبيبك', 'تقرير واضح لطبيبك', 'ثمانية أسابيع، جاهزة للعرض أو الطباعة', '05-report'),
        ('العلامات العاجلة', 'اعرف العلامات العاجلة', 'العلامات التي تعني اطلب المساعدة الآن', '06-urgent-signs'),
        ('النمط عبر الأشهر', 'شاهد النمط عبر الأشهر', 'التكرار والشدة، شهرًا بشهر', '07-analysis'),
        ('درجة MIDAS', 'درجة MIDAS تُحسب لك', 'الاستبيان المنشور، محسوبًا', '08-midas'),
        ('المحفزات والملاحظات', 'المحفزات والدواء والملاحظات', 'ما أثارها وما أخذته', '09-triggers-medicine-notes'),
        ('بياناتك تبقى هنا', 'بياناتك تبقى على هاتفك', 'بلا حساب وبلا سحابة، لا شيء يخرج من هذا الهاتف', '10-privacy'),
    ],
}


def frame(locale, entry):
    label, headline, sub, capture = entry
    return {'label': label, 'headline': [{'text': headline}], 'sub': sub,
            'capture': capture}



BASE_HEAD = None


def fit(locale, fr):
    """The largest headline size at which no line is left holding one word.

    The order's titles are longer than the copy the Play set wrote for itself,
    and at the base size "Log an attack in one tap" breaks as "Log an attack in
    one / tap": a single word alone on the second line reads as a mistake. The
    size comes down per frame until the break is even, and never below the
    floor, so a title that cannot fit evenly stays at the floor and is reported
    rather than shrunk further. Frames keep one size unless their own title
    forces it, which is what keeps the set from looking uneven.
    """
    rtl = locale in F.RTL
    attr = 'RTL_HEAD_SIZE' if rtl else 'HEAD_SIZE'
    base = getattr(F, attr)
    floor = int(base * 0.70)
    size = base
    while size >= floor:
        font = F.ImageFont.truetype(F.FONT_BOLD, size)
        lines = F.wrap(F.tokens(fr['headline']), font, F.HEAD_MAX_W)
        if all(len(line) > 1 for line in lines) or len(lines) == 1:
            return attr, size
        size -= 4
    print('    %s: "%s" cannot break evenly above the floor; kept at %d'
          % (locale, fr['headline'][0]['text'], floor))
    return attr, floor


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
            ROOT, 'fastlane', 'screenshots', locale, 'apple-iphone')
        os.makedirs(out_dir, exist_ok=True)
        for i, entry in enumerate(entries, start=args.frame or 1):
            for _n, _v in BASE_ATTRS.items():
                setattr(F, _n, _v)
            fr = frame(locale, entry)
            fr['trim'] = TRIMS.get((locale, fr['capture']), 0)
            attr, size = fit(locale, fr)
            setattr(F, attr, size)
            path = F.render(locale, i, fr, out_dir)
            made.append(path)
    print('frames: %d' % len(made))
    for p in made[:3]:
        print('  ' + os.path.relpath(p, ROOT))


if __name__ == '__main__':
    main()
