# oh-my-mac

Setup and configure a Mac or Linux machine quickly.

```sh
./bootstrap.sh
```

`bootstrap.sh` detects the OS and runs `mac-bootstrap.sh` or `linux-bootstrap.sh`, which install Ansible if needed and then run the matching playbook (`mac-bootstrap.yml` / `linux-bootstrap.yml`). Shared roles (dotfiles, SDKMAN, npm, gems, …) are reused; platform-only roles stay in the platform playbook.
