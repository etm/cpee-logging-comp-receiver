# CPEE Logging COMP RECEIVER

To install the logging service go to the commandline

```bash
 gem install cpee-logging-comp-receiver
 cpee-logging-comp-receiver log
 cd log
 ./log start
```

The service is running under port 9313. If this port has to be changed (or the
host, or local-only access, ...), create a file log.conf and add one
or many of the following yaml keys:

```yaml
 :port: 9313
 :host: cpee.org
 :bind: 127.0.0.1
 :log_dir: /var/log/comp
```
