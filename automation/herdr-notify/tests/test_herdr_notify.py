import unittest
import subprocess
from unittest.mock import call, patch
import herdr_notify as h


def agent(state, seq=1):
    return dict(pane_id='w1:p1', workspace_id='w1', tab_id='w1:t1',
                agent='codex', agent_status=state, state_change_seq=seq)


class NotificationsTest(unittest.TestCase):
    def test_completion_settles_once_and_startup_does_not_replay(self):
        tracker = h.Tracker()
        self.assertEqual(tracker.update([agent('done')], 0), [])
        tracker.update([agent('working', 2)], 1)
        self.assertEqual(tracker.update([agent('idle', 3)], 2), [])
        self.assertEqual(len(tracker.update([agent('idle', 3)], 4)), 1)
        self.assertEqual(tracker.update([agent('idle', 3)], 6), [])

    def test_false_idle_then_more_work_cancels_completion(self):
        tracker = h.Tracker()
        tracker.update([agent('working')], 0)
        tracker.update([agent('idle')], 1)
        self.assertEqual(tracker.update([agent('working')], 3), [])
        self.assertEqual(tracker.update([], 5), [])
        self.assertEqual(tracker.update([agent('idle')], 7), [])

    def test_blocked_once(self):
        tracker = h.Tracker()
        tracker.update([agent('working')], 0)
        self.assertEqual(len(tracker.update([agent('blocked')], 1)), 1)
        self.assertEqual(tracker.update([agent('blocked')], 2), [])

    @patch.object(h, 'run')
    def test_notification_escapes_markup_and_keeps_exact_target(self, run):
        h.notify(agent('done'), {'label': '<img src="https://example.invalid/x">'})
        args = run.call_args.args
        self.assertIn('&lt;img', args[7])
        self.assertNotIn('<img', ' '.join(args))
        self.assertEqual(args[-3:], ('w1', 'w1:t1', 'w1:p1'))

    @patch.object(h, 'run')
    def test_invalid_target_never_executes(self, run):
        with self.assertRaises(ValueError):
            h.open_target('w1', 'w2:t1', 'w1:p1')
        run.assert_not_called()


    def test_two_panes_settle_independently(self):
        tracker = h.Tracker()
        second = dict(agent('working'), pane_id='w1:p2')
        tracker.update([agent('working'), second], 0)
        first = agent('idle')
        tracker.update([first, second], 1)
        self.assertEqual(tracker.update([first, second], 2.49), [])
        self.assertEqual(tracker.update([first, second], 2.5), [first])
        self.assertEqual(tracker.update([first, second], 4), [])

    @patch.object(h, 'terminal_window', return_value={'address': '0x123'})
    @patch.object(h, 'run', return_value='[]')
    @patch.object(h, 'api')
    def test_exited_agent_falls_back_to_saved_tab(self, api, run, window):
        api.side_effect = [subprocess.CalledProcessError(1, 'herdr'), None, None]
        h.open_target('w1', 'w1:t1', 'w1:p1')
        self.assertEqual(api.call_args_list, [
            call('agent', 'focus', 'w1:p1'),
            call('workspace', 'focus', 'w1'),
            call('tab', 'focus', 'w1:t1'),
        ])
        run.assert_called_with('hyprctl', 'dispatch', 'hl.dsp.focus({ window = "address:0x123" })')

    @patch.object(h.subprocess, 'Popen')
    @patch.object(h, 'terminal_window', return_value=None)
    @patch.object(h, 'run', return_value='[]')
    @patch.object(h, 'api')
    def test_no_attached_window_opens_kitty(self, api, run, window, launch):
        h.open_target('w1', 'w1:t1', 'w1:p1')
        api.assert_called_once_with('agent', 'focus', 'w1:p1')
        self.assertEqual(launch.call_args.args[0],
                         ['kitty', '--class', 'org.omarchy.herdr', '-e', '/usr/bin/herdr'])


if __name__ == '__main__':
    unittest.main()
