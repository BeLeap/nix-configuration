# Ensure `lnd` stops its `fd` producer

- Followed up on the `enhance lnd` change: run `fd` with `exec` inside the coprocess so `$FD_DIRS_PID` identifies the scanner itself, rather than an intermediate Bash process. The latter can exit while leaving the actual `fd` process running.
- Validated `lnd` with mocked `fd`/`fzf` commands: choosing a path created the expected symlink and stopped the producer; canceling stopped the producer without creating a link.
- `bash -n` and ShellCheck passed. Focused `beleap-utils` build passed at `/nix/store/jad9g222n3r3r8yjm3vvii0msxhzl7wm-beleap-utils`. No Darwin switch was run.
