import json
import os
import sys

AUDIO = ('.mp3', '.m4a', '.ogg', '.wav', '.flac', '.aac', '.opus')
COVER = ('cover.jpg', 'cover.jpeg', 'cover.png')


def scan(pfad):
    knoten = {
        'name': os.path.basename(os.path.normpath(pfad)) or pfad,
        'ordner': [],
        'titel': []
    }
    for eintrag in sorted(os.listdir(pfad)):
        voll = os.path.join(pfad, eintrag)
        if os.path.isdir(voll):
            knoten['ordner'].append(scan(voll))
        elif eintrag.lower().endswith(AUDIO):
            knoten['titel'].append(eintrag)
        elif eintrag.lower() in COVER and 'cover' not in knoten:
            knoten['cover'] = eintrag
    return knoten


if __name__ == '__main__':
    quelle = sys.argv[1] if len(sys.argv) > 1 else '.'
    ziel = sys.argv[2] if len(sys.argv) > 2 else os.path.join(quelle, 'lieder.json')
    with open(ziel, 'w', encoding='utf-8') as f:
        json.dump(scan(quelle), f, ensure_ascii=False, indent=2)
    print('geschrieben:', ziel)
