#!/usr/bin/env python3
"""Read/apply App Review Notes for migrainediary version 1.0.
Notes text: docs/store/app-review-notes.txt. Modes: inspect | apply."""
import os, sys, time, json
import jwt, requests
MODE = sys.argv[1] if len(sys.argv) > 1 else 'inspect'
VERSION = sys.argv[2] if len(sys.argv) > 2 else '1.0'
API = 'https://api.appstoreconnect.apple.com'
BUNDLE = 'com.roidnet.migrainediary'
def token():
    now = int(time.time())
    return jwt.encode({'iss': os.environ['ASC_ISSUER_ID'], 'iat': now,
                       'exp': now + 900, 'aud': 'appstoreconnect-v1'},
                      os.environ['ASC_KEY_P8'], algorithm='ES256',
                      headers={'kid': os.environ['ASC_KEY_ID'], 'typ': 'JWT'})
def call(method, path, body=None, **params):
    h = {'Authorization': 'Bearer ' + token()}
    if body is not None: h['Content-Type'] = 'application/json'
    r = requests.request(method, API + path, headers=h, params=params, json=body)
    d = r.json() if r.content else {}
    print(method, path, '->', r.status_code, flush=True)
    if r.status_code >= 300: print(json.dumps(d)[:6000])
    return r.status_code, d
def getall(path, **params):
    out, url, first = [], path, True
    while url:
        if first:
            _, d = call('GET', url, **params); first = False
        else:
            d = requests.get(url, headers={'Authorization': 'Bearer ' + token()}).json()
        out += d.get('data', []); url = (d.get('links') or {}).get('next')
    return out
notes = open('docs/store/app-review-notes.txt', encoding='utf-8').read().strip()
print('NOTES_CHARS', len(notes))
app = getall('/v1/apps', **{'filter[bundleId]': BUNDLE})[0]['id']
print('APP', app)
ver = None
for v in getall(f'/v1/apps/{app}/appStoreVersions', **{'filter[platform]': 'IOS', 'limit': 20}):
    a = v['attributes']; print('VERSION', a.get('versionString'), a.get('appStoreState'), a.get('releaseType'), v['id'])
    if a.get('versionString') == VERSION: ver = v
if not ver: print('BLOCKER version not found'); sys.exit(1)
st, d = call('GET', f"/v1/appStoreVersions/{ver['id']}/appStoreReviewDetail")
detail = d.get('data') or {}; attrs = detail.get('attributes') or {}
print('REVIEW_DETAIL_ID', detail.get('id'), 'notes_len', len(attrs.get('notes') or ''))
if MODE == 'apply':
    want = {'notes': notes, 'contactFirstName': attrs.get('contactFirstName') or 'Muhammad',
            'contactLastName': attrs.get('contactLastName') or 'RoidNet',
            'contactEmail': 'info@roidnet.com', 'contactPhone': '+905510185488',
            'demoAccountRequired': False}
    if detail.get('id'):
        st, d = call('PATCH', f"/v1/appStoreReviewDetails/{detail['id']}",
                     {'data': {'type': 'appStoreReviewDetails', 'id': detail['id'], 'attributes': want}})
    else:
        st, d = call('POST', '/v1/appStoreReviewDetails',
                     {'data': {'type': 'appStoreReviewDetails', 'attributes': want,
                               'relationships': {'appStoreVersion': {'data': {'type': 'appStoreVersions', 'id': ver['id']}}}}})
    if st >= 300: print('BLOCKER apply rejected'); sys.exit(1)
st, d = call('GET', f"/v1/appStoreVersions/{ver['id']}/appStoreReviewDetail")
attrs = (d.get('data') or {}).get('attributes') or {}
live = (attrs.get('notes') or '').strip()
print('VERIFY notes_match =', live == notes, 'live_chars =', len(live))
print('VERIFY contact', attrs.get('contactFirstName'), attrs.get('contactEmail'), attrs.get('contactPhone'), attrs.get('demoAccountRequired'))
