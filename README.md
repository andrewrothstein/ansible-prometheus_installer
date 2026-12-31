andrewrothstein.prometheus_installer
=========
![Build Status](https://github.com/andrewrothstein/ansible-prometheus_installer/actions/workflows/build.yml/badge.svg)

A base role for installing [Prometheus](https://prometheus.io/download/) related apps.

Installation
------------

From git, without contacting Ansible Galaxy. Add this to your `requirements.yml` and run `ansible-galaxy role install -r requirements.yml`:

```yml
- name: andrewrothstein.prometheus_installer
  src: https://github.com/andrewrothstein/ansible-prometheus_installer.git
  scm: git
  version: <commit sha>
```

Use the commit of the [release](https://github.com/andrewrothstein/ansible-prometheus_installer/tags) you want. A tag name also works, but a tag can be moved and a commit cannot.

From Ansible Galaxy:

```sh
ansible-galaxy role install andrewrothstein.prometheus_installer
```

Either way, the roles this one depends on are installed from git at the commits pinned in [meta/requirements.yml](meta/requirements.yml).

Requirements
------------

See [meta/main.yml](meta/main.yml)

Role Variables
--------------

See [defaults/main.yml](defaults/main.yml)

Dependencies
------------

See [meta/main.yml](meta/main.yml)

Example Playbook
----------------

```yml
- hosts: servers
  roles:
    - role: andrewrothstein.prometheus_installer
      prometheus_installer_versions:
        - name: prometheus
          version: 3.17.0
        - name: node_exporter
          version: 1.13.1
```

License
-------

MIT

Author Information
------------------

Andrew Rothstein <andrew.rothstein@gmail.com>
