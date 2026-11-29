#!/usr/bin/env python3
"""Branch-selection simulation, same approach as step 1 (asm-v1):
strip comments, run a minimal #if/#ifdef/#else/#elif/#endif evaluator with a
fixed macro set, and compare the selected code between backup and patched
files. Unknown macros evaluate to 0 / not-defined on BOTH sides, so the
WIN32 comparison stays exact."""
import re, sys

def strip_comments(text):
    text = re.sub(r'/\*.*?\*/', '', text, flags=re.S)
    text = re.sub(r'//[^\n]*', '', text)
    return text

def eval_expr(expr, macros):
    expr = re.sub(r'defined\s*\(\s*([A-Za-z_]\w*)\s*\)',
                  lambda m: '1' if m.group(1) in macros else '0', expr)
    expr = re.sub(r'defined\s+([A-Za-z_]\w*)',
                  lambda m: '1' if m.group(1) in macros else '0', expr)
    expr = re.sub(r'\b[A-Za-z_]\w*\b', lambda m: str(macros.get(m.group(0), 0)), expr)
    expr = expr.replace('&&', ' and ').replace('||', ' or ')
    expr = re.sub(r'!(?!=)', ' not ', expr)
    try:
        return bool(eval(expr, {'__builtins__': {}}, {}))
    except Exception:
        return False

def select(text, macros):
    out, stack = [], []  # stack entries: [parent_active, branch_taken, active]
    active = True
    for line in text.split('\n'):
        s = line.strip()
        m = re.match(r'#\s*(ifdef|ifndef|if|elif|else|endif)\b\s*(.*)', s)
        if m:
            kind, rest = m.group(1), m.group(2)
            if kind in ('ifdef', 'ifndef', 'if'):
                if kind == 'ifdef': cond = rest.split()[0] in macros
                elif kind == 'ifndef': cond = rest.split()[0] not in macros
                else: cond = eval_expr(rest, macros)
                stack.append([active, cond, active and cond])
                active = stack[-1][2]
            elif kind == 'elif':
                top = stack[-1]
                cond = eval_expr(rest, macros) if not top[1] else False
                top[1] = top[1] or cond
                top[2] = top[0] and top[1] and cond or (top[0] and cond and not stack[-1][1])
                top[2] = top[0] and cond
                active = top[2]
            elif kind == 'else':
                top = stack[-1]
                top[2] = top[0] and not top[1]
                top[1] = True
                active = top[2]
            elif kind == 'endif':
                stack.pop()
                active = stack[-1][2] if stack else True
            continue
        if active:
            out.append(line)
    return '\n'.join(out), len(stack)

def balance(text):
    depth = 0
    for line in text.split('\n'):
        s = line.strip()
        if re.match(r'#\s*(if|ifdef|ifndef)\b', s): depth += 1
        elif re.match(r'#\s*endif\b', s): depth -= 1
        if depth < 0: return -1
    return depth

def norm(text):
    lines = [l.rstrip() for l in strip_comments(text).split('\n')]
    return '\n'.join(l for l in lines if l.strip())

FILES = [
    ('Sources/GameClient/PhongThanClient.cpp',),
    ('Sources/Represent/Represent2/KRepresentShell2.cpp',),
]
ROOT = '/home/hatch/workspace/phong-than-offline/work/PhongThanSource/'
BAK = '/home/hatch/workspace/phong-than-offline/web-port/step2-present/backup/'
ok = True
for (rel,) in FILES:
    orig = open(BAK + rel, 'rb').read().decode('utf-8', 'replace')
    new = open(ROOT + rel, 'rb').read().decode('utf-8', 'replace')
    b = balance(new)
    print(f'{rel}: #if/#endif balance depth = {b}')
    ok &= (b == 0)
    for name, macros in [('WIN32', {'WIN32': 1, '_WIN32': 1}),
                         ('EMSCRIPTEN', {'__EMSCRIPTEN__': 1})]:
        sel_new, unclosed = select(new, macros)
        sel_orig, _ = select(orig, macros)
        if name == 'WIN32':
            same = norm(sel_new) == norm(sel_orig)
            print(f'  [{name}] selected code identical to original: {same}')
            ok &= same
        else:
            print(f'  [{name}] selected {len(sel_new.splitlines())} lines (orig {len(sel_orig.splitlines())})')
print('ALL OK' if ok else 'FAILURES PRESENT')
sys.exit(0 if ok else 1)
