#!/usr/bin/env python3
"""Rewrite C++23 container *_range calls (missing from GCC 14 libstdc++) into
iterator-pair equivalents.  Usage: gcc14compat.py <srcdir>  (edits in place)"""
import re, sys, pathlib

def match_paren(s, i):  # s[i] == '('
    depth = 0
    for j in range(i, len(s)):
        if s[j] == '(': depth += 1
        elif s[j] == ')':
            depth -= 1
            if depth == 0: return j
    raise ValueError("unbalanced")

def split_top_comma(a):
    depth = 0
    for k, c in enumerate(a):
        if c in '([{<': depth += 1
        elif c in ')]}>': depth -= 1
        elif c == ',' and depth == 0: return a[:k], a[k+1:]
    return None

pat = re.compile(r'([A-Za-z_][\w\.\->\[\]]*)\.(append_range|insert_range)\(')
def fix(text):
    out, pos, n = [], 0, 0
    for m in pat.finditer(text):
        if m.start() < pos: continue
        obj, fn = m.group(1), m.group(2)
        o = m.end() - 1; c = match_paren(text, o)
        if text[c+1:c+2] != ';': continue
        args = text[o+1:c]
        if fn == 'append_range':
            rep = f'{{ auto&& _fv_r = ({args}); {obj}.insert({obj}.end(), std::ranges::begin(_fv_r), std::ranges::end(_fv_r)); }}'
        else:
            pos_arg, rng = split_top_comma(args)
            rep = f'{{ auto&& _fv_r = ({rng.strip()}); {obj}.insert({pos_arg.strip()}, std::ranges::begin(_fv_r), std::ranges::end(_fv_r)); }}'
        out.append(text[pos:m.start()]); out.append(rep); pos = c + 2; n += 1
    out.append(text[pos:]); return ''.join(out), n

total = 0
for p in pathlib.Path(sys.argv[1]).rglob('*'):
    if p.suffix in ('.cpp', '.hpp', '.h') and 'test' not in p.parts:
        t = p.read_text(errors='surrogateescape'); new, n = fix(t)
        if n:
            if '#include <ranges>' not in new: new = '#include <ranges>\n' + new
            p.write_text(new, errors='surrogateescape'); total += n; print(f'  {n:3} {p}')
print('rewrote', total)
