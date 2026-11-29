#!/usr/bin/env python3
"""Content checks on the __EMSCRIPTEN__ branch selection (self-contained
copy of the evaluator from branch_sim.py, which exits on import)."""
import re, sys

def strip_comments(text):
    text = re.sub(r'/\*.*?\*/', '', text, flags=re.S)
    return re.sub(r'//[^\n]*', '', text)

def eval_expr(expr, macros):
    expr = re.sub(r'defined\s*\(\s*([A-Za-z_]\w*)\s*\)',
                  lambda m: '1' if m.group(1) in macros else '0', expr)
    expr = re.sub(r'defined\s+([A-Za-z_]\w*)',
                  lambda m: '1' if m.group(1) in macros else '0', expr)
    expr = re.sub(r'\b[A-Za-z_]\w*\b', lambda m: str(macros.get(m.group(0), 0)), expr)
    expr = expr.replace('&&', ' and ').replace('||', ' or ')
    expr = re.sub(r'!(?!=)', ' not ', expr)
    try: return bool(eval(expr, {'__builtins__': {}}, {}))
    except Exception: return False

def select(text, macros):
    out, stack, active = [], [], True
    for line in text.split('\n'):
        s = line.strip()
        m = re.match(r'#\s*(ifdef|ifndef|if|elif|else|endif)\b\s*(.*)', s)
        if m:
            kind, rest = m.group(1), m.group(2)
            if kind in ('ifdef', 'ifndef', 'if'):
                if kind == 'ifdef': cond = rest.split()[0] in macros
                elif kind == 'ifndef': cond = rest.split()[0] not in macros
                else: cond = eval_expr(rest, macros)
                stack.append([active, cond, active and cond]); active = stack[-1][2]
            elif kind == 'elif':
                top = stack[-1]; cond = eval_expr(rest, macros) and not top[1]
                top[1] = top[1] or cond; top[2] = top[0] and cond; active = top[2]
            elif kind == 'else':
                top = stack[-1]; top[2] = top[0] and not top[1]; top[1] = True; active = top[2]
            elif kind == 'endif':
                stack.pop(); active = stack[-1][2] if stack else True
            continue
        if active: out.append(line)
    return '\n'.join(out)

def func(text, sig):
    text = strip_line_comments(text)
    i = text.find(sig); assert i >= 0, sig
    j = text.find('{', i); depth, k = 0, j
    while True:
        if text[k] == '{': depth += 1
        elif text[k] == '}':
            depth -= 1
            if depth == 0: return text[i:k+1]
        k += 1

ROOT = '/home/hatch/workspace/phong-than-offline/work/PhongThanSource/'
def sel(rel):
    t = open(ROOT + rel, 'rb').read().decode('utf-8', 'replace')
    # NOTE: no block-comment stripping for these files: KRepresentShell2.cpp
    # contains a banner '/****to be modify****' whose closing '*/' a naive
    # regex only finds ~1000 lines later, eating live code. We therefore
    # check for call tokens (e.g. 'm_Canvas.UpdateScreen()') that comments
    # in the shimmed functions do not contain, and strip only // comments
    # inside func() below.
    return select(t, {'__EMSCRIPTEN__': 1})

def strip_line_comments(text):
    return re.sub(r'//[^\n]*', '', text)

ok = True
def check(name, val):
    global ok
    print(('PASS' if val else 'FAIL'), name); ok &= bool(val)

c = sel('Sources/GameClient/PhongThanClient.cpp')
check('client: main() present', 'int main(int argc, char* argv[])' in c)
check('client: emscripten_set_main_loop(PtWebMainLoopTick, 0, 1)',
      'emscripten_set_main_loop(PtWebMainLoopTick, 0, 1)' in c)
check('client: MyApp.GameInit() called', 'MyApp.GameInit()' in c)
check('client: tick calls GameLoop + GameExit on FALSE',
      'MyApp.GameLoop()' in c and 'MyApp.GameExit()' in c and 'emscripten_cancel_main_loop()' in c)
check('client: WinMain gone', 'WinMain' not in c)
cc = strip_line_comments(c)  # the web block explains the Win32 path in // comments; check call tokens only
check('client: AllocConsole/FreeConsole calls gone', 'AllocConsole();' not in cc and 'FreeConsole();' not in cc)
check('client: KWin32App::Init not called (no window creation)', 'MyApp.Init(hInstance)' not in cc and 'MyApp.Run()' not in cc)

r = sel('Sources/Represent/Represent2/KRepresentShell2.cpp')
f = func(r, 'void KRepresentShell2::RepresentEnd()')
check('RepresentEnd: no UpdateScreen call', 'm_Canvas.UpdateScreen()' not in f)
check('RepresentEnd: no m_DirectDraw', 'm_DirectDraw' not in f)
check('RepresentEnd: LockCanvas/PtWebPresent/UnlockCanvas',
      'm_Canvas.LockCanvas(nPitch)' in f and 'PtWebPresent(pBuffer' in f and 'm_Canvas.UnlockCanvas()' in f)
check('RepresentEnd: format from canvas mask', '(m_Canvas.m_nMask16 == RGB_565) ? 565 : 555' in f)
f = func(r, 'bool KRepresentShell2::Create(')
check('Create(web): no m_DirectDraw / no Gdiplus call', 'm_DirectDraw.' not in f and 'InitGdiplus()' not in f)
check('Create(web): canvas init + RIO format from canvas mask',
      'm_Canvas.Init(nWidth, nHeight)' in f and 'RIO_Set16BitImageFormat(m_Canvas.m_nMask16 == RGB_565)' in f)
f = func(r, 'bool KRepresentShell2::Reset(')
check('Reset(web): no m_DirectDraw / no Gdiplus call', 'm_DirectDraw.' not in f and 'ShutdownGdiplus()' not in f)
check('Reset(web): canvas-only re-init', 'return m_Canvas.Init(nWidth, nHeight);' in f)
f = func(r, 'KRepresentShell2::~KRepresentShell2()')
check('dtor(web): no m_DirectDraw.Exit', 'm_DirectDraw.Exit' not in f)
f = func(r, 'void PtWebPresent(')
check('PtWebPresent forwards to ptw_js_present',
      'ptw_js_present(buffer, width, height, pitchBytes, format565or555);' in f)
print('\nremaining m_DirectDraw uses in web selection (expected: format queries + device-surface paths, documented in REPORT):')
for m in re.finditer(r'.*m_DirectDraw\.\w+.*', r):
    print('  ', m.group(0).strip()[:110])
print('\nALL OK' if ok else '\nFAILURES PRESENT')
sys.exit(0 if ok else 1)
