# SSH-Safety

[Русский](README.ru.md)

This project demonstrates SSH hardening for an Ubuntu/Debian server:
Ed25519 key creation on Linux or Windows and installation of the public key
using Linux commands on the server.

## Create a key on Linux

Run this on a Linux workstation or laptop:

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
ssh-keygen -t ed25519 -a 100 -f ~/.ssh/id_ed25519
```

Set a passphrase to protect the private key. A passphrase is not a password
for SSH login; it protects the private key locally.

```bash
ls -l ~/.ssh/id_ed25519 ~/.ssh/id_ed25519.pub
ssh-keygen -lf ~/.ssh/id_ed25519.pub -E sha256
```

- `~/.ssh/id_ed25519` — private key, keep local;
- `~/.ssh/id_ed25519.pub` — public key, safe to copy to the server.

## Create a key on Windows

Open an ordinary PowerShell session. Windows 10/11 normally includes the
OpenSSH client.

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.ssh" | Out-Null
ssh-keygen.exe -t ed25519 -a 100 -f "$env:USERPROFILE\.ssh\id_ed25519"
ssh-keygen.exe -lf "$env:USERPROFILE\.ssh\id_ed25519.pub" -E sha256
Get-Content "$env:USERPROFILE\.ssh\id_ed25519.pub"
```

The private key is stored at
`C:\Users\<username>\.ssh\id_ed25519`.
The public key is displayed by `Get-Content`.

If `ssh-keygen.exe` is unavailable:

```powershell
Add-WindowsCapability -Online -Name OpenSSH.Client~~~~0.0.1.0
```

## Prepare an Ubuntu/Debian server

Keep a backup SSH session open and run:

```bash
sudo apt update
sudo apt upgrade -y
sudo apt install -y openssh-server
sudo systemctl enable --now ssh
sudo cp -a /etc/ssh/sshd_config /etc/ssh/sshd_config.bak
sudo sshd -t
```

Do not disable password authentication until key login has been tested.

## Install the key from Linux

From a Linux workstation:

```bash
ssh-copy-id -i ~/.ssh/id_ed25519.pub <user>@<server>
```

Manual alternative:

```bash
cat ~/.ssh/id_ed25519.pub | ssh <user>@<server> \
  'mkdir -p ~/.ssh && chmod 700 ~/.ssh &&
   cat >> ~/.ssh/authorized_keys &&
   chmod 600 ~/.ssh/authorized_keys'
```

## Install the key from Windows

From PowerShell, pipe the public key into Linux commands on the server:

```powershell
Get-Content "$env:USERPROFILE\.ssh\id_ed25519.pub" |
  ssh.exe <user>@<server> `
  'mkdir -p ~/.ssh &&
   chmod 700 ~/.ssh &&
   cat >> ~/.ssh/authorized_keys &&
   chmod 600 ~/.ssh/authorized_keys'
```

Never pipe the private key to the server.

## Test key login

Linux:

```bash
ssh -i ~/.ssh/id_ed25519 -o IdentitiesOnly=yes <user>@<server>
```

Windows:

```powershell
ssh.exe -i "$env:USERPROFILE\.ssh\id_ed25519" `
  -o IdentitiesOnly=yes <user>@<server>
```

Keep a backup session open until key login and server hardening are complete.

## Harden Ubuntu/Debian SSH

```bash
sudo nano /etc/ssh/sshd_config.d/20-ssh-safety.conf
```

Add:

```text
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
AuthenticationMethods publickey
X11Forwarding no
AllowAgentForwarding no
AllowTcpForwarding no
PermitTunnel no
LoginGraceTime 30
MaxAuthTries 3
MaxSessions 10
```

Validate and apply:

```bash
sudo sshd -t
sudo systemctl reload ssh
sudo systemctl restart ssh
```

## Restrict network access

```bash
sudo ufw allow from <trusted-network/prefix> to any port 22 proto tcp
sudo ufw enable
sudo ufw status verbose
```

Changing ports does not replace authentication or firewall controls.

## Audit

```bash
chmod 755 scripts/audit-ssh.sh
sudo scripts/audit-ssh.sh
sudo sshd -T | grep -E \
  '^(passwordauthentication|kbdinteractiveauthentication|pubkeyauthentication|permitrootlogin|authenticationmethods|allowtcpforwarding|allowagentforwarding|x11forwarding)'
```

## Recovery

```bash
sudo rm -f /etc/ssh/sshd_config.d/20-ssh-safety.conf
sudo cp -a /etc/ssh/sshd_config.bak /etc/ssh/sshd_config
sudo sshd -t
sudo systemctl restart ssh
```

## Portfolio value

This project demonstrates Ed25519 key creation on Linux and Windows,
secure public-key delivery, Ubuntu/Debian SSH server configuration,
effective-config auditing, network restrictions, and rollback planning.
