# ansible-role-puppet

Installs and configures the Puppet 6 agent — repo, package, `csr_attributes.yaml`, `puppet.conf` — on RHEL/CentOS hosts, then triggers or schedules the first agent run.

## Architecture in a paragraph

Nexcess servers need Puppet pointed at internal infrastructure (an internal package mirror, an internal CA server, a specific environment) instead of the public Puppet Forge defaults, and the first agent run has to happen without blocking the rest of a playbook indefinitely. This role is a single linear task list (`tasks/main.yml`, no handlers, no role dependencies): it checks whether the puppet6 yum repo is already configured, imports the Puppet GPG keys, installs the `puppet6-release` package, then overwrites that package's repo `baseurl` to point at an internal Nexcess mirror instead of `yum.puppetlabs.com`. It installs `puppet-agent`, templates `csr_attributes.yaml` and `puppet.conf` from the role's variables, then — guarded by a check that no run is already in flight (`puppet_agent_catalog_run_lock`) — runs the agent either synchronously (blocking, retried) or fire-and-forget via `files/launch-puppet.sh` under `async`/`poll: 0` — the choice is `puppet_agent_fire_and_forget` (default `true`). It finishes by try-restarting a fixed list of client-facing services (MariaDB, nginx, httpd, Redis), because Puppet itself doesn't restart these in production. The role depends on nothing beyond network access to Nexcess's internal mirror and Puppet CA infrastructure; nothing in this repo depends on it beyond being included by a parent playbook.

## File map

```
defaults/main.yml               - repo URL/GPG keys, puppet.conf values (server, ca_server, environment), CSR attributes (uuid/project/instance_id/hash), run interval, run-lock path, fire-and-forget toggle
files/launch-puppet.sh          - copied to /root on the target; retries the agent run once unless the first attempt exits 2 (Puppet's "succeeded, changes applied" code) — this also retries a plain no-op success (exit 0)
meta/main.yml                   - Galaxy metadata: RHEL/CentOS 7 only, requires Ansible >= 2.1, no role dependencies
tasks/main.yml                  - the full task list described above
templates/csr_attributes.yaml.j2 - renders /etc/puppetlabs/puppet/csr_attributes.yaml (uuid/project/instance_id/hash)
templates/puppet.conf.j2        - renders /etc/puppetlabs/puppet/puppet.conf (server, ca_server, environment, uuid, run interval)
```

No flow diagram — the role is one linear task list, already described above; a diagram would just restate `tasks/main.yml`.

## Commands

No CI, lint, or test tooling is wired up in this repo: no `.github/workflows`, `.travis.yml`, `.ansible-lint`, `.yamllint`, or `molecule/` directory exists. The only checks available are whatever a contributor runs locally:

```bash
ansible-lint .    # requires ansible-lint installed locally; not enforced anywhere
yamllint .        # requires yamllint installed locally; not enforced anywhere
```

There's no bundled playbook or Molecule scenario to exercise the role — verification means including it in a real (or nwdev-style) playbook run against a RHEL/CentOS target.

## Conventions

- Keep the role idempotent under the `puppet_repofile_result.stat.exists` guard — new repo/package setup tasks belong before that check short-circuits, not after.
- `puppet_agent_fire_and_forget` selects between two run paths that both exist in `tasks/main.yml`; `files/launch-puppet.sh` duplicates the direct `puppet agent` invocation used in the blocking path, so keep both in sync if that command changes.
- The `ini_file` task that forces the repo `baseurl` to the internal mirror is required, not incidental — the upstream `puppet6-release` package points at `yum.puppetlabs.com` by default.
- The final service-restart task (MariaDB, nginx, httpd, Redis) is intentional: Puppet doesn't restart client-facing services itself in production. Don't remove it as unrelated cleanup.

## See also

- [README.md](README.md) — usage and role variables pointer
- [defaults/main.yml](defaults/main.yml) — full variable list
