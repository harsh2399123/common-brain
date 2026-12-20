# common-brain

[![tests](https://github.com/harsh2399123/common-brain/actions/workflows/test.yml/badge.svg)](https://github.com/harsh2399123/common-brain/actions/workflows/test.yml)
![python](https://img.shields.io/badge/python-3.10%2B-blue)
![license](https://img.shields.io/badge/license-MIT-green)

**Use Claude for the thinking and the code. Use your ChatGPT Plus plan for the images. Give both one memory.**

common-brain connects [Claude Code](https://docs.anthropic.com/en/docs/claude-code) and the
[OpenAI Codex CLI](https://developers.openai.com/codex) on your machine. Claude can ask Codex to draw an image with
your ChatGPT plan and drop it straight into the project. Both agents read and write the same project notes, status
and handoffs, so whichever one you open next already knows what the other did. Any other LLM can pick the work up
too.

```sh
curl -fsSL https://raw.githubusercontent.com/harsh2399123/common-brain/main/install.sh | sh
```

One command. It finds Claude Code and Codex, hooks both up, and leaves your existing settings alone (backed up
first). No API keys, nothing to configure.

## Quick start

1. Install [Claude Code](https://docs.anthropic.com/en/docs/claude-code) and log in with your Claude account.
2. Install the [Codex CLI](https://developers.openai.com/codex) and log in with your ChatGPT account:
   `npm install -g @openai/codex && codex login`
3. Run the installer above, then `common-brain here` inside your project folder.

Open Claude Code in that folder and ask for what you need, pictures included. Your own logins do all the work:
common-brain never sees or stores a password or API key.

<p align="center"><img src="docs/banner.jpg" alt="Two halves of one brain, orange and teal circuit lines, joined by a seam of light" width="720"></p>
<p align="center"><sub>This banner was drawn by Codex through <code>common-brain image</code>, in 31 seconds.</sub></p>

## What you get

- **Images from your ChatGPT plan, inside Claude Code.** Claude runs
  `common-brain image "hero photo of fresh sourdough on a wooden table" --out public/hero.png` and Codex draws it
  with OpenAI's image model, using your ChatGPT Plus (or higher) subscription. No OpenAI API key and no per-image
  bill: it counts toward your plan's normal Codex usage.
- **One memory for both agents.** Open Claude Code or Codex in a project and it starts with the project's notes,
  current status and latest handoff.
- **Each agent sees what the other just did.** When Codex finishes a turn, Claude's next prompt includes a short,
  redacted line about it, and the other way round.
- **Hand the work to any LLM.** `common-brain brief` prints the whole picture as one text. Paste it into ChatGPT,
  Gemini, a local model or a teammate's chat, and it carries on from where Claude stopped.
- **Clean handoffs.** Before stopping, an agent writes Changed / Verified / Open / Next step. The next agent reads it.
- **Private.** Plain Markdown files in `~/common-brain`. Nothing is sent anywhere.

## Claude writes the code, ChatGPT draws the pictures

```text
you → Claude Code:  Build the landing page for the bakery. Use a hero photo of fresh sourdough.

Claude Code:        $ common-brain image "warm morning light on fresh sourdough loaves, wooden table,
                      shallow depth of field, editorial food photo" --out public/hero.png
                    common-brain: Codex is drawing hero.png (usually 1 to 3 minutes)...
                    /home/you/bakery/public/hero.png
                    (builds the page around public/hero.png)
```

Claude learns about the command at the start of every session, so you just ask for the picture. Reference images
work too: `--ref sketch.png`. The image also gets a line in the brain, so the next session knows it exists.

Prefer to drive Codex yourself? Ask Codex for the images, then open Claude Code: it already sees Codex's handoff and
the files it saved. The same goes for any split, such as Claude planning while Codex implements, or Codex writing
the tests while Claude fixes what fails.

## Carry the work to any LLM

```sh
cd ~/projects/bakery
common-brain brief | pbcopy          # macOS; on Linux: | xclip -selection clipboard
```

Paste it into any chat. It holds the project overview, where things stand, the latest handoff and what both agents
did recently, so a model that has never seen the project can continue it. `common-brain brief <stack>` works from
any folder.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/harsh2399123/common-brain/main/install.sh | sh
```

What it does, so you know before you run it:

1. Downloads one file, `brain.py`, to `~/.local/share/common-brain/` and links the `common-brain` command into
   `~/.local/bin`.
2. Creates your brain at `~/common-brain` (plain Markdown files, with git history).
3. Adds three hooks (session start, each prompt, end of turn) to `~/.claude/settings.json` and/or
   `~/.codex/hooks.json`, for whichever agents you have. Existing settings are kept and backed up first.

Codex asks you to trust new hooks the first time a session runs them. Approve them once.

Prefer to read it first? Clone the repo and run `sh install.sh --local`.

**Requirements:** macOS or Linux, Python 3.10 or newer (standard library only, nothing to `pip install`), and
Claude Code and/or the Codex CLI. For images: the Codex CLI signed in with a ChatGPT plan that includes Codex
(`npm install -g @openai/codex && codex login`).

## Use

In each project you work on, once:

```sh
cd ~/projects/bakery
common-brain here
```

That's it. Open Claude Code or Codex in that folder and both start with the same context. If you open an agent in a
folder the brain doesn't know, it asks you which project it is instead of guessing, and offers to run
`common-brain here` for you.

Write down anything every agent should always know in `~/common-brain/global/preferences.md` (your package
manager, test command, what always needs your confirmation). Project facts go in
`~/common-brain/stacks/<name>/overview.md`.

## How it works

The brain is a folder of Markdown files:

```text
~/common-brain/
  INDEX.md                      which folder belongs to which stack (the "path map")
  global/preferences.md         what every agent should always know about how you work
  global/collaboration.md       how the agents share the machine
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
| Each prompt | If another agent or session wrote to this stack since your last prompt, the changes are added. Moving to another project's folder loads that project. |
| Turn ends | One line goes into today's trace: the first 160 characters of the prompt and the first 260 of the reply, with anything that looks like a secret replaced by `[redacted]`. |

Claude Code gets the context as plain text. Codex gets it as JSON (`hookSpecificOutput.additionalContext`), the
format it expects. `common-brain image` runs `codex exec` with Codex's built-in image tool, in its workspace-write
sandbox, pointed at the output folder.

## Commands

| Command | What it does |
|---|---|
| `common-brain setup` | Create the brain and hook up every agent found (the installer runs this) |
| `common-brain here [id]` | Give the current folder its own stack |
| `common-brain image "brief" [--out FILE] [--ref IMG]` | Have Codex draw it with your ChatGPT plan and save it here |
| `common-brain brief [stack\|path]` | The whole picture as one text, for any other LLM or chat |
| `common-brain add-stack <id> [--path DIR] [--what TEXT]` | Create a stack, optionally mapped to a folder |
| `common-brain map <path> <stack> [--exact]` | Add another folder to a stack (`--exact`: not its subfolders) |
| `common-brain handoff --stack S --agent claude\|codex --task "..." < body.md` | Write a handoff (`--also S2` links it from other stacks) |
| `common-brain recent [stack] [--days N]` | What the agents did lately |
| `common-brain context <stack>` | Print what an agent sees for that stack |
| `common-brain pin <agent> <session> <stack\|none>` | Choose the stack for one session |
| `common-brain doctor` | Check the brain and the hooks |
| `common-brain sync` | Commit, pull and push the brain, if you gave it a git remote |
| `common-brain uninstall-hooks` | Remove the hooks again (settings backed up first) |

## Privacy

- Everything stays on your machine. common-brain is one Python file that reads and writes Markdown; it sends
  nothing anywhere. (`common-brain image` calls your own Codex CLI, which talks to OpenAI as it always does.)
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

The brain shares memory, not files. Don't let two agents edit the same files at the same time: split the work by
folder, or give one agent a `git worktree`. The default `global/collaboration.md` tells every agent this.

## FAQ

**Do I need an OpenAI API key for images?** No. Images come from the Codex CLI signed in with your ChatGPT account
(Plus or higher). They count toward your plan's Codex usage limits, not an API bill.

**Does it work with only Claude Code, or only Codex?** Yes. Memory, status and handoffs work across your sessions of
one agent too. Images need Codex installed.

**How is this different from CLAUDE.md or AGENTS.md?** Those are fixed instructions inside one repo. common-brain
adds what changes: where the work stands, the latest handoff and what the other agent just did, across all your
repos, for both agents.

**Windows?** macOS and Linux are tested. WSL may work but is untested so far.

**Does it slow my agent down?** The hooks are plain Python reading a few small files, typically well under a second.

## Contributing

Issues and pull requests are welcome. Run the tests with `python3 -m unittest discover -s tests -v`; they use only
the standard library and a throwaway home folder. If common-brain saves you copying context between agents, a star
helps other people find it.

## Uninstall

```sh
common-brain uninstall-hooks
rm -rf ~/.local/share/common-brain ~/.local/bin/common-brain
# your notes stay in ~/common-brain until you delete that folder too
```

## License

MIT
