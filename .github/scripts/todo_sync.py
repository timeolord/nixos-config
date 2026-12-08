#!/usr/bin/env python3
# two way sync between TODO.md and github issues, run by .github/workflows/todo-sync.yml
# push mode: TODO.md wins, issue mode: the issue in the event wins
# prints a one sentence commit message when TODO.md changed
import json
import os
import re
import subprocess
import sys

TODO_PATH = 'TODO.md'
TASK = re.compile(r'^- \[( |x)\] (.*?)(?: \(#(\d+)\))?$')


def parse_task(line):
    match = TASK.match(line)
    return match and {'done': match[1] == 'x', 'title': match[2], 'number': int(match[3]) if match[3] else None}


def render_task(task):
    return f"- [{'x' if task['done'] else ' '}] {task['title']}" + (f" (#{task['number']})" if task['number'] else '')


def numbers_of(lines):
    return {task['number'] for task in map(parse_task, lines) if task and task['number']}


def find_task(lines, number):
    return next((i for i, line in enumerate(lines) if (task := parse_task(line)) and task['number'] == number), None)


def insert_task(lines, task):
    # new tasks go right after the last task line, or at the end
    last = max((i for i, line in enumerate(lines) if parse_task(line)), default=len(lines) - 1)
    return lines[:last + 1] + [render_task(task)] + lines[last + 1:]


def sync_from_todo(lines, before_lines, issues, client):
    # issues maps number to {'title', 'state'}, client holds create, retitle and set_state
    def sync_line(line):
        task = parse_task(line)
        if not task or (task['number'] is None and task['done']):
            return line
        if task['number'] is None:
            return render_task({**task, 'number': client['create'](task['title'])})
        issue = issues.get(task['number'])
        if issue:
            if issue['title'] != task['title']:
                client['retitle'](task['number'], task['title'])
            wanted = 'CLOSED' if task['done'] else 'OPEN'
            if issue['state'] != wanted:
                client['set_state'](task['number'], wanted)
        return line

    synced = list(map(sync_line, lines))
    listed, was_listed = numbers_of(synced), numbers_of(before_lines)
    for number in sorted(was_listed - listed):
        if issues.get(number, {}).get('state') == 'OPEN':
            client['set_state'](number, 'CLOSED')
    # open issues that were never in TODO.md get imported instead of closed
    unseen = [n for n, issue in sorted(issues.items()) if issue['state'] == 'OPEN' and n not in listed | was_listed]
    for number in unseen:
        synced = insert_task(synced, {'done': False, 'title': issues[number]['title'], 'number': number})
    return synced


def sync_from_issue(lines, action, issue):
    index = find_task(lines, issue['number'])
    if action == 'deleted':
        return lines if index is None else lines[:index] + lines[index + 1:]
    task = {'done': issue['state'] == 'closed', 'title': issue['title'], 'number': issue['number']}
    if index is not None:
        return lines[:index] + [render_task(task)] + lines[index + 1:]
    return lines if task['done'] else insert_task(lines, task)


def gh(*args):
    return subprocess.run(['gh', *args], check=True, capture_output=True, text=True).stdout.strip()


GH_CLIENT = {
    'create': lambda title: int(gh('issue', 'create', '--title', title, '--body', 'tracked in TODO.md').rsplit('/', 1)[1]),
    'retitle': lambda number, title: gh('issue', 'edit', str(number), '--title', title),
    'set_state': lambda number, state: gh('issue', 'close' if state == 'CLOSED' else 'reopen', str(number)),
}


def fetch_issues():
    listed = json.loads(gh('issue', 'list', '--state', 'all', '--limit', '1000', '--json', 'number,title,state'))
    return {issue['number']: {'title': issue['title'], 'state': issue['state']} for issue in listed}


def text_at(revision):
    if not revision or set(revision) == {'0'}:
        return ''
    shown = subprocess.run(['git', 'show', f'{revision}:{TODO_PATH}'], capture_output=True, text=True)
    return shown.stdout if shown.returncode == 0 else ''


def main(mode):
    with open(TODO_PATH, encoding='utf-8') as todo:
        lines = todo.read().splitlines()
    if mode == 'issues':
        with open(os.environ['GITHUB_EVENT_PATH'], encoding='utf-8') as event_file:
            event = json.load(event_file)
        issue = event['issue']
        synced = sync_from_issue(lines, event['action'], issue)
        message = f"sync TODO.md with issue #{issue['number']}"
    else:
        synced = sync_from_todo(lines, text_at(os.environ.get('BEFORE')).splitlines(), fetch_issues(), GH_CLIENT)
        message = 'link TODO.md tasks to their issues'
    if synced != lines:
        with open(TODO_PATH, 'w', encoding='utf-8') as todo:
            todo.write('\n'.join(synced) + '\n')
        print(message)


if __name__ == '__main__':
    main(sys.argv[1])
