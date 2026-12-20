# common-brain

**One brain for Claude Code and Codex.** Generate images with Codex, write and run code with Claude Code,
and let both of them work from the same memory: the same project notes, the same status, the same handoffs.

```sh
curl -fsSL https://raw.githubusercontent.com/harsh2399123/common-brain/main/install.sh | sh
```

One command. It finds Claude Code and Codex on your machine and hooks both up. Nothing to configure.

---

## Why

Claude Code and Codex are good at different things, and plenty of people use both. But they don't talk to each
other: each one starts every session blind to what the other just did. You end up copying context back and forth.

common-brain gives them a shared memory on your disk:

- **Open either agent in a project and it already knows the project.** The notes, current status and the latest
  handoff load automatically when a session starts.
- **Each one sees what the other just did.** When Codex finishes a turn, Claude's next prompt includes a short,
  redacted line about it, and the other way round.
- **Clean handoffs.** Before stopping, an agent writes a handoff (Changed / Verified / Open / Next step). The next
  agent, whichever one it is, picks it up.

### Example: Codex makes the images, Claude builds the page

```text
you → Codex:        Make three hero images for the shop's landing page, save them in public/hero/.
Codex:              (generates the images, writes a handoff: "3 hero images in public/hero/, warm palette")

you → Claude Code:  Build the landing page with the new hero images.
Claude Code:        (already sees Codex's handoff and the files it saved, builds the page with them)
```

No pasting, no "here's what the other agent did". Same for any split: Claude plans and Codex implements, Codex
writes the tests and Claude fixes what fails, one agent researches while the other builds.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/harsh2399123/common-brain/main/install.sh | sh
```

What it does, so you know before you run it:

1. Downloads one file, `brain.py`, to `~/.local/share/common-brain/` and links the `common-brain` command into `~/.local/bin`.
2. Creates your brain at `~/common-brain` (plain Markdown files, with git history).
3. Adds three hooks (session start, each prompt, end of turn) to `~/.claude/settings.json` and/or
   `~/.codex/hooks.json`, for whichever agents you have. Existing settings are kept and backed up first.

Codex asks you to trust new hooks the first time a session runs them. Approve them once.

Prefer to read it first? Clone the repo and run `sh install.sh --local`.

**Requirements:** macOS or Linux, Python 3.10 or newer (standard library only, nothing to `pip install`), and
Claude Code and/or the Codex CLI with hooks support.

## Use

In each project you work on, once:

```sh
cd ~/projects/shop
common-brain here
```

That's it. Open Claude Code or Codex in that folder and both start with the same context. If you open an agent in a
folder the brain doesn't know, the agent asks you which project it is instead of guessing, and offers to run
`common-brain here` for you.

Write down anything both agents should always know in `~/common-brain/global/preferences.md` (your package manager,
test command, what always needs your confirmation). Project facts go in `~/common-brain/stacks/<name>/overview.md`.

## How it works

The brain is a folder of Markdown files:

```text
~/common-brain/
  INDEX.md                      which folder belongs to which stack (the "path map")
  global/preferences.md         what both agents should always know about how you work
  global/collaboration.md       how the two agents share the machine
  stacks/<id>/overview.md       what the project is, its repos, its services
  stacks/<id>/status.md         where things stand, updated by whichever agent changed something
  stacks/<id>/decisions.md      dated decisions and why
  stacks/<id>/projects/<p>.md   per-repo commands, conventions, pitfalls
  stacks/<id>/handoffs/         handoffs, plus trace-YYYY-MM-DD.md (one redacted line per agent turn)
```

A **stack** is whatever you want the brain to keep notes for: a product, a client, a group of repos. A stack can
hold several folders.

Both agents run the same script from their hooks:

| When | What happens |
|---|---|
| Session starts | The folder is matched against the path map (longest match wins, git worktrees resolve to their main repo). Global notes, the stack's overview and status, the latest handoff and recent activity are added to the session. |
| Each prompt | If the other agent (or another session) wrote to this stack since your last prompt, the changes are added. Moving to another project's folder loads that project. |
| Turn ends | One line goes into today's trace: the first 160 characters of the prompt and the first 260 of the reply, with anything that looks like a secret replaced by `[redacted]`. |

Claude Code gets the context as plain text. Codex gets it as JSON (`hookSpecificOutput.additionalContext`), the
format it expects.

## Commands

| Command | What it does |
|---|---|
| `common-brain setup` | Create the brain and hook up every agent found (the installer runs this) |
| `common-brain here [id]` | Give the current folder its own stack |
| `common-brain add-stack <id> [--path DIR] [--what TEXT]` | Create a stack, optionally mapped to a folder |
| `common-brain map <path> <stack> [--exact]` | Add another folder to a stack (`--exact`: not its subfolders) |
| `common-brain handoff --stack S --agent claude\|codex --task "..." < body.md` | Write a handoff (`--also S2` links it from other stacks) |
| `common-brain recent [stack] [--days N]` | What both agents did lately |
| `common-brain context <stack>` | Print what an agent sees for that stack |
| `common-brain pin <agent> <session> <stack\|none>` | Choose the stack for one session |
| `common-brain doctor` | Check the brain and the hooks |
| `common-brain sync` | Commit, pull and push the brain, if you gave it a git remote |
| `common-brain uninstall-hooks` | Remove the hooks again (settings backed up first) |

## Privacy

- Everything stays on your machine. common-brain sends nothing anywhere: it is one Python file that reads and
  writes Markdown.
- Text from your sessions is redacted before it is written, on a best-effort basis: common API key and token
  formats, JWTs, private keys, passwords inside URLs and `password=...` style values become `[redacted]`.
  Unusual secret formats can slip through, so don't paste secrets into a chat you want remembered, or into the
  brain by hand.
- What the brain injects is framed as notes, not orders: each agent is told the notes were written by you or
  another agent session and don't override what you ask in the chat.
- The injected context stays under 9,000 characters (Claude Code shows only a short preview of hook output
  over 10,000). Longer notes are cut, with a pointer to the full file.
- `common-brain sync` pushes only if you add a git remote yourself. Use a private repo.

## Working in parallel

The brain shares memory, not files. Don't let both agents edit the same files at the same time: split the work
by folder, or give one agent a `git worktree`. The default `global/collaboration.md` tells both agents this.

## Uninstall

```sh
common-brain uninstall-hooks
rm -rf ~/.local/share/common-brain ~/.local/bin/common-brain
# your notes stay in ~/common-brain until you delete that folder too
```

## License

MIT
