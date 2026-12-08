# checks the pure sync functions against a fake github client, run with python3 -I .github/scripts/test_todo_sync.py
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from todo_sync import sync_from_todo, sync_from_issue

calls = []
counter = iter(range(100, 200))
client = {
    'create': lambda t: (calls.append(('create', t)), next(counter))[1],
    'retitle': lambda n, t: calls.append(('retitle', n, t)),
    'set_state': lambda n, s: calls.append(('state', n, s)),
}
before = ['# todo', '', '## open', '', '- [ ] old thing (#5)', '- [ ] removed thing (#6)']
now = ['# todo', '', '## open', '', '- [x] old thing renamed (#5)', '- [ ] brand new', '- [x] done unnumbered', '', 'footer']
issues = {5: {'title': 'old thing', 'state': 'OPEN'}, 6: {'title': 'removed thing', 'state': 'OPEN'},
          7: {'title': 'from phone', 'state': 'OPEN'}, 8: {'title': 'old closed', 'state': 'CLOSED'}}
out = sync_from_todo(now, before, issues, client)
assert calls == [('retitle', 5, 'old thing renamed'), ('state', 5, 'CLOSED'), ('create', 'brand new'), ('state', 6, 'CLOSED')]
assert out[5] == '- [ ] brand new (#100)' and out[7] == '- [ ] from phone (#7)' and out[-1] == 'footer'

lines = ['## open', '', '- [ ] a (#1)', '', 'end']
assert sync_from_issue(lines, 'closed', {'number': 1, 'title': 'a', 'state': 'closed'})[2] == '- [x] a (#1)'
assert sync_from_issue(lines, 'opened', {'number': 2, 'title': 'b', 'state': 'open'})[3] == '- [ ] b (#2)'
assert sync_from_issue(lines, 'deleted', {'number': 1, 'title': 'a', 'state': 'open'}) == ['## open', '', '', 'end']
assert sync_from_issue(lines, 'closed', {'number': 9, 'title': 'z', 'state': 'closed'}) == lines
assert sync_from_issue(lines, 'edited', {'number': 1, 'title': 'a2', 'state': 'open'})[2] == '- [ ] a2 (#1)'
print('ok')
