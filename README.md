# Лабораторная работа №8 (СА) — Вариант II: GitLab CE и два GitLab Runner

Автоматизированное развёртывание и сопровождение распределённой серверной инфраструктуры средствами **Ansible (IaC)**.

## Состав стенда

Стенд разворачивается в VirtualBox (Vagrant) на базе **Ubuntu 22.04 LTS** в приватной сети `192.168.56.0/24`:

| Узел | IP-адрес | Роль в инфраструктуре |
| :--- | :--- | :--- |
| `control` | `192.168.56.10` | Управляющий узел Ansible (`ansible-core`, `ansible-lint`, `molecule`, Docker) |
| `gitlab` | `192.168.56.11` | Сервер GitLab CE Omnibus (HTTPS/TLS) + `zabbix-agent2` |
| `runner-1` | `192.168.56.12` | GitLab Runner №1 (`linux, build`, `concurrent = 2`) + `zabbix-agent2` |
| `runner-2` | `192.168.56.13` | GitLab Runner №2 (`linux, test`, `concurrent = 1`) + `zabbix-agent2` |
| `zabbix` | `192.168.56.14` | Zabbix Server 7.0 LTS + Web + PostgreSQL + Mailpit + `zabbix-agent2` |

## Структура проекта

- `Vagrantfile` — описание 5 виртуальных машин стенда
- `ansible.cfg`, `requirements.yml` — конфигурация Ansible и закреплённые версии коллекций Galaxy (`community.general`, `ansible.posix`, `community.docker`)
- `inventory/hosts.yml` — инвентарь узлов и групп
- `inventory/group_vars/all/main.yml` — общие переменные проекта
- `inventory/group_vars/all/vault.yml` — зашифрованные пароли (Ansible Vault)
- `inventory/host_vars/runner-1.yml`, `runner-2.yml` — индивидуальные параметры раннеров для единой роли `gitlab_runner`
- `roles/common`, `gitlab`, `gitlab_runner`, `zabbix_server`, `zabbix_agent` — роли Ansible с шаблонами Jinja2 и сценарием тестирования Molecule (`roles/gitlab_runner/molecule/default/`)
- `playbooks/site.yml` — основной playbook развёртывания всей инфраструктуры

## Инструкция по воспроизведению стенда

1. **Поднять виртуальные машины:**
   ```bash
   vagrant up
   ```

2. **Подключиться к управляющему узлу `control` и настроить SSH-доступ по ключу к управляемым узлам (`192.168.56.11`–`192.168.56.14`):**
   ```bash
   vagrant ssh control
   ssh-keygen -t ed25519
   # добавить ~/.ssh/id_ed25519.pub в ~/.ssh/authorized_keys на узлах .11-.14
   ```

3. **Установить зависимости Ansible Galaxy:**
   ```bash
   cd ~/ansible-lab8
   ansible-galaxy collection install -r requirements.yml
   ansible all -m ping
   ```

4. **Выполнить статический анализ и тестирование роли:**
   ```bash
   ansible-lint playbooks/site.yml roles/
   cd roles/gitlab_runner && molecule test
   ```

5. **Применить playbook (с паролем Ansible Vault) и проверить идемпотентность:**
   ```bash
   cd ~/ansible-lab8
   ansible-playbook -i inventory/hosts.yml playbooks/site.yml --ask-vault-pass
   # Повторный запуск должен завершиться с changed=0 на всех узлах
   ansible-playbook -i inventory/hosts.yml playbooks/site.yml --ask-vault-pass
   ```
