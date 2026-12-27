#!/usr/bin/env bash

set -euo pipefail

failures=0

if [[ $EUID -ne 0 ]]; then
  echo "Запустите скрипт через sudo: sudo $0"
  exit 1
fi

if ! command -v sshd >/dev/null 2>&1; then
  echo "FAIL: утилита sshd не установлена"
  exit 1
fi

if ! sshd -t; then
  echo "FAIL: конфигурация OpenSSH не проходит проверку"
  exit 1
fi

effective="$(sshd -T)"

check_exact() {
  local setting="$1"
  local expected="$2"
  local actual

  actual="$(awk -v key="$setting" '$1 == key { print $2; exit }' <<<"$effective")"
  if [[ "${actual,,}" == "$expected" ]]; then
    printf 'PASS: %-28s %s\n' "$setting" "$actual"
  else
    printf 'FAIL: %-28s expected=%s actual=%s\n' "$setting" "$expected" "${actual:-unset}"
    failures=$((failures + 1))
  fi
}

check_auth_methods() {
  local actual
  actual="$(awk '$1 == "authenticationmethods" { print $2; exit }' <<<"$effective")"
  if [[ "${actual,,}" == "publickey" ]]; then
    printf 'PASS: %-28s %s\n' authenticationmethods "$actual"
  else
    printf 'FAIL: %-28s expected=publickey actual=%s\n' authenticationmethods "${actual:-none}"
    failures=$((failures + 1))
  fi
}

check_exact passwordauthentication no
check_exact kbdinteractiveauthentication no
check_exact pubkeyauthentication yes
check_exact permitrootlogin no
check_exact allowtcpforwarding no
check_exact allowagentforwarding no
check_exact x11forwarding no
check_exact logingracetime 30
check_exact maxauthtries 3
check_exact maxsessions 10
check_auth_methods

if (( failures > 0)); then
  echo "Результат: $failures проверок не пройдены"
  exit 1
fi

echo "Результат: все проверки пройдены"
