"""The copy on each designed store frame, and the geometry the compositor draws it in.

This is the one file the words and the pixels both come from: tools/store_frames.py
reads CONFIG here to draw, and store-sheet/checks/price_gate.py reads the same CONFIG
to check that no frame carries a price or a free claim. Before this file the copy lived
in store/frames_copy.json, which the gate could not read, so a claim could reach a frame
with nothing looking.

A change to a headline is a change here and a re-run; a change to the app is a
re-capture first, because the compositor never runs the app.
"""

CONFIG = {
    "frame": {'canvas': [1080, 2160], 'card': {'sides': 'inset', 'bottom': 'cut', 'corner': 'rounded-top'}},
    "frames": {
        'en-US': [
            {
                "capture": '01-home',
                "pill": 'MIGRAINE DIARY',
                "lines": [[('Log it in ', False), ('one tap', True)]],
                "sub": 'Start it when it begins, add detail later',
            },
            {
                "capture": '02-entry',
                "pill": 'SEVERITY, NOT A GUESS',
                "lines": [[('A dial with ', False), ('plain words', True)]],
                "sub": '1 is mild, 10 is the worst you have had',
            },
            {
                "capture": '03-calendar',
                "pill": 'THE MONTH AT A GLANCE',
                "lines": [[('See the pattern, ', False), ('not the days', True)]],
                "sub": 'Colour shows how severe each attack was',
            },
            {
                "capture": '04-day',
                "pill": 'FILL IN A DAY LATER',
                "lines": [[('Backfill a day in ', False), ('seconds', True)]],
                "sub": 'Time, severity and duration in one sheet',
            },
            {
                "capture": '05-report',
                "pill": 'A REPORT FOR YOUR DOCTOR',
                "lines": [[('Eight weeks, ', False), ('ready to show', True)]],
                "sub": 'Frequency, severity and MIDAS grade',
            },
            {
                "capture": '06-urgent-signs',
                "pill": 'URGENT SIGNS',
                "lines": [[('Know when to ', False), ('seek help', True)]],
                "sub": 'The NICE CG150 red flags, listed',
            },
            {
                "capture": '08-midas',
                "pill": 'MIDAS, SCORED',
                "lines": [[('Disability, ', False), ('measured', True)]],
                "sub": 'The published questionnaire, totalled',
            },
            {
                "capture": '10-privacy',
                "pill": 'YOUR DATA STAYS HERE',
                "lines": [[('No account, ', False), ('no cloud', True)]],
                "sub": 'Everything you enter stays on this phone',
            },
        ],
        'ar': [
            {
                "capture": '01-home',
                "pill": 'مفكرة الصداع النصفي',
                "lines": [[('سجّل النوبة ', False), ('في لمحة', True)]],
                "sub": 'ابدأ المؤقّت الآن وأضف التفاصيل لاحقًا',
            },
            {
                "capture": '02-entry',
                "pill": 'شدة النوبة بلا تخمين',
                "lines": [[('قرص يشرح الحالة ', False), ('بكلمات', True)]],
                "sub": '1 خفيف، و 10 أشدّ ما مررت به',
            },
            {
                "capture": '03-calendar',
                "pill": 'شهرك في نظرة',
                "lines": [[('شاهد النمط ', False), ('لا الأيام', True)]],
                "sub": 'اللون يبيّن شدة كل نوبة',
            },
            {
                "capture": '04-day',
                "pill": 'أضف يومًا سابقًا',
                "lines": [[('املأ يومًا ', False), ('في ثوانٍ', True)]],
                "sub": 'الوقت والشدة والمدة في نافذة واحدة',
            },
            {
                "capture": '05-report',
                "pill": 'تقرير لطبيبك',
                "lines": [[('ثمانية أسابيع ', False), ('جاهزة للعرض', True)]],
                "sub": 'التكرار والشدة ودرجة MIDAS',
            },
            {
                "capture": '06-urgent-signs',
                "pill": 'علامات تستدعي الطبيب',
                "lines": [[('اعرف ', False), ('متى تطلب المساعدة', True)]],
                "sub": 'علامات NICE CG150 الحمراء، مفصّلة',
            },
            {
                "capture": '08-midas',
                "pill": 'درجة MIDAS',
                "lines": [[('قياس ', False), ('دقيق', True), (' للإعاقة', False)]],
                "sub": 'الاستبيان المنشور محسوبًا',
            },
            {
                "capture": '10-privacy',
                "pill": 'بياناتك تبقى هنا',
                "lines": [[('بلا حساب ', False), ('ولا سحابة', True)]],
                "sub": 'كل ما تدخله يبقى على هذا الهاتف',
            },
        ],
    },
}


def as_frames():
    """The frame copy per locale, for a caller that wants only the words."""
    return CONFIG["frames"]
