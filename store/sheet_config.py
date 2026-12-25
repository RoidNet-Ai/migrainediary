"""The copy on each designed store frame, and the geometry the compositor draws it in.

This is the one file the words and the pixels both come from: tools/store_frames.py
reads CONFIG here to draw, and the store-sheet copy gate reads the same CONFIG to
check that no frame carries a price, a free claim or a word the order bans. Before
this file the copy lived in store/frames_copy.json, which the gate could not read,
so a claim could reach a frame with nothing looking.

A change to a headline is a change here and a re-run; a change to the app is a
re-capture first, because the compositor never runs the app.
"""

CONFIG = {
    "frame": {'canvas': [1080, 2160],
 'card': {'sides': 'inset',
          'bottom': 'above the canvas edge, whole screen, never cut',
          'corner': 'rounded'}},
    "frames": {
        'en-US': [
            {
                "capture": '01-home',
                "pill": 'MIGRAINE DIARY',
                "lines": [[('Log an attack in one tap', False)]],
                "sub": 'Start it when it begins, add detail later',
            },
            {
                "capture": '02-entry',
                "pill": 'SEVERITY AND SYMPTOMS',
                "lines": [[('Rate pain and symptoms', False)]],
                "sub": 'A dial in plain words, then what you felt',
            },
            {
                "capture": '03-calendar',
                "pill": 'THE MONTH AT A GLANCE',
                "lines": [[('See your month at a glance', False)]],
                "sub": 'Colour shows how severe each attack was',
            },
            {
                "capture": '04-day',
                "pill": 'EVERY ENTRY, KEPT',
                "lines": [[('Every day, every entry', False)]],
                "sub": 'Time, severity and duration in one place',
            },
            {
                "capture": '05-report',
                "pill": 'FOR YOUR DOCTOR',
                "lines": [[('A clear report for your doctor', False)]],
                "sub": 'Eight weeks, ready to show or print',
            },
            {
                "capture": '06-urgent-signs',
                "pill": 'URGENT SIGNS',
                "lines": [[('Know the urgent signs', False)]],
                "sub": 'The red flags that mean get help now',
            },
            {
                "capture": '07-analysis',
                "pill": 'PATTERNS OVER MONTHS',
                "lines": [[('See patterns over months', False)]],
                "sub": 'Frequency and severity, month by month',
            },
            {
                "capture": '08-midas',
                "trim": 2470,
                "pill": 'MIDAS, FILLED IN',
                "lines": [[('MIDAS grade, added for you', False)]],
                "sub": 'The published questionnaire, totalled',
            },
        ],
        'ar': [
            {
                "capture": '01-home',
                "pill": 'مفكرة الصداع النصفي',
                "lines": [[('سجّل النوبة بلمسة واحدة', False)]],
                "sub": 'ابدأ المؤقّت الآن وأضف التفاصيل لاحقًا',
            },
            {
                "capture": '02-entry',
                "pill": 'الشدة والأعراض',
                "lines": [[('قيّم الألم والأعراض', False)]],
                "sub": 'قرص بكلمات واضحة، ثم ما شعرت به',
            },
            {
                "capture": '03-calendar',
                "pill": 'شهرك في نظرة',
                "lines": [[('شاهد شهرك بنظرة واحدة', False)]],
                "sub": 'اللون يبيّن شدة كل نوبة',
            },
            {
                "capture": '04-day',
                "pill": 'كل إدخال محفوظ',
                "lines": [[('كل يوم وكل إدخال', False)]],
                "sub": 'الوقت والشدة والمدة في مكان واحد',
            },
            {
                "capture": '05-report',
                "trim": 2685,
                "pill": 'تقرير لطبيبك',
                "lines": [[('تقرير واضح لطبيبك', False)]],
                "sub": 'ثمانية أسابيع، جاهزة للعرض أو الطباعة',
            },
            {
                "capture": '06-urgent-signs',
                "pill": 'العلامات العاجلة',
                "lines": [[('اعرف العلامات العاجلة', False)]],
                "sub": 'العلامات التي تعني اطلب المساعدة الآن',
            },
            {
                "capture": '07-analysis',
                "pill": 'النمط عبر الأشهر',
                "lines": [[('شاهد النمط عبر الأشهر', False)]],
                "sub": 'التكرار والشدة، شهرًا بشهر',
            },
            {
                "capture": '08-midas',
                "trim": 2718,
                "pill": 'درجة MIDAS',
                "lines": [[('درجة MIDAS تُحسب لك', False)]],
                "sub": 'الاستبيان المنشور، محسوبًا',
            },
        ],
    },
}


def as_frames():
    """The frame copy per locale, for a caller that wants only the words."""
    return CONFIG["frames"]
