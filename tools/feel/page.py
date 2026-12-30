# feel.html: the game with start.js in front of it, and the pieces of getting ready (which all run in one place) each under its own name
s = open('mirror.html', encoding='utf8').read(); i = s.index('<head>') + 6; a = 'jobs.shift()()'
if s.count(a) != 1: raise SystemExit('the list of what the menu gets ready has moved: tools/feel/page.py')
open('feel.html', 'w', encoding='utf8').write(s[:i] + '<script>' + open('tools/feel/start.js', encoding='utf8').read() + '</script>' + s[i:].replace(a, '__piece(jobs.shift())'))
