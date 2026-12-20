import importlib.machinery
import importlib.util
from pathlib import Path
import unittest

loader = importlib.machinery.SourceFileLoader('contact', str(Path(__file__).parents[1] / 'touchpad-contact'))
spec = importlib.util.spec_from_loader(loader.name, loader)
contact = importlib.util.module_from_spec(spec)
loader.exec_module(contact)


class ContactTests(unittest.TestCase):
    def test_repositioning_emits_one_release_per_lift(self):
        state = contact.ContactFrames(True)
        for _ in range(3):
            self.assertIsNone(state.feed(1, 330, 0))
            self.assertEqual(state.feed(0, 0, 0), 'up')
            self.assertIsNone(state.feed(0, 0, 0))
            self.assertIsNone(state.feed(1, 330, 1))
            self.assertEqual(state.feed(0, 0, 0), 'down')

    def test_motion_and_click_release_do_not_report_finger_lift(self):
        state = contact.ContactFrames(True)
        for kind, code, value in [(3, 53, 100), (3, 54, 200), (1, 272, 0), (1, 273, 0), (0, 0, 0)]:
            self.assertIsNone(state.feed(kind, code, value))
        self.assertTrue(state.down)

    def test_multiple_fingers_do_not_drop_until_last_contact_leaves(self):
        state = contact.ContactFrames(True)
        for kind, code, value in [(3, 47, 1), (3, 57, -1), (1, 333, 0), (1, 330, 1), (0, 0, 0)]:
            self.assertIsNone(state.feed(kind, code, value))
        state.feed(1, 330, 0)
        self.assertEqual(state.feed(0, 0, 0), 'up')

    def test_lost_events_resync_without_inventing_a_drop(self):
        state = contact.ContactFrames(True)
        state.feed(0, 3, 0)
        state.feed(1, 330, 0)
        self.assertIsNone(state.feed(0, 0, 0, lambda: False))
        self.assertFalse(state.down)

    def test_starting_without_contact_does_not_drop(self):
        self.assertIsNone(contact.ContactFrames(False).feed(0, 0, 0))


if __name__ == '__main__':
    unittest.main()
