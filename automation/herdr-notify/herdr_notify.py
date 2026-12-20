#!/usr/bin/python3
"""Local Herdr completion notifications with exact, persistent click targets."""
import html
import json
import logging
import re
import subprocess
import sys
import time
from pathlib import Path

SCRIPT = str(Path(__file__).resolve())


def run(*args):
    return subprocess.run(args, check=True, capture_output=True, text=True, timeout=8).stdout


def api(*args):
    return json.loads(run('/usr/bin/herdr', *args))['result']


def safe_text(value):
    return html.escape(' '.join(str(value).split())[:180], quote=True)


def notify(agent, workspace, test=False):
    label = safe_text(workspace.get('label') or agent['workspace_id'])
    status = 'Test notification' if test else (
        'Agent needs attention' if agent['agent_status'] == 'blocked' else 'Agent complete')
    run('omarchy', 'notification', 'send', '--app-name', 'Herdr', '-u', 'normal',
        f'{status} — {label}',
        f'{safe_text(agent["agent"])} · Click to open this workspace and agent.',
        '--exec', '/usr/bin/python3', SCRIPT, 'open', agent['workspace_id'],
        agent['tab_id'], agent['pane_id'])


class Tracker:
    def __init__(self):
        self.previous = {}
        self.armed = set()
        self.pending = {}

    def update(self, agents, now):
        current = {a['pane_id']: a for a in agents}
        events = []
        for pane, agent in current.items():
            state = agent['agent_status']
            old = self.previous.get(pane)
            if state == 'working':
                self.armed.add(pane)
                self.pending.pop(pane, None)
            elif state == 'blocked':
                self.pending.pop(pane, None)
                if old and old['agent_status'] != 'blocked':
                    events.append(agent)
            elif state in ('idle', 'done'):
                # A startup baseline must never replay old completions.
                changed_done = old and state == 'done' and (
                    old.get('state_change_seq') != agent.get('state_change_seq'))
                if pane in self.armed or changed_done:
                    self.pending.setdefault(pane, now)
                if pane in self.pending and now - self.pending[pane] >= 1.5:
                    events.append(agent)
                    self.armed.discard(pane)
                    self.pending.pop(pane, None)
            else:
                self.pending.pop(pane, None)
        self.armed.intersection_update(current)
        self.pending = {p: t for p, t in self.pending.items() if p in current}
        self.previous = current
        return events


def terminal_window(clients):
    """Find an attached default-session Herdr client's compositor window."""
    ancestors = set()
    for proc in Path('/proc').glob('[0-9]*'):
        try:
            argv = (proc / 'cmdline').read_bytes().split(b'\0')
            if Path(argv[0].decode()).name != 'herdr':
                continue
            # The helper watches only the default local server.
            if any(a in argv for a in (b'server', b'--session', b'--remote', b'--machine')):
                continue
            pid = int(proc.name)
            for _ in range(20):
                ancestors.add(pid)
                stat = Path(f'/proc/{pid}/stat').read_text().rsplit(')', 1)[1].split()
                pid = int(stat[1])
                if pid <= 1:
                    break
        except (OSError, ValueError, IndexError):
            continue
    candidates = [c for c in clients if c.get('pid') in ancestors and c.get('mapped')]
    return min(candidates, key=lambda c: c.get('focusHistoryID', 9999), default=None)


def open_target(workspace, tab, pane):
    if not (re.fullmatch(r'w[0-9A-Za-z]+', workspace)
            and re.fullmatch(re.escape(workspace) + r':t[0-9A-Za-z]+', tab)
            and re.fullmatch(re.escape(workspace) + r':p[0-9A-Za-z]+', pane)):
        raise ValueError('Invalid Herdr notification target')
    # Resolve the exact target before raising its terminal; no keystrokes are injected.
    try:
        api('agent', 'focus', pane)
    except subprocess.CalledProcessError:
        api('workspace', 'focus', workspace)
        api('tab', 'focus', tab)
    window = terminal_window(json.loads(run('hyprctl', 'clients', '-j')))
    if window:
        address = window['address']
        if not re.fullmatch(r'0x[0-9a-fA-F]+', address):
            raise ValueError('Invalid compositor address')
        run('hyprctl', 'dispatch', f'hl.dsp.focus({{ window = "address:{address}" }})')
    else:
        subprocess.Popen(['kitty', '--class', 'org.omarchy.herdr', '-e', '/usr/bin/herdr'],
                         start_new_session=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def watch():
    tracker = Tracker()
    failed = False
    while True:
        try:
            snapshot = api('api', 'snapshot')['snapshot']
            workspaces = {w['workspace_id']: w for w in snapshot['workspaces']}
            for agent in tracker.update(snapshot['agents'], time.monotonic()):
                notify(agent, workspaces.get(agent['workspace_id'], {}))
            if failed:
                logging.info('Connected to Herdr')
            failed = False
        except (OSError, ValueError, KeyError, subprocess.SubprocessError):
            if not failed:
                logging.exception('Herdr unavailable; retrying')
            failed = True
        time.sleep(2 if failed else 0.75)


if __name__ == '__main__':
    logging.basicConfig(level=logging.INFO)
    if sys.argv[1:] == ['watch']:
        watch()
    elif len(sys.argv) == 5 and sys.argv[1] == 'open':
        try:
            open_target(*sys.argv[2:])
        except (OSError, ValueError, subprocess.SubprocessError):
            logging.exception('Could not open Herdr notification target')
            run('omarchy', 'notification', 'send', '--app-name', 'Herdr',
                'Herdr target unavailable', 'The workspace or tab may have been closed.')
            sys.exit(1)
    else:
        sys.exit('Usage: herdr_notify.py watch | open WORKSPACE TAB PANE')
