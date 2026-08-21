# Contributing

Ansible role that installs and configures the Puppet 6 agent on RHEL/CentOS hosts.

## Development setup

See [AGENTS.md](AGENTS.md#commands) for the lint commands available — not repeated here.

## Opening a PR

Use this repo's [pull request template](.github/PULL_REQUEST_TEMPLATE.md) — link the ticket and describe how you verified the change.

## Before you open a PR

- [ ] Ran `ansible-lint .` and `yamllint .` locally, if installed (neither runs in CI)
- [ ] Exercised the role against a real RHEL/CentOS target (no Molecule scenario or CI exists for this repo)
- [ ] Docs (`README.md`/`AGENTS.md`) updated if this changes how the role is built, run, or used
