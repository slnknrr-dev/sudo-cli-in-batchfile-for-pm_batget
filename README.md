# sudo

sudo and su for Windows: run a command as administrator and see its output in the same console.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.0 |
| category | users |
| bin | `su` `sudo` |
| license | MIT |

```bat
sudo net user deploy /add
sudo systemctl restart Spooler
sudo -i
su -c "netsh advfirewall set allprofiles state on"
sudo -u backup robocopy C:\data \nas\backup /MIR
```

A package of [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin), a Unix-like userland for Windows written in batch.

## How it runs

- In an elevated console the command runs at once, in the same window.
- Otherwise Windows asks for consent. When Windows sudo is on in inline mode (`sudo config --enable normal`), `sudo.exe` runs the command here. Else PowerShell starts it elevated in a hidden window; its output and exit code come back when it ends.
- The command line reaches `cmd.exe` exactly as typed: quotes, `&` and `|` inside quotes stay as they are.
- `sudo -i` and `su` open an elevated command prompt; `-u user` and `su user` run as another user through `runas`, in a new window.

| option | meaning |
|---|---|
| `-n`, `--non-interactive` | never ask; fail when the console is not elevated |
| `-i`, `-s`, `--login`, `--shell` | an elevated command prompt |
| `-u user` | run as another user (asks for the password) |
| `--` | end of options |
| `-E`, `-H`, `-k`, `-v`, `-K` | accepted; nothing is cached |

`su [-] [user] [-c command]`: no user, `root` or `Administrator` means administrator.

## Limitations

- Through PowerShell, the command runs with the environment of the elevated account and reads no input; its output arrives when it ends.
- `-u` and `su user` cannot pass output back: `runas` opens a new window.

## Install

```bat
batget install sudo
```

## Status

Works. The test in `test/` runs in CI, which is elevated, against the modular and the built commands.

## License

MIT, see [LICENSE.md](LICENSE.md). По-русски: [README_RU.md](README_RU.md).
