"""The fingerprint of a landscape's shader, as it stands in mirror.html (with the part all landscapes share)."""
import hashlib, re


def mark(html, name):
    i = html.index('const SFS = {'); m = re.compile(r'\n  %s: `([^`]*)`' % re.escape(name)).search(html, i)
    h = html.index('const SC = `'); return hashlib.sha256((html[h:html.index('`;', h)] + m.group(1)).encode()).hexdigest()[:12]
