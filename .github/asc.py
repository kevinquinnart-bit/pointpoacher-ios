#!/usr/bin/env python3
"""asc.py v3 (1 Jan 2027) - what the TestFlight workflow asks Apple, with the App Store Connect key in the secret APPLE_KEY.

APPLE_KEY is one line, made by Kevin's key page: PP1.<key id>.<issuer id>.<the .p8 text without its first and last line>
  asc.py unpack FOLDER   write FOLDER/AuthKey_<id>.p8 and put KEY_ID, ISSUER and KEY_FILE in $GITHUB_ENV
  asc.py check           is the key good, are the two bundle IDs there (made if not), is the app there, which builds has it
  asc.py team            the same, and puts TEAM in $GITHUB_ENV, whether the app is there or not
  asc.py ready           the same, but stops if the app is not there, and puts TEAM (Apple's Team ID) in $GITHUB_ENV
  asc.py cert FOLDER     Apple's distribution certificate and the two App Store profiles, ready to sign with: FOLDER/dist.p12, FOLDER/app.mobileprovision, FOLDER/ext.mobileprovision, and P12_PASS in $GITHUB_ENV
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


def signing_key():
    # The certificate's private key is worked out from APPLE_KEY, the same every time, so there is no second secret to keep and no new
    # certificate at every run (Apple allows only a few). Whoever holds APPLE_KEY could make a certificate anyway.
    import hashlib, math
    from cryptography.hazmat.primitives.asymmetric import rsa
    seed = hashlib.sha256(b'point poacher distribution key 1|' + ''.join(parts(os.environ.get('APPLE_KEY'))[2].split('\n')[1:-2]).encode()).digest()
    n = [0]

    def stream(size):
        n[0] += 1
        return int.from_bytes(hashlib.shake_256(seed + n[0].to_bytes(8, 'big')).digest(size), 'big')
    small = [x for x in range(3, 2000, 2) if all(x % y for y in range(3, int(x ** 0.5) + 1, 2))]

    def prime():
        while True:
            c = stream(128) | (3 << 1022) | 1
            if any(c % x == 0 for x in small) or math.gcd(c - 1, 65537) != 1:
                continue
            d, k = c - 1, 0
            while d % 2 == 0:
                d, k = d // 2, k + 1
            for _ in range(40):
                x = pow(2 + stream(128) % (c - 3), d, c)
                if x in (1, c - 1):
                    continue
                for _ in range(k - 1):
                    x = x * x % c
                    if x == c - 1:
                        break
                else:
                    break
            else:
                return c
    a, b = prime(), prime()
    a, b = max(a, b), min(a, b)
    d = pow(65537, -1, (a - 1) * (b - 1) // math.gcd(a - 1, b - 1))
    return rsa.RSAPrivateNumbers(a, b, d, d % (a - 1), d % (b - 1), pow(b, -1, a), rsa.RSAPublicNumbers(65537, a * b)).private_key()


def cert(folder):
    import datetime, secrets
    from cryptography import x509
    from cryptography.hazmat.primitives import hashes, serialization as ser
    from cryptography.hazmat.primitives.serialization import pkcs12
    key = signing_key()
    pub = lambda k: k.public_bytes(ser.Encoding.DER, ser.PublicFormat.SubjectPublicKeyInfo)
    mine, now = pub(key.public_key()), datetime.datetime.now(datetime.timezone.utc)
    got = None
    for c in ask('/v1/certificates?limit=200&filter[certificateType]=DISTRIBUTION')['data']:
        x = x509.load_der_x509_certificate(base64.b64decode(c['attributes']['certificateContent']))
        if pub(x.public_key()) == mine and x.not_valid_after_utc > now + datetime.timedelta(days=7):
            got = (c['id'], x)
    if got:
        print('certificate is there, good until', got[1].not_valid_after_utc.date())
    else:
        csr = x509.CertificateSigningRequestBuilder().subject_name(x509.Name([x509.NameAttribute(x509.NameOID.COMMON_NAME, 'Point Poacher')])).sign(key, hashes.SHA256())
        c = ask('/v1/certificates', {'data': {'type': 'certificates', 'attributes': {'certificateType': 'DISTRIBUTION', 'csrContent': csr.public_bytes(ser.Encoding.PEM).decode()}}})['data']
        got = (c['id'], x509.load_der_x509_certificate(base64.b64decode(c['attributes']['certificateContent'])))
        print('certificate made, good until', got[1].not_valid_after_utc.date())
    word = secrets.token_hex(16)
    print('::add-mask::' + word)
    enc = ser.PrivateFormat.PKCS12.encryption_builder().kdf_rounds(2048).key_cert_algorithm(pkcs12.PBES.PBESv1SHA1And3KeyTripleDESCBC).hmac_hash(hashes.SHA1()).build(word.encode())   # the old kind: the Mac's own tool reads no newer one
    os.makedirs(folder, exist_ok=True)
    with open(os.open(os.path.join(folder, 'dist.p12'), os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600), 'wb') as o:
        o.write(pkcs12.serialize_key_and_certificates(b'Point Poacher', key, got[1], None, enc))
    for ident, name, f in ((APP, 'Point Poacher store', 'app'), (EXT, 'Point Poacher alerts store', 'ext')):
        for x in ask('/v1/profiles?limit=200')['data']:
            if x['attributes']['name'] == name:
                ask('/v1/profiles/' + x['id'], method='DELETE')
        bid = next(x['id'] for x in ask('/v1/bundleIds?limit=200&filter[identifier]=' + ident)['data'] if x['attributes']['identifier'] == ident)
        x = ask('/v1/profiles', {'data': {'type': 'profiles', 'attributes': {'name': name, 'profileType': 'IOS_APP_STORE'}, 'relationships': {
            'bundleId': {'data': {'type': 'bundleIds', 'id': bid}}, 'certificates': {'data': [{'type': 'certificates', 'id': got[0]}]}}}})['data']
        with open(os.path.join(folder, f + '.mobileprovision'), 'wb') as o:
            o.write(base64.b64decode(x['attributes']['profileContent']))
        print('profile made:', name)
    with open(os.environ['GITHUB_ENV'], 'a') as o:
        o.write('P12_PASS=%s\n' % word)


def app():
    d = [x for x in ask('/v1/apps?filter[bundleId]=' + APP)['data'] if x['attributes']['bundleId'] == APP]
    return d[0] if d else None


def builds(a):
    return ask('/v1/builds?limit=10&sort=-uploadedDate&filter[app]=' + a['id'])['data']


def check():
    team = bundle(APP, 'Point Poacher', ['PUSH_NOTIFICATIONS'])
    bundle(EXT, 'Point Poacher alerts', [])
    a = app()
    if not a:
        print('::notice::The key works. The app is not in App Store Connect yet.')
        return team, a
    print('::notice::The key works and the app is there: %s' % a['attributes']['name'])
    for b in builds(a):
        print('build', b['attributes']['version'], b['attributes']['processingState'], b['attributes']['uploadedDate'], 'works until', b['attributes'].get('expirationDate'))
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
    elif what == 'cert':
        cert(sys.argv[2])
    elif what == 'wait':
        wait(sys.argv[2])
    else:
        sys.exit(__doc__)
