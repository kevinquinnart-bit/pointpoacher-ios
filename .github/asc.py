#!/usr/bin/env python3
"""asc.py v2 (1 Jan 2027) - what the TestFlight workflow asks Apple, with the App Store Connect key in the secret APPLE_KEY.

APPLE_KEY is one line, made by Kevin's key page: PP1.<key id>.<issuer id>.<the .p8 text without its first and last line>
  asc.py unpack FOLDER   write FOLDER/AuthKey_<id>.p8 and put KEY_ID, ISSUER and KEY_FILE in $GITHUB_ENV
  asc.py check           is the key good, are the two bundle IDs there (made if not), is the app there, which builds has it
  asc.py team            the same, and puts TEAM in $GITHUB_ENV, whether the app is there or not
  asc.py ready           the same, but stops if the app is not there, and puts TEAM (Apple's Team ID) in $GITHUB_ENV
  asc.py wait NUMBER     wait for Apple to finish with that build, then put it in front of the testers
Nothing of the key is ever printed."""
import base64, json, os, re, sys, time, urllib.error, urllib.parse, urllib.request

APP, EXT, API = 'com.pointpoacher.app', 'com.pointpoacher.app.alerts', os.environ.get('ASC_API', 'https://api.appstoreconnect.apple.com')


def parts(line):
    m = re.fullmatch(r'PP1\.([A-Z0-9]{10})\.([0-9a-f-]{36})\.([A-Za-z0-9+/=]{100,400})', (line or '').strip())
    if not m:
        sys.exit('::error::APPLE_KEY is missing, or is not the line from the key page')
    body = m.group(3)
    return m.group(1), m.group(2), '-----BEGIN PRIVATE KEY-----\n' + '\n'.join(body[i:i + 64] for i in range(0, len(body), 64)) + '\n-----END PRIVATE KEY-----\n'


def token():
    from cryptography.hazmat.primitives import hashes, serialization
    from cryptography.hazmat.primitives.asymmetric import ec
    from cryptography.hazmat.primitives.asymmetric.utils import decode_dss_signature
    kid, iss, pem = parts(os.environ.get('APPLE_KEY'))
    b = lambda x: base64.urlsafe_b64encode(x).rstrip(b'=').decode()
    now = int(time.time())
    head = b(json.dumps({'alg': 'ES256', 'kid': kid, 'typ': 'JWT'}).encode()) + '.' + b(json.dumps({'iss': iss, 'iat': now - 20, 'exp': now + 900, 'aud': 'appstoreconnect-v1'}).encode())
    r, s = decode_dss_signature(serialization.load_pem_private_key(pem.encode(), None).sign(head.encode(), ec.ECDSA(hashes.SHA256())))
    return head + '.' + b(r.to_bytes(32, 'big') + s.to_bytes(32, 'big'))


def ask(path, body=None, method=None, soft=False):
    q = urllib.request.Request(API + path, json.dumps(body).encode() if body else None, {'Authorization': 'Bearer ' + token(), 'Content-Type': 'application/json'}, method=method or ('POST' if body else 'GET'))
    try:
        with urllib.request.urlopen(q, timeout=60) as r:
            t = r.read()
            return json.loads(t) if t else {}
    except urllib.error.HTTPError as e:
        t = e.read().decode('utf-8', 'replace')
        try:
            why = '; '.join((x.get('code', '') + ' ' + x.get('detail', x.get('title', ''))).strip() for x in json.loads(t)['errors'])
        except Exception:
            why = t[:300]
        if soft:
            return {'error': e.code, 'why': why}
        sys.exit('::error::Apple said %s to %s: %s' % (e.code, path.split('?')[0], why))


def bundle(ident, name, caps):
    got = [x for x in ask('/v1/bundleIds?limit=200&filter[identifier]=' + ident)['data'] if x['attributes']['identifier'] == ident]
    if got:
        x = got[0]
        print('bundle ID', ident, 'is there')
    else:
        x = ask('/v1/bundleIds', {'data': {'type': 'bundleIds', 'attributes': {'identifier': ident, 'name': name, 'platform': 'IOS'}}})['data']
        print('bundle ID', ident, 'made')
    bid, team = x['id'], x['attributes'].get('seedId', '')
    have = {y['attributes']['capabilityType'] for y in ask('/v1/bundleIds/%s/bundleIdCapabilities' % bid)['data']}
    for c in caps:
        if c not in have:
            r = ask('/v1/bundleIdCapabilities', {'data': {'type': 'bundleIdCapabilities', 'attributes': {'capabilityType': c}, 'relationships': {'bundleId': {'data': {'type': 'bundleIds', 'id': bid}}}}}, soft=True)
            print('  ', c, r.get('why') or 'switched on')
    return team


def app():
    d = [x for x in ask('/v1/apps?filter[bundleId]=' + APP)['data'] if x['attributes']['bundleId'] == APP]
    return d[0] if d else None


def builds(a):
    return ask('/v1/builds?limit=10&sort=-uploadedDate&filter[app]=' + a['id'])['data']


def check():
    team = bundle(APP, 'Point Poacher', ['PUSH_NOTIFICATIONS', 'APP_GROUPS'])
    bundle(EXT, 'Point Poacher alerts', ['APP_GROUPS'])
    a = app()
    if not a:
        print('::notice::The key works. The app is not in App Store Connect yet.')
        return team, a
    print('::notice::The key works and the app is there: %s' % a['attributes']['name'])
    for b in builds(a):
        print('build', b['attributes']['version'], b['attributes']['processingState'], b['attributes']['uploadedDate'])
    return team, a


def wait(number):
    a = app() or sys.exit('::error::The app is not in App Store Connect')
    b = None
    for _ in range(int(os.environ.get('TRIES', 80))):
        b = next((x for x in builds(a) if x['attributes']['version'] == str(number)), None)
        st = b['attributes']['processingState'] if b else 'not there yet'
        print(time.strftime('%H:%M:%S'), st, flush=True)
        if st == 'VALID':
            break
        if st in ('INVALID', 'FAILED'):
            sys.exit('::error::Apple turned build %s down (%s). The reason is in the email to Kevin.' % (number, st))
        time.sleep(float(os.environ.get('PAUSE', 30)))
    else:
        sys.exit('::error::Apple has not finished with build %s yet' % number)
    g = next((x for x in ask('/v1/apps/%s/betaGroups?limit=50' % a['id'])['data'] if x['attributes'].get('isInternalGroup')), None)
    if not g:
        g = ask('/v1/betaGroups', {'data': {'type': 'betaGroups', 'attributes': {'name': 'Kevin', 'isInternalGroup': True, 'hasAccessToAllBuilds': True}, 'relationships': {'app': {'data': {'type': 'apps', 'id': a['id']}}}}})['data']
        print('group for Kevin made')
    me = ask('/v1/users?limit=10&filter[roles]=ACCOUNT_HOLDER')['data'][0]['attributes']   # his address is never written down here or printed
    print('::add-mask::' + me['username'])
    q = '/v1/betaTesters?limit=5&filter[betaGroups]=%s&filter[email]=%s' % (g['id'], urllib.parse.quote(me['username']))
    if ask(q)['data']:
        print('Kevin is in the group')
    else:
        r = ask('/v1/betaTesters', {'data': {'type': 'betaTesters', 'attributes': {'email': me['username'], 'firstName': me.get('firstName') or 'Kevin', 'lastName': me.get('lastName') or ''}, 'relationships': {'betaGroups': {'data': [{'type': 'betaGroups', 'id': g['id']}]}}}}, soft=True)
        print('Kevin', 'could not be put in the group: ' + r['why'] if r.get('error') else 'put in the group')
    print('::notice::Build %s is ready in TestFlight for the group %s' % (number, g['attributes']['name']))


if __name__ == '__main__':
    what = sys.argv[1] if len(sys.argv) > 1 else ''
    if what == 'unpack':
        kid, iss, pem = parts(os.environ.get('APPLE_KEY'))
        for x in [kid, iss] + pem.split('\n')[1:-2]:
            print('::add-mask::' + x)
        f = os.path.join(sys.argv[2], 'AuthKey_%s.p8' % kid)
        os.makedirs(sys.argv[2], exist_ok=True)
        with open(os.open(f, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600), 'w') as o:
            o.write(pem)
        with open(os.environ['GITHUB_ENV'], 'a') as o:
            o.write('KEY_ID=%s\nISSUER=%s\nKEY_FILE=%s\n' % (kid, iss, f))
    elif what == 'check':
        check()
    elif what in ('ready', 'team'):
        team, a = check()
        if not a and what == 'ready':
            sys.exit('::error::Make the app in App Store Connect first')
        if not re.fullmatch(r'[A-Z0-9]{10}', team or ''):
            sys.exit('::error::Apple did not give the Team ID')
        print('::add-mask::' + team)
        with open(os.environ['GITHUB_ENV'], 'a') as o:
            o.write('TEAM=%s\n' % team)
    elif what == 'wait':
        wait(sys.argv[2])
    else:
        sys.exit(__doc__)
