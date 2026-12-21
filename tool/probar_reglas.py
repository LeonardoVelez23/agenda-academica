# Prueba las reglas de Firestore contra el proyecto real con las cuentas A y B.
# Uso: AGENDA_EMAIL_A=... AGENDA_EMAIL_B=... AGENDA_TEST_PASSWORD=... \
#      python3 tool/probar_reglas.py lib/firebase_options.dart
import json, os, re, sys, urllib.request, urllib.error
opts = open(sys.argv[1]).read()
KEY = re.search(r"apiKey: '([^']+)'", opts).group(1)
PROJ = 'agenda-academica-122031568'
BASE = f'https://firestore.googleapis.com/v1/projects/{PROJ}/databases/(default)/documents'

def call(method, url, body=None, token=None):
    req = urllib.request.Request(url, method=method, data=json.dumps(body).encode() if body is not None else None,
                                 headers={'Content-Type': 'application/json', **({'Authorization': f'Bearer {token}'} if token else {})})
    try:
        with urllib.request.urlopen(req) as r: return r.status, json.loads(r.read() or b'{}')
    except urllib.error.HTTPError as e: return e.code, json.loads(e.read() or b'{}')

def login(email):
    s, d = call('POST', f'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key={KEY}',
                {'email': email, 'password': os.environ['AGENDA_TEST_PASSWORD'], 'returnSecureToken': True})
    return d['idToken'], d['localId']

ta, ua = login(os.environ['AGENDA_EMAIL_A']); tb, ub = login(os.environ['AGENDA_EMAIL_B'])
ts = {'timestampValue': '2026-12-20T15:00:00Z'}
def doc(owner, title): return {'fields': {'propietario': {'stringValue': owner}, 'titulo': {'stringValue': title},
    'estado': {'stringValue': 'pendiente'}, 'fechaLimite': {'timestampValue': '2026-12-22T05:00:00Z'}, 'creadaEn': ts, 'actualizadaEn': ts}}
query = lambda owner: {'structuredQuery': {'from': [{'collectionId': 'tareas'}], 'where': {'fieldFilter': {'field': {'fieldPath': 'propietario'}, 'op': 'EQUAL', 'value': {'stringValue': owner}}}}}

res = []
s, d = call('POST', f'{BASE}/tareas?documentId=prueba-reglas', doc(ua, 'Tarea de prueba A'), ta); res.append(('A crea su tarea', s, 200))
s, d = call('GET', f'{BASE}/tareas/prueba-reglas', token=ta); res.append(('A lee su tarea', s, 200))
s, d = call('GET', f'{BASE}/tareas/prueba-reglas', token=tb); res.append(('B lee la tarea de A', s, 403))
s, d = call('POST', f'{BASE}:runQuery', query(ua), tb); res.append(('B consulta las tareas de A', s, 403))
s, d = call('PATCH', f'{BASE}/tareas/prueba-reglas', doc(ub, 'Robada'), tb); res.append(('B modifica la tarea de A', s, 403))
s, d = call('DELETE', f'{BASE}/tareas/prueba-reglas', token=tb); res.append(('B elimina la tarea de A', s, 403))
s, d = call('POST', f'{BASE}/tareas', doc(ua, 'Suplantada'), tb); res.append(('B crea una tarea a nombre de A', s, 403))
s, d = call('POST', f'{BASE}/tareas', doc(ua, '   '), ta); res.append(('A crea con título vacío', s, 403))
s, d = call('GET', f'{BASE}/tareas/prueba-reglas'); res.append(('Sin sesión lee la tarea', s, 403))
s, d = call('DELETE', f'{BASE}/tareas/prueba-reglas', token=ta); res.append(('A elimina su tarea', s, 200))
ok = True
for name, got, want in res:
    flag = 'OK ' if got == want else 'FALLA'; ok &= got == want
    print(f'{flag} {name}: HTTP {got} (esperado {want})')
print('TODAS OK' if ok else 'HAY FALLAS')
