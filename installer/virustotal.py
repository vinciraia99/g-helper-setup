"""Controlla dei file con VirusTotal e scrive l'esito in Markdown e, per il badge dei README, in JSON. Esce con un errore se uno non passa.

Un file non passa se uno degli antivirus principali (MAIN) riconosce una minaccia precisa o se le segnalazioni sono piu' di
TOLERATED. I sospetti statistici (HEURISTIC) contano solo nel totale: gli exe nuovi e non firmati ne ricevono spesso.
Nell'esito compaiono comunque tutte le segnalazioni.

Uso: VT_API_KEY=... python installer/virustotal.py esito.md badge.json file...
"""
import hashlib
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request
import uuid

API = 'https://www.virustotal.com/api/v3'
MAIN = {'Microsoft', 'Kaspersky', 'BitDefender', 'ESET-NOD32', 'Sophos', 'Symantec', 'Avast', 'AVG', 'TrendMicro', 'Malwarebytes'}
TOLERATED = 5
HEURISTIC = re.compile(r'!ml\b|\bML\.|\.ml\.|@AI\b|\bheur|\bscore\b|confidence', re.I)
MIN_ENGINES = 40  # Con meno risposte l'analisi non e' completa.
PAUSE = 16  # La chiave gratuita permette 4 richieste al minuto.
WAIT = 25 * 60


def request(url, data=None, headers=None):
    time.sleep(PAUSE)
    call = urllib.request.Request(url, data=data, headers={'x-apikey': os.environ['VT_API_KEY'], **(headers or {})})
    for attempt in range(4):
        try:
            with urllib.request.urlopen(call, timeout=180) as answer:
                return json.load(answer)
        except urllib.error.HTTPError as error:
            if error.code != 429 and error.code < 500 or attempt == 3:
                raise
        except (urllib.error.URLError, TimeoutError):
            if attempt == 3:
                raise
        time.sleep(60)


def upload(path, content):
    url = f'{API}/files'
    if len(content) > 32_000_000:
        url = request(f'{API}/files/upload_url')['data']
    border = uuid.uuid4().hex
    name = os.path.basename(path)
    body = (f'--{border}\r\nContent-Disposition: form-data; name="file"; filename="{name}"\r\n'
            f'Content-Type: application/octet-stream\r\n\r\n').encode() + content + f'\r\n--{border}--\r\n'.encode()
    return request(url, body, {'Content-Type': f'multipart/form-data; boundary={border}'})['data']['id']


def send(path):
    """(sha256, numero dell'analisi)"""
    with open(path, 'rb') as file:
        content = file.read()
    return hashlib.sha256(content).hexdigest(), upload(path, content)


def results_of(path, analysis):
    """I risultati per motore."""
    limit = time.monotonic() + WAIT
    while time.monotonic() < limit:
        found = request(f'{API}/analyses/{analysis}')['data']['attributes']
        if found['status'] == 'completed':
            return found['results']
    raise TimeoutError(f'{path}: analisi non terminata in tempo')


def verdict(results):
    """(passa, segnalazioni per motore, motori che hanno risposto)"""
    flagged = {name: str(result.get('result') or 'senza nome') for name, result in sorted(results.items())
               if result['category'] in ('malicious', 'suspicious')}
    precise = [name for name, threat in flagged.items() if name in MAIN and not HEURISTIC.search(threat)]
    engines = sum(result['category'] in ('malicious', 'suspicious', 'undetected', 'harmless') for result in results.values())
    return engines >= MIN_ENGINES and len(flagged) <= TOLERATED and not precise, flagged, engines


def badge(worst):
    """Il formato di https://shields.io/badges/endpoint-badge; worst e' (segnalazioni, motori) del file che ne ha di piu'."""
    return {'schemaVersion': 1, 'label': 'antivirus', 'message': f'OK · VirusTotal max {worst[0]}/{worst[1]}', 'color': 'brightgreen'}


def main():
    report, badge_path, *paths = sys.argv[1:]
    if not paths:
        sys.exit('Nessun file da controllare.')
    worst = (0, 0)
    rows, failed = ['| File | VirusTotal | Segnalazioni |', '| --- | --- | --- |'], []
    sent = [(path, *send(path)) for path in paths]
    for path, digest, analysis in sent:
        passed, flagged, engines = verdict(results_of(path, analysis))
        name = os.path.basename(path)
        rows.append(f"| {name} | [{len(flagged)}/{engines}](https://www.virustotal.com/gui/file/{digest}) | {', '.join(f'{engine} (`{threat}`)' for engine, threat in flagged.items()) or 'nessuna'} |")
        worst = max(worst, (len(flagged), engines))
        if not passed:
            failed.append(name)
    text = '\n'.join(rows) + '\n'
    with open(report, 'w', encoding='utf-8') as file:
        file.write(text)
    print(text)
    if failed:
        sys.exit('Non superano il controllo: ' + ', '.join(failed))
    with open(badge_path, 'w', encoding='utf-8') as file:
        json.dump(badge(worst), file, ensure_ascii=False)


if __name__ == '__main__':
    main()
