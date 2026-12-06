andrewrothstein.prometheus_installer
=========
![Build Status](https://github.com/andrewrothstein/ansible-prometheus_installer/actions/workflows/build.yml/badge.svg)

A base role for installing [Prometheus](https://prometheus.io/download/) related apps.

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
          version: 3.16.0
        - name: node_exporter
          version: 1.13.1
```

License
-------

MIT

Author Information
------------------

Andrew Rothstein <andrew.rothstein@gmail.com>
