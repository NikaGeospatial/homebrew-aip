# aip — switch Claude Code, Codex and Gemini accounts in one command

`aip` (AI profiles) lets you keep several logins of **Claude Code**, **Codex CLI**
and **Gemini CLI** side by side and pick one per command, on your laptop or on
any machine in your [Tailscale](https://tailscale.com) network. No more
`/logout` → `/login`.

```console
$ aip ls
   PROFILE                   ACCOUNT         PLAN
 ● claude@work (default)     me@company.com  Max
 ○ claude@personal           me@gmail.com    Pro
 ● codex@default (default)   me@company.com  business

$ aip claude@personal            # Claude Code, personal subscription
$ aip use codex@personal         # make it the default for `aip codex`
$ aip @mini claude@work          # same thing, on your Mac mini, over SSH
```

aip is free (MIT). It never copies, moves, proxies or rotates tokens: it only
chooses which folder the official CLI reads, and every sign-in is done by the
CLI itself.

- [Install](#install)
- [Five-minute tour](#five-minute-tour)
- [Command reference with examples](#command-reference-with-examples)
- [Use it with T3 Code](#use-it-with-t3-code)
- [Several machines (Tailscale + SSH)](#several-machines-tailscale--ssh)
- [Vertex AI and API-key profiles](#vertex-ai-and-api-key-profiles)
- [Troubleshooting](#troubleshooting)
- [Fair use and security](#fair-use-and-security)

## Install

### Homebrew (macOS and Linux)

```sh
brew tap nikageospatial/aip
brew install aip
```

or in one line: `brew install nikageospatial/aip/aip`.

Recent Homebrew versions refuse formulas from third-party taps until you trust
the tap. If you see `Refusing to load formula ... from untrusted tap`, run this once
and install again:

```sh
brew trust --tap nikageospatial/aip
```

```sh
aip version                      # check it works
brew upgrade aip                 # update later
brew uninstall aip && brew untap nikageospatial/aip   # remove
```

Uninstalling aip never touches your profiles: they live in `~/.aip`, and the
`default` profiles are your normal `~/.claude`, `~/.codex` and `~/.gemini`.

### Without Homebrew

macOS / Linux:

```sh
curl -fsSL https://raw.githubusercontent.com/NikaGeospatial/homebrew-aip/main/install.sh | sh
```

This installs to `~/.local/bin` (set `AIP_INSTALL_DIR` to change it) after
checking the download's SHA-256. Make sure that folder is on your `PATH`.

Windows (PowerShell):

```powershell
irm https://raw.githubusercontent.com/NikaGeospatial/homebrew-aip/main/install.ps1 | iex
```

This installs to `%LOCALAPPDATA%\aip\bin` and adds it to your user `PATH`.

By hand on any platform: download `aip_<os>_<arch>` from the
[latest release](https://github.com/NikaGeospatial/homebrew-aip/releases/latest)
and check it against `checksums.txt`.

aip needs the CLIs you want to switch (`claude`, `codex`, `gemini`) installed
separately, and, for `@host` commands, [Tailscale](https://tailscale.com) and
SSH.

## Five-minute tour

```sh
# 1. Sign in to a second account. This creates the profile and opens the CLI's own sign-in.
aip login claude@personal

# 2. See which account every profile uses.
aip ls

# 3. Run Claude Code as that profile.
aip claude@personal

# 4. Or make it the default for `aip claude`.
aip use claude@personal
aip claude                       # now runs as claude@personal

# 5. How much of each account's limits is left?
aip usage
```

How profiles work:

- A profile is named `<tool>@<name>`, for example `claude@work`, `codex@personal`
  or `gemini@vertex`. Tools: `claude`, `codex`, `gemini`.
- Each profile is one folder at `~/.aip/profiles/<tool>/<name>`, holding that
  account's whole CLI state (login, settings, history). Folders are `0700` and
  never synced between machines.
- The profile called `default` is the tool's own home (`~/.claude`, `~/.codex`,
  `~/.gemini`), so your existing logins keep working untouched. Give it a nicer
  name any time with `aip rename claude@default work`, which moves nothing.
- New profiles link your `CLAUDE.md`, `settings.json`, agents, commands and
  skills (Codex: `config.toml`, `AGENTS.md`, prompts, skills, rules; Gemini:
  `GEMINI.md`, commands, extensions) from the tool's home, so only the login
  differs. Use `--no-share` for a blank profile.
- Running programs keep the account they started with. Switching only affects
  what you start afterwards.

## Command reference with examples

### Run a CLI as a profile

```sh
aip claude                       # Claude Code with its default profile
aip claude@work                  # a specific profile
aip claude@work -p "explain this repo"       # everything after the profile goes to claude
aip codex@personal resume --last
aip codex personal -- --help     # space form; `--` ends aip's own arguments
aip gemini@vertex
```

### Create, sign in, switch

```sh
aip login claude@work            # create the profile if new, then sign in
aip login codex@personal         # on a machine with no browser: aip login codex@personal -- --device-auth
aip login gemini@personal        # pick "Sign in with Google", then /quit
aip login claude@scratch --no-share      # blank profile: share no settings

aip use claude@work              # default for `aip claude`
aip use                          # show the current defaults
```

### List and inspect

```sh
aip ls                           # every profile, its account and plan
aip ls claude                    # one tool
aip ls --json                    # machine-readable
aip ls -u                        # plus remaining usage (same as `aip usage`)
aip path claude@work             # the profile's folder, e.g. for T3 Code
aip doctor                       # checks CLIs, variables that could interfere, SSH, keychain
aip version
```

### Remaining usage

```console
$ aip usage
 ● claude@work (default)  me@company.com · Max
   5-hour           ████████░░░░░░░░░░░░   42%   resets in 3h12m
   Weekly           █░░░░░░░░░░░░░░░░░░░    7%   resets in 4d2h
 ○ claude@personal        me@gmail.com · Pro
   5-hour           ██████████████████░░   91%   resets in 25m
```

```sh
aip usage claude                 # one tool
aip usage codex@personal         # one profile
aip usage --json                 # JSON, same shape as the web API
aip ls -u                        # list + usage together
NO_COLOR=1 aip usage             # or --no-color; piped output is plain text automatically
```

Bars are green under 70%, yellow from 70% and red from 90%. Problems (an expired
login, a locked keychain, a reached limit) appear under their profile instead of
breaking the columns.

What leaves your machine: for **Claude**, aip reads the profile's own OAuth token
at the moment of the request and sends it only to `api.anthropic.com` (the same
call Claude Code's `/usage` makes); it is never stored, logged or printed. For
**Codex**, aip asks the official `codex app-server` and never opens `auth.json`.
**Gemini** usage isn't available yet.

### Rename and remove

```sh
aip rename claude@default work   # give the default profile a name; nothing moves
aip rename claude@second personal    # renames the folder; you stay signed in
aip rm claude@scratch            # sign out and delete (asks first; -y skips the question)
```

### Environment and shims

```sh
eval "$(aip env claude@work)"    # export the profile's variables into this shell
aip env claude@work --shell fish        # or --shell powershell

aip shims install                # ~/.aip/bin/claude@work, codex@personal, ...
aip shims install --floating     # also plain claude/codex/gemini that follow `aip use`
aip shims uninstall
```

Add `~/.aip/bin` to the front of your `PATH`. **Pinned shims** (`claude@work`) are
for anything that only accepts a binary path (IDEs, scripts, T3 Code's Gemini
provider). **Floating shims** make plain `claude` follow `aip use claude@<profile>`;
if the tool's home variable is already set (for example by a T3 Code instance),
the shim leaves it alone.

### Other machines

```sh
aip hosts                        # machines on your tailnet
aip @mini ls                     # run any aip command on another machine
aip @mini login claude@work
aip @mini claude@work            # interactive session over SSH
aip @all ls                      # every profile on every online machine
aip @all usage                   # usage everywhere
aip hosts forget mini            # delete a saved keychain password (see below)
```

See [Several machines](#several-machines-tailscale--ssh) for one-time setup.

### Web dashboard API

```sh
aip serve                        # read-only JSON API on http://127.0.0.1:7477, prints the token
aip serve --allow-origin https://dash.example.com
aip serve --hosts none           # don't let the API reach other machines
```

Requests need `Authorization: Bearer <token>`, kept in `~/.aip/serve-token`
(mode `0600`). It binds to loopback, rejects foreign `Host` headers and only
allows CORS from `localhost`/`127.0.0.1` unless you add `--allow-origin`.

### Other settings

- `AIP_HOME` moves `~/.aip`.
- `AIP_REMOTE_BIN` sets the command name used on remote machines if aip isn't on their `PATH`.
- For named profiles aip drops variables that would silently override the login
  (`ANTHROPIC_API_KEY`, `ANTHROPIC_AUTH_TOKEN`, `CLAUDE_CODE_OAUTH_TOKEN`,
  `CODEX_API_KEY`) and tells you when it does. Put them in the profile's
  `aip.env` if a profile really should use them.

## Use it with T3 Code

[T3 Code](https://github.com/pingdotgg/t3code) can run several instances of each provider, so one
T3 can use all your accounts and you choose the account **per thread** in the model
picker. aip creates and signs in the accounts, and T3 points at their folders.
The terminal and T3 share the same logins.

### Claude Code: one instance per account

1. Create the profiles and sign in (once per account):

   ```sh
   aip login claude@work
   aip login claude@personal
   aip ls claude                 # check each shows the right account
   aip path claude@personal      # prints the folder to paste into T3, e.g. ~/.aip/profiles/claude/personal
   ```

2. In T3 Code open **Settings → Providers**.
3. Keep the built-in **Claude** instance for the account that lives in `~/.claude`
   (aip calls it `claude@default`). Set a **Display name** such as `Work` and pick
   an **Accent colour**. **Leave the CLAUDE_CONFIG_DIR path empty.** Don't type
   `~/.claude` there: T3 then treats it as a different home and may read another
   Keychain login.
4. Choose **Add instance → Claude** for every other account:
   - **Display name:** short and distinct, for example `Personal` (it's what you see in the picker).
   - **CLAUDE_CONFIG_DIR path:** `~/.aip/profiles/claude/personal`. T3 expands `~`,
     so the same text works on every Mac even when the user names differ.
   - **Accent colour:** a different one per account, so the picker is readable at a glance.
5. Turn **Usage access** on for each instance if you want its limits in T3's Usage tab.
6. Check each card says **Authenticated as** with the right email.
7. Start a new thread, choose the instance in the model picker, and run `/usage-limits`
   or `/status` to confirm the account.

Settings changes apply without restarting T3. Instances appear in the picker with
the default first, then the others sorted by display name, so using the same display
names everywhere gives the same order on every machine.

### Codex and Gemini

| Provider | T3 field | Value |
|----------|----------|-------|
| Codex | CODEX_HOME path | output of `aip path codex@personal` |
| Gemini | Command path | `~/.aip/bin/gemini@personal` (run `aip shims install` first) |

### When T3 runs on another machine

T3's server runs on the machine you point it at (for example a Mac mini), so the
profiles must exist **there**. Do the sign-ins from your laptop over SSH, then add
the same instances in that T3:

```sh
aip @mini login claude@work
aip @mini login claude@personal
aip @mini ls claude              # confirm the accounts
```

Use the same profile names and the same `~/.aip/profiles/claude/<name>` paths in both
T3 settings pages, so switching feels the same everywhere. Never copy a profile folder
between machines: sign in again on each one.

### Seeing usage

- T3's **Usage** tab shows the 5-hour and weekly limits of each instance that has
  Usage access on, and `/usage-limits` in a thread lists every account.
- Tokens and cost are merged into one "Claude Code" total, with no per-account split.
- For every account on every machine in one place: `aip @all ls -u`.

### Good to know

- A thread that is already running keeps its account. A new thread on another
  instance uses that account. Moving an existing thread to another account is a
  handoff, not a resume: T3 starts a fresh session and passes the conversation in
  as context, because each account has its own history folder.
- If `CLAUDE_CODE_OAUTH_TOKEN` (or `ANTHROPIC_API_KEY`) is set in the environment
  that starts T3, every instance may silently run on that one account even though
  Settings shows the right email. Check with `env | grep -E 'CLAUDE_CODE_OAUTH_TOKEN|ANTHROPIC_API_KEY'`
  and `aip doctor`.
- Don't point two instances at the same folder.
- Don't copy a profile's files from another machine or folder. A copied account
  record can show one account's usage under another. Always `aip login`.
- Use T3's Settings screen to edit instances. T3 can overwrite hand edits to its settings file.

## Several machines (Tailscale + SSH)

`aip @<host> <command>` runs any aip command on another machine over SSH. Hosts
come from `tailscale status`, so a unique part of the name is enough (`aip @mini`).
`user@host`, IP addresses and `~/.ssh/config` aliases are passed straight to `ssh`.

**One-time setup per machine**

1. Install aip on it (see [Install](#install)).
2. Allow SSH from your laptop:
   - macOS: System Settings → General → Sharing → **Remote Login** on, then `ssh-copy-id <host>` from the laptop.
   - Linux: install an SSH server (for example `sudo apt install openssh-server`), then `ssh-copy-id <host>`.
   - Windows: Settings → Optional features → **OpenSSH Server**, start `sshd`, and add your public key to `C:\Users\<you>\.ssh\authorized_keys`.
   - Or use [Tailscale SSH](https://tailscale.com/kb/1193/tailscale-ssh) and manage access with tailnet ACLs.
3. Run `ssh <host>` once to accept its host key.
4. `aip @<host> login <tool>@<profile>` for each account you want there.

**macOS over SSH.** The remote Mac's login keychain is usually locked in SSH sessions,
and Claude keeps its login there. When you sign in or fetch Claude usage from a
terminal, aip asks for that Mac's keychain password (hidden, Enter to skip) and
unlocks it for that session only. Afterwards aip can offer to save the password in
**your own** Mac's Keychain so it never asks again. Saving is opt-in; weigh it:

- The keychain password is normally that Mac's login password, so only save it if
  you accept this Mac holding it.
- It is kept only in your Mac's login Keychain, and sent only over the SSH
  connection on standard input, never on a command line.
- If the remote password changes, aip deletes the saved copy and asks again.
  `aip hosts forget <host>` removes it at any time.
- `--json` output and `aip serve` never prompt. They only use a saved password.

For unattended use, `claude setup-token` makes a long-lived token you can put in that
profile's `aip.env` as `CLAUDE_CODE_OAUTH_TOKEN`.

Restrict who can reach port 22 with Tailscale ACLs and use key authentication only.

## Vertex AI and API-key profiles

Put variables in the profile's `aip.env`. aip applies them last and they win over your shell:

```sh
aip login gemini@vertex --no-share      # or just create it and quit
cat > "$(aip path gemini@vertex)/aip.env" <<'EOF'
GOOGLE_CLOUD_PROJECT=my-project
GOOGLE_CLOUD_LOCATION=us-central1
GOOGLE_GENAI_USE_VERTEXAI=true
EOF
aip gemini@vertex
```

## Troubleshooting

| Symptom | What to try |
|---|---|
| `aip: command not found` | Homebrew's `bin` isn't on your `PATH`, or (script install) `~/.local/bin` isn't. |
| A profile shows no plan | The CLI didn't record one for that account. The account email still shows. |
| `keychain locked` on a remote Mac | Run the command from a terminal (for example `aip @mini ls -u claude`) and enter that Mac's password when asked. |
| Claude seems signed out over SSH | Same cause: the remote login keychain is locked. `aip @mini doctor` checks it. |
| Usage says the login expired | Run `aip claude@<profile>` once. aip never refreshes tokens itself. |
| T3 shows the wrong account | See [Good to know](#good-to-know). Check the folder path, and that no token variable is set where T3 starts. |
| Anything else | `aip doctor` lists CLIs, interfering variables, SSH and keychain state. |

Report bugs or ask questions in this repository's [issues](https://github.com/NikaGeospatial/homebrew-aip/issues).
Please remove your email addresses from pasted output first.

## Fair use and security

aip is for **your own** accounts, picked by you. Each provider's terms forbid sharing
credentials with other people, and Anthropic's usage policy forbids getting around
usage limits. aip deliberately has no automatic rotation or failover between accounts,
and never should.

aip never copies, moves, proxies or rotates tokens. It runs the official CLI against a
folder you chose. The only network call of its own is the Claude usage request described
above, and the SSH connections you ask for.

## License

MIT, see [LICENSE](LICENSE). aip is made by [Nika Geospatial](https://github.com/NikaGeospatial).
Claude, Codex, Gemini and T3 Code are trademarks of their owners; aip is not affiliated with them.
