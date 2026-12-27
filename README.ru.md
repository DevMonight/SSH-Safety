# SSH-Safety

[English](README.en.md)

Практический проект по усилению безопасности SSH-сервера Ubuntu/Debian:
создание Ed25519-ключа на Linux или Windows и установка публичного ключа на
сервер с помощью Linux-команд.

## Создание ключа на Linux

Команда выполняется на рабочей станции или ноутбуке с Linux:

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
ssh-keygen -t ed25519 -a 100 -f ~/.ssh/id_ed25519
```

SSH попросит задать парольную фразу для приватного ключа. Она защищает ключ
при локальной утечке, поэтому не оставляйте приватный ключ пустым.

Проверьте ключ и fingerprint:

```bash
ls -l ~/.ssh/id_ed25519 ~/.ssh/id_ed25519.pub
ssh-keygen -lf ~/.ssh/id_ed25519.pub -E sha256
```

Файлы:

- `~/.ssh/id_ed25519` — приватный ключ, хранить только локально;
- `~/.ssh/id_ed25519.pub` — публичный ключ, его можно копировать на сервер.

## Создание ключа на Windows

Откройте PowerShell от обычного пользователя. Windows 10/11 уже содержит
клиент OpenSSH в большинстве стандартных сборок.

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.ssh" | Out-Null
ssh-keygen.exe -t ed25519 -a 100 -f "$env:USERPROFILE\.ssh\id_ed25519"
ssh-keygen.exe -lf "$env:USERPROFILE\.ssh\id_ed25519.pub" -E sha256
Get-Content "$env:USERPROFILE\.ssh\id_ed25519.pub"
```

Приватный ключ храните в
`C:\Users\<имя-пользователя>\.ssh\id_ed25519`.
Публичный ключ выводится командой `Get-Content`.

Если команда `ssh-keygen.exe` не найдена, установите компонент Windows:

```powershell
Add-WindowsCapability -Online -Name OpenSSH.Client~~~~0.0.1.0
```

## Подготовка Ubuntu/Debian-сервера

Подключитесь к серверу паролем с резервной SSH-сессией:

```bash
sudo apt update
sudo apt upgrade -y
sudo apt install -y openssh-server
sudo systemctl enable --now ssh
sudo cp -a /etc/ssh/sshd_config /etc/ssh/sshd_config.bak
sudo sshd -t
```

Ниже серверные команды используют Bash на Ubuntu/Debian.
Не отключайте вход по паролю до успешной проверки нового ключа.

## Установка ключа с Linux-клиента

Из нового терминала на Linux выполните:

```bash
ssh-copy-id -i ~/.ssh/id_ed25519.pub <пользователь>@<сервер>
```

Либо установите ключ вручную по SSH:

```bash
cat ~/.ssh/id_ed25519.pub | ssh <пользователь>@<сервер> \
  'mkdir -p ~/.ssh && chmod 700 ~/.ssh &&
   cat >> ~/.ssh/authorized_keys &&
   chmod 600 ~/.ssh/authorized_keys'
```

## Установка ключа с Windows-клиента

Передайте публичный ключ на сервер из Windows через парольный SSH-вход:

```powershell
Get-Content "$env:USERPROFILE\.ssh\id_ed25519.pub" |
  ssh.exe <пользователь>@<сервер> `
  'mkdir -p ~/.ssh &&
   chmod 700 ~/.ssh &&
   cat >> ~/.ssh/authorized_keys &&
   chmod 600 ~/.ssh/authorized_keys'
```

PowerShell передаёт публичный ключ в Linux-команды сервера.
Не передавайте в эту команду файл приватного ключа.

## Проверка ключа до жёсткой настройки

Linux:

```bash
ssh -i ~/.ssh/id_ed25519 -o IdentitiesOnly=yes <пользователь>@<сервер>
```

Windows:

```powershell
ssh.exe -i "$env:USERPROFILE\.ssh\id_ed25519" `
  -o IdentitiesOnly=yes <пользователь>@<сервер>
```

Оставьте резервную SSH-сессию открытой до завершения проверки.

## Усиление SSH-сервера Ubuntu/Debian

Создайте файл на сервере:

```bash
sudo nano /etc/ssh/sshd_config.d/20-ssh-safety.conf
```

Содержимое:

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

Проверьте и примените:

```bash
sudo sshd -t
sudo systemctl reload ssh
sudo systemctl restart ssh
```

## Ограничение по сети

```bash
sudo ufw allow from <доверенная-сеть/маска> to any port 22 proto tcp
sudo ufw enable
sudo ufw status verbose
```

Не используйте смену порта вместо аутентификации и firewall.

## Аудит сервера

```bash
chmod 755 scripts/audit-ssh.sh
sudo scripts/audit-ssh.sh
sudo sshd -T | grep -E \
  '^(passwordauthentication|kbdinteractiveauthentication|pubkeyauthentication|permitrootlogin|authenticationmethods|allowtcpforwarding|allowagentforwarding|x11forwarding)'
```

## Откат

```bash
sudo rm -f /etc/ssh/sshd_config.d/20-ssh-safety.conf
sudo cp -a /etc/ssh/sshd_config.bak /etc/ssh/sshd_config
sudo sshd -t
sudo systemctl restart ssh
```

## Для портфолио

Проект демонстрирует создание Ed25519-ключей в Linux и Windows,
безопасную передачу публичного ключа, настройку Ubuntu/Debian SSH-сервера,
аудит effective-конфигурации, сетевые ограничения и откат изменений.
