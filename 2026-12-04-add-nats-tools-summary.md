# Add nats and nats-server asdf tools: work summary

Written at delivery from the working session's conversation, the branch's commits and diff, and the independent review's output; no plan was written before the work.

## Goal

The developer asked for asdf support for `nats-server` and the `nats` CLI, so both can be installed and pinned through this mono-plugin like the other tools.

## What was done

Two tool definitions, each following the repo's per-tool template:

- `lib/tools/nats-server.bash` installs from `nats-io/nats-server`. Assets are `nats-server-v<ver>-<os>-<arch>.tar.gz`, with the binary inside a `nats-server-v<ver>-<os>-<arch>/` directory.
- `lib/tools/nats.bash` installs the CLI from `nats-io/natscli`. Its assets leave the `v` out of the version (`nats-<ver>-<os>-<arch>.zip`), with the binary inside a directory of the same name.

Both tools are registered in `install-all.sh`, `test-all.sh` (`--version`), and the README's tool table and `plugin add` examples. `CLAUDE.md` now explains how to test an unpushed branch with real asdf.

## Verification

- `shellcheck` over all scripts: clean.
- Ran the `bin/` dispatchers directly from copies of the plugin named after each tool. The newest (nats 0.5.2, nats-server 2.15.3) and oldest listed (nats 0.0.27, nats-server 2.11.10) versions installed and ran `--version`.
- `test-all.sh` under real asdf, with a throwaway `ASDF_DATA_DIR` and both plugins added from the local checkout: 2 passed, 0 failed. The other tools were skipped because they weren't added.
- Independent review by Gemini (gemini-4-hydrogen) through Open Code Review: no findings. README.md wasn't reviewed because OCR skips Markdown.

## Decisions

- **Two separate tools, `nats` and `nats-server`, rather than one plugin installing both.** They come from different repositories with independent version numbers. The agent decided, following the repo's one-tool-per-upstream layout.
- **Release candidates are excluded from the version list.** The agent decided, matching the other tools' `x.y.z`-only filter, so `asdf install nats-server latest` never picks an RC.
- **Kept each tool file self-contained rather than sharing the `<os>-<arch>` mapping.** The agent decided, following the existing template, where each tool owns its platform mapping.

## Learnings

- nats-server publishes many release candidates, and the shared `list_github_versions` helper only reads GitHub's first 100 releases, so nats-server's list only reaches back to 2.11.10. Every tool here shares this limit; it was left alone.
- `install-all.sh` adds plugins from the published GitHub URL, so it can't test an unpushed branch. `asdf plugin add <name> <local checkout path>` with a temporary `ASDF_DATA_DIR` tests the branch without touching the real asdf setup, because `git clone` of a local path checks out its current branch.
