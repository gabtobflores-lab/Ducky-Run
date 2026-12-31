# feel.html: the game with start.js in front of it, and the pieces of getting ready (which all run in one place) each under its own name
s = open('mirror.html', encoding='utf8').read(); i = s.index('<head>') + 6; b = s[i:]
for a, z in (('(FIRST.length ? FIRST : jobs).shift()()', '__piece((FIRST.length ? FIRST : jobs).shift())'), ('FIRST.shift()()', '__piece(FIRST.shift())')):
    if b.count(a) != 1: raise SystemExit('the list of what the game gets ready has moved: tools/feel/page.py')
    b = b.replace(a, z)
open('feel.html', 'w', encoding='utf8').write(s[:i] + '<script>' + open('tools/feel/start.js', encoding='utf8').read() + '</script>' + b)
