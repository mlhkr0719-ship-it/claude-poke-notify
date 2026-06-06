import json, sys, re, os

try:
    data = json.load(sys.stdin)
except:
    print('no'); sys.exit()

tool = data.get('tool_name', '')
inp  = data.get('tool_input', {})
mode = data.get('permission_mode', 'default')

# bypassPermissions → 承認不要
if mode == 'bypassPermissions':
    print('no'); sys.exit()

# 承認ダイアログが出るのは Bash のみ
# Read/Edit/Write/Grep/WebFetch/Agent 等は承認ダイアログが出ない
if tool != 'Bash':
    print('no'); sys.exit()

# settings.local.json の allow リストを読む
try:
    with open(os.path.expanduser('~/.claude/settings.local.json')) as f:
        allow_list = json.load(f).get('permissions', {}).get('allow', [])
except:
    allow_list = []

def matches(pattern, tool, inp):
    if '(' not in pattern:
        return pattern == tool
    pname, parg = pattern.split('(', 1)
    parg = parg.rstrip(')')
    if pname != tool:
        return False
    cmd = inp.get('command', '')
    if parg == '*': return True
    if '*' in parg:
        return bool(re.search(re.escape(parg).replace(r'\*', '.*'), cmd))
    return cmd == parg or cmd.startswith(parg)

if any(matches(p, tool, inp) for p in allow_list):
    print('no')
else:
    print('yes')
