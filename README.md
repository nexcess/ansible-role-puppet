# Ansible Role: puppet

Installs and configures the Puppet 6 agent on RHEL/CentOS hosts, pointed at Nexcess's internal mirror and Puppet infrastructure.

See [AGENTS.md](AGENTS.md) for the full architecture, file map, and available commands.

## Requirements

RHEL/CentOS 7 and derivatives only.

## Role Variables

See [defaults/main.yml](defaults/main.yml) for the full list, or [AGENTS.md](AGENTS.md#file-map) for what each file contributes.

## Dependencies

None.

## Example Playbook

    - hosts: servers
      roles:
        - nexcess.puppet

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

MIT

## Author Information

This role was created in 2017 by [Paul Oehler](https://github.com/nexpoehler/), based heavily on [geerlingguy/ansible-role-repo-epel](https://github.com/geerlingguy/ansible-role-repo-epel).
