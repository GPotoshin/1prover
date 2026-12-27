#!/bin/sh
# Gets the Why3 source of one gallery example, so that porting it is mechanical.
#
#   sh test/toccata/port_helper.sh find          # writes /tmp/gal/find.mlw and prints the path
#   sh test/toccata/port_helper.sh --all         # the same for every name in GALLERY_BATCHES.md
#
# Where the code comes from, in the order that is tried. All three were learned the hard way on 2026-12-27:
#
#   1. the GitHub mirror AdaCore/why3, `examples/<name>.mlw` or every `examples/<name>/*.mlw` for the
#      examples that are several files. This is the canonical repository layout, it answers, and it
#      gives the *original* source instead of a rendered page. It is the only one that is reliable.
#   2. web.archive.org of the gallery page, **https only** - port 80 is refused, which is why the first
#      version of this script kept "failing" with `curl: (7) Failed to connect ... port 80`. The plain
#      /web/2026/ form finds the nearest snapshot itself; `id_` needs an exact timestamp.
#   3. the gallery site itself, toccata.gitlabpages.inria.fr, which does not answer at all (both schemes
#      time out). Kept only for the day it comes back.
#
# Wayback also rate-limits our address when many sessions fetch at once, so --all is meant to be run
# once, by one person, and everybody else reads /tmp/gal/<name>.mlw. A page is only accepted when it
# really holds Why3 code; a 302, an error page or a nav-only capture used to be cached as if it were
# the source, and that is the second reason ports started from nothing.
set -u
exec python3 - "$@" <<'PY'
import json, os, re, html, subprocess, sys, time

GAL = '/tmp/gal'
GALLERY = 'https://toccata.gitlabpages.inria.fr/toccata/gallery'
MIRROR = 'https://raw.githubusercontent.com/AdaCore/why3/master'
TREE = f'{GAL}/why3tree.json'
SNAPSHOTS = ['2026', '20261206131048id_', '20240601000000id_', '2023']
WHY3 = re.compile(r'\b(let|module|use|predicate|type|function|inductive|lemma)\b')


def curl(url, timeout=60):
    """The bytes at url, or None. -f so that a 404 is a failure and not a file of HTML."""
    r = subprocess.run(['curl', '-fsSL', '--max-time', str(timeout), url],
                       capture_output=True)
    return r.stdout.decode('utf-8', 'replace') if r.returncode == 0 and r.stdout else None


def example_files():
    """The .mlw paths of the mirror's examples directory, or None when it cannot be listed."""
    if not os.path.exists(TREE):
        page = curl('https://api.github.com/repos/AdaCore/why3/git/trees/master?recursive=1')
        if not page:
            return None
        open(TREE, 'w').write(page)
    try:
        tree = json.load(open(TREE))
    except Exception:
        os.remove(TREE)
        return None
    return [e['path'] for e in tree['tree']
            if e['path'].startswith('examples/') and e['path'].endswith('.mlw')]


def from_mirror(name):
    paths = example_files()
    if paths is None:
        return None, 'the mirror cannot be listed'
    if f'examples/{name}.mlw' in paths:
        chosen = [f'examples/{name}.mlw']
    else:
        chosen = sorted(p for p in paths if p.startswith(f'examples/{name}/'))
    if not chosen:
        return None, 'not in the mirror'
    parts = []
    for path in chosen:
        text = curl(f'{MIRROR}/{path}')
        if text is None:
            return None, f'the mirror has no {path}'
        parts.append((path, text))
    body = '\n\n'.join(f'(* ---- {p} ---- *)\n\n{t.strip()}' for p, t in parts)
    return body + '\n', f'{len(chosen)} file(s) from the mirror'


def from_wayback(name):
    url = f'{GALLERY}/{name}.en.html'
    for attempt in range(3):
        for stamp in SNAPSHOTS:
            page = curl(f'https://web.archive.org/web/{stamp}/{url}')
            if not page or '<pre' not in page:
                continue
            blocks = [html.unescape(re.sub(r'<[^>]+>', '', p))
                      for p in re.findall(r'<pre[^>]*>(.*?)</pre>', page, re.S)]
            code = [b for b in blocks if WHY3.search(b)]
            if code:
                body = '\n\n(* ---- next block ---- *)\n\n'.join(b.strip('\n') for b in code)
                return body + '\n', f'{len(code)} pre block(s) from wayback {stamp}'
        time.sleep(3 * (attempt + 1))
    return None, 'no wayback snapshot with code in it'


def fetch(name):
    out = f'{GAL}/{name}.mlw'
    os.makedirs(GAL, exist_ok=True)
    if os.path.exists(out) and os.path.getsize(out) > 0:
        print(f'cached   {out}  ({sum(1 for _ in open(out))} lines)')
        return True
    why = []
    for source in (from_mirror, from_wayback):
        body, reason = source(name)
        why.append(f'{source.__name__[5:]}: {reason}')
        if body:
            open(out, 'w').write(body)
            print(f'{out}  ({len(body.splitlines())} lines, {reason})')
            return True
    print(f'FAILED   {name}')
    for line in why:
        print(f'         {line}')
    return False


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit('usage: port_helper.sh <name> | --all')
    if sys.argv[1] == '--all':
        here = os.path.dirname(os.path.abspath(sys.argv[0])) if '__file__' in dir() else '.'
        batches = 'test/toccata/GALLERY_BATCHES.md'
        if not os.path.exists(batches):
            batches = os.path.join(here, 'GALLERY_BATCHES.md')
        names = re.findall(r'^- `(.*)`$', open(batches).read(), re.M)
        ok = sum(fetch(n) for n in names)
        print(f'{ok} of {len(names)} sources are in {GAL}')
    else:
        sys.exit(0 if fetch(sys.argv[1]) else 1)
PY
