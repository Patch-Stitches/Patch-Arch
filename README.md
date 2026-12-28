# Patch Arch

Modular Bash script to install multiple packages from different sources.

| PM | Packages |
|---|---|
| Pacman | `base-devel` `git` `curl` `fish` `kitty` `python-pip` `kitty` `neovim` `systemctl-tui` `fluidsynth` |
| Yay | `zen-browser-bin` `linecast` `calinator-bin` `gophertube` `durdraw` |
| PIP | `asciimol` `upiano` |
| Build from source | `ash` |⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
```

                                                                             ⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣠⣤⣄⡀⠀⢠⣴⣶⣶⣦⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
                                                                             ⠀⠀⠀⠀⠀⠀⠀⢠⣾⣿⣿⣿⣿⣿⣶⡹⣿⣿⡿⢛⣡⣤⣤⣄⡀⠀⠀⠀⠀⠀
                                                                             ⠀⠀⠀⠀⠀⠀⢀⣿⣿⣿⣿⣿⣿⣿⣿⣷⠸⢋⣶⣿⣿⣿⣿⣿⣿⣧⡀⠀⠀⠀
                                                                             ⠀⠀⠀⠀⠀⠀⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⢀⣿⣿⣿⣿⣿⣿⣿⣿⣿⡇⠀⠀⠀
                                                                             ⠀⢀⣾⣿⣿⣷⠸⣿⣿⣿⣿⢹⣿⣿⣿⣿⢸⣿⣿⣿⢿⣿⣿⣿⣿⣿⠁⠀⠀⠀
                                                                             ⠀⢸⣿⣿⣿⣿⡆⢿⣿⣿⣿⢸⣿⣿⣿⢇⢸⣿⣿⢃⣾⣿⣿⣿⡿⣃⣀⡀⠀⠀
                                                                             ⠀⠈⣿⣿⣿⣿⣿⣎⢻⣿⣿⡎⢿⣿⣿⣼⡆⣿⡇⢸⣿⣿⠟⣫⣾⣿⣿⣿⡆⠀
                                                                             ⠀⠀⠈⢿⣿⣿⣿⣿⣧⡝⢿⣇⠀⢻⣿⣿⢱⢻⠃⣿⡿⢫⣾⣿⢿⣿⣿⣿⠃⠀
                      ▄▄                                      ▄▄             ⠀⠀⠀⠀⠉⠻⢿⣷⣭⣙⠲⠹⡄⠀⠹⡙⠈⢸⠀⢿⢁⡾⣿⠿⠛⠛⠉⠀⠀⠀
██  ██  ▄▄▄▄ ▄▄▄▄▄    █  █████▄ ▄████▄ ▄█████   ▄█████ ██  ██  █   ▄▄▄  ▄▄ ▄▄ ⠀⠀⠀⠀⠀⠀⠀⠀⠈⠉⠛⡆⡇⠀⠀⠘⣄⡸⠀⡘⠊⡜⠁⠀⠀⠀⠀⠀⠀⠀
██  ██ ███▄▄ ██▄▄     █  ██▄▄█▀ ██▄▄██ ██       ▀▀▀▄▄▄ ██████  █  ██▀██ ▀███▀ ⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠃⢧⠀⠀⠀⠘⡀⠀⠇⠘⠀⠀⠀⠀⠀⠀⠀⠀⠀
▀████▀ ▄▄██▀ ██▄▄▄    █  ██     ██  ██ ▀█████ ▄ █████▀ ██  ██  █  ▀███▀   █   ⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠈⠦⣀⣀⡐⡠⠎⠖⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀
                      ▀▀                                      ▀▀             ⠀⠀⠀⠀⠀⠀    ⠀⠀⠀⠀⠀⠀⠲⠓⠙⠋⠀⠀⠀⠀⠀⠀⠀⠀          
```
```
curl -fsSL 'https://raw.githubusercontent.com/Patch-Stitches/Patch-Arch/main/pac.sh' -o /tmp/pac.sh && chmod +x /tmp/pac.sh && /tmp/pac.sh
```
