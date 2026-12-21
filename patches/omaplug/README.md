# Omaplug update checks

Omaplug used to stop checking a plugin as soon as it found local edits. That meant I couldn’t tell when the plugins I’d customised had new releases.

I added [`UPDATE_LOCAL`](update-local.patch) so the badge still counts these updates and I can read what changed. Omaplug leaves them out of bulk updates and disables the individual update button until I review the checkout.

| When upstream has new commits | What I see |
| --- | --- |
| Clean branch that can fast-forward | Update available |
| Staged, unstaged or untracked changes | Update available, manual review |
| Detached HEAD or diverged history | Update available, manual review |

I explain how I compare the two histories in [CS2103T](../../Lessons/CS2103T.md#checking-for-updates-with-git).

## Build and test

Run `./build.sh` on Omarchy with Git, jq, Node.js, Quickshell and Qt 6’s qmlformat. It fetches the [pinned revision](upstream.json), applies the patch and validates the plugin. For an offline build, run `./build.sh "$HOME/.config/omarchy/plugins/omaplug"` with a local checkout containing that commit.

The tests use temporary Git repositories to check that staged and untracked files survive an update check. They also check the badge count and confirm that every bulk update scope skips `UPDATE_LOCAL`.

## Optional installation

Run `./install.sh` to copy the tested files into a new Omaplug directory. It refuses to overwrite an existing plugin. The copy has no Git metadata, so Omaplug treats itself as a local plugin.
