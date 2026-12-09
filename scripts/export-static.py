#!/usr/bin/env python3
"""Export the site as static files (for GitHub Pages or any static host).

Starts the built binary, crawls every page reachable from / with GET
requests, and writes each page as <path>/index.html (so /docs/routing keeps
working as a URL), plus the static assets and a 404.html. Redirects become
small redirect pages.

    make static                      # → static/, links rooted at /
    make static BASE=/docs           # served from https://<org>.github.io/docs/

    python3 -I scripts/export-static.py --bin bin/ingot-linux-x86_64 --out static [--base /docs]

Forms (the guestbook, the login, the template showcase's form) are exported
as they render, but a static host can't answer their POSTs.
"""
import argparse
import http.client
import os
import re
import shutil
import subprocess
import sys
import time
from collections import deque
from urllib.parse import urlsplit

# Only real tags: code samples in the docs show markup escaped (&lt;a href=…),
# and those must stay exactly as written.
TAG = re.compile(r'<[a-zA-Z][^<>]*>')
LINK = re.compile(r'(\s(?:href|src|action)=")(/(?!/)[^"]*)(")')
# Pages worth a file: plain paths (no %-escapes: demo links like
# /hello/%3Cb%3E stay live-only), and not the JSON API.
CRAWL = re.compile(r'\s(?:href|src)="(/(?!/)(?!api/)[A-Za-z0-9/._~-]*)"')


def fetch(port, path):
    conn = http.client.HTTPConnection("127.0.0.1", port, timeout=10)
    conn.request("GET", path)
    r = conn.getresponse()
    body = r.read()
    headers = {k.lower(): v for k, v in r.getheaders()}
    conn.close()
    return r.status, headers, body


def out_path(out, path):
    """/ → index.html, /docs/x → docs/x/index.html, /css/app.css → css/app.css"""
    rel = path.strip("/")
    if not rel:
        return os.path.join(out, "index.html")
    if "." in rel.rsplit("/", 1)[-1]:
        return os.path.join(out, rel)
    return os.path.join(out, rel, "index.html")


def rebase(html, base):
    if not base:
        return html
    return TAG.sub(lambda t: LINK.sub(lambda m: m.group(1) + base + m.group(2) + m.group(3), t.group(0)), html)


def redirect_page(target):
    return ('<!DOCTYPE html><meta charset="utf-8"><title>Redirecting…</title>'
            f'<meta http-equiv="refresh" content="0; url={target}">'
            f'<link rel="canonical" href="{target}"><a href="{target}">{target}</a>\n')


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--bin", required=True)
    ap.add_argument("--out", default="static")
    ap.add_argument("--base", default="", help="URL prefix the site is served under, e.g. /docs")
    ap.add_argument("--port", type=int, default=18000 + os.getpid() % 1000)
    ap.add_argument("--runner", default=os.environ.get("RUNNER", ""))
    ap.add_argument("--expect-404", action="append", default=[], metavar="PATH",
                    help="a link that deliberately leads to the 404 page (repeatable)")
    args = ap.parse_args()
    base = args.base.rstrip("/")
    if base and not base.startswith("/"):
        base = "/" + base

    env = dict(os.environ, APP_PORT=str(args.port), APP_HOST="127.0.0.1", THREADS="1")
    cmd = ([args.runner] if args.runner else []) + [args.bin, "serve"]
    server = subprocess.Popen(cmd, env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    try:
        for _ in range(100):
            try:
                fetch(args.port, "/")
                break
            except OSError:
                time.sleep(0.1)
        else:
            sys.exit("the server did not start")

        if os.path.exists(args.out):
            shutil.rmtree(args.out)
        os.makedirs(args.out)

        seen, queue, pages, broken = set(), deque(["/", "/docs", "/favicon.svg", "/robots.txt"]), 0, []
        referrer = {}
        while queue:
            path = queue.popleft()
            if path in seen:
                continue
            seen.add(path)
            status, headers, body = fetch(args.port, path)
            dest = out_path(args.out, path)
            if status in (200, 301, 302, 303, 307, 308):
                os.makedirs(os.path.dirname(dest), exist_ok=True)
            if status in (301, 302, 303, 307, 308):
                target = urlsplit(headers.get("location", "/")).path or "/"
                with open(dest, "w", encoding="utf-8") as f:
                    f.write(redirect_page(base + target))
                queue.append(target)
                continue
            if status == 404 and path in args.expect_404:
                continue
            if status != 200:
                broken.append(f"{path} ({status}, linked from {referrer.get(path, '?')})")
                continue
            if headers.get("content-type", "").startswith("text/html"):
                html = body.decode("utf-8")
                for link in (l for t in TAG.findall(html) for l in CRAWL.findall(t)):
                    if link not in seen:
                        referrer.setdefault(link, path)
                        queue.append(link)
                body = rebase(html, base).encode("utf-8")
                pages += 1
            with open(dest, "wb") as f:
                f.write(body)

        # GitHub Pages serves 404.html for unknown paths
        status, _, body = fetch(args.port, "/this-page-does-not-exist")
        with open(os.path.join(args.out, "404.html"), "w", encoding="utf-8") as f:
            f.write(rebase(body.decode("utf-8"), base))
        open(os.path.join(args.out, ".nojekyll"), "w").close()   # serve files as they are

        print(f"  exported {pages} pages, {len(seen) - pages} other files to {args.out}/"
              + (f" (base {base})" if base else ""))
        for b in broken:
            print(f"  ! broken link: {b}")
        sys.exit(1 if broken else 0)
    finally:
        server.terminate()
        server.wait()


if __name__ == "__main__":
    main()
