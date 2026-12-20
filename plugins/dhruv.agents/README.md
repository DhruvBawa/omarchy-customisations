# Separate Codex usage in Agents

I keep my personal and work sessions in `~/.codex` and `~/.codex-work`. I wanted to see how much of each allowance I’d used without switching accounts.

My [updater](bin/omarchy-agent-usage-update) runs a [Python collector](bin/codex-account-usage) for each home. Each gets its own cached totals and panel entry. I leave out pi and OpenCode sessions because I can’t reliably tell which account paid for them.

The collector asks the Codex app server for limits even if the account details request fails. If it can’t get a live reading, it checks that home’s active and archived JSONL files for a snapshot from the last 30 minutes. The panel marks that reading as stale.

## Build and test

I adapted my original clone to Omarchy 4.6.1-1. The [patch](accounts.patch) connects the installed panel to my updater. The build reuses Omarchy’s QML and icons, and the collector calls its native session scanner and RPC helpers.

```sh
./build.sh
python3 test.py -v
```

The build uses Bash, Git, jq and Omarchy’s plugin validator. The tests use temporary homes, synthetic sessions and a fake Codex app server. No sign-in is needed.

## Optional installation

Run `./install.sh` to copy the built plugin into `~/.config/omarchy/plugins/dhruv.agents/`. It stops if the directory already exists. Run `omarchy plugin enable dhruv.agents` to activate it.

This setup assumes one account per home and uses the Codex CLI on your PATH. It replaces the panel’s built-in Codex account handling. Running Omarchy’s stock updater separately can overwrite the personal `codex.json` record until the next panel refresh.
