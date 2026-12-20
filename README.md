# Codex in Container

Run [OpenAI Codex CLI](https://github.com/openai/codex) in a Linux container on macOS with Apple's [container](https://github.com/apple/container) CLI. Adapted from [claude-code-container](https://github.com/AdamBien/claude-code-container), the image includes Amazon Corretto 25, Maven and Git.

## Setup

Install Apple's `container` CLI. From this checkout, start the service, build the image and link `c2` into a directory on your `PATH`.

```sh
container system start
container build -t codex-container .
ln -s "$PWD/c2" /usr/local/bin/c2
```

## Sign in with ChatGPT

Enable [device code login](https://developers.openai.com/codex/auth/#login-on-headless-devices) in your ChatGPT security settings or workspace permissions. Run the following command, open the displayed URL in your Mac's browser and enter the one-time code.

```sh
c2 login --device-auth
```

Check the saved login with `c2 login status`. Run `c2 logout` to remove it.

## Run

Start `c2` from a project directory. It mounts the current directory read-write at the same path, forwards arguments to Codex and removes the container on exit. Codex runs with `--dangerously-bypass-approvals-and-sandbox`, so it executes commands without asking and the container is the only sandbox.

```sh
c2
c2 "Review the changes in this branch"
c2 resume --last
c2 exec "Summarize this project"
```

The launcher creates `~/.c2` for credentials, configuration and session history. Keep it private. The container shares the host's `~/.agents/skills` and `~/.codex/skills` directories read-only when present.

## Additional directory

Set `C2_DIR` to mount one more directory read-only at its absolute host path.

```sh
C2_DIR=../shared c2
```

## Parallel instances

Run `c2` in multiple terminals to share the same login and history. Use separate checkouts to avoid editing the same files. Each instance requests 8 CPUs and 32 GB of memory. Adjust `-c` and `-m` in [c2](c2) for your Mac.

## Update Codex

If an older image reports `this CLI has no complete local package`, rebuild it with `container build -t codex-container .` to install the full package required by the background server. Until you rebuild, use `c2 --no-daemon` or `c2 --no-daemon resume --last`.

Codex is installed into the image at build time. A plain `container build` reuses the cached install layer. Pass a new `CODEX_CACHEBUST` value to install the newest release while keeping the cached Corretto and Maven layer.

```sh
container build --build-arg CODEX_CACHEBUST=$(date +%s) -t codex-container .
```

`CODEX_VERSION` defaults to `latest`. To pin the CLI version, choose a [Codex release](https://github.com/openai/codex/releases) that includes the `codex-package` archive for your Linux architecture.

```sh
container build --build-arg CODEX_VERSION=0.179.0 -t codex-container .
```

---

Skills for AI-assisted development: [airails.dev](https://airails.dev). See you at the [airhacks.live](https://airhacks.live) and [airhacks.university](https://airhacks.university) workshops.
