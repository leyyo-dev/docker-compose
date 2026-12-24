# Values

## External resources

None. The stack runs its own servers and calls no other project; only the web UIs connect to another server when `RI_REDIS_HOST` or `KAFKA_UI_BROKERS` points there.

## Couchbase buckets

`ly-couchbase` creates the buckets; each project creates its own scopes, collections and indexes in them.

| Bucket | What for |
| --- | --- |
| `leyyo` | the projects' data, 1024 MB |
| `leyyo_test` | the tests, 512 MB |

## Keys of `.env`

Users, passwords and ports are fixed in `compose.yaml` (`leyyo` / `Foobar123!!`, host port = the server's usual port + 30000); `.env` only picks the profiles and points the web UIs elsewhere.

| Name | Type | Default / required / secret |
| --- | --- | --- |
| `COMPOSE_PROFILES` | comma-separated profile names | none; `.env.example` has `postgres,redis` |
| `RI_REDIS_HOST` | host | `ly-redis` |
| `RI_REDIS_PORT` | port | `6379` |
| `RI_REDIS_ALIAS` | string | `ly-redis` |
| `RI_REDIS_USERNAME` | string | `leyyo` |
| `RI_REDIS_PASSWORD` | string | `Foobar123!!`, secret |
| `KAFKA_UI_BROKERS` | `host:port` list | `ly-kafka:9092` |
| `KAFKA_UI_CLUSTER_NAME` | string | `local` |
| `LOCALSTACK_AUTH_TOKEN` | string | empty, secret |

## Config files

Hand-written configs of the servers, mounted read-only from `config/<name>/`:

| File | Used by |
| --- | --- |
| `config/redis-cluster/redis-cluster.tmpl` | `ly-redis-cluster`: the node template, AOF and RDB off |
| `config/redis-sentinel/start.sh` | `ly-redis-sentinel`: starts the two servers and the three sentinels, and starts an ended one again |
| `config/twemproxy/nutcracker.conf` | `ly-twemproxy`: `ly-redis` twice, `redis_auth` |
| `config/garage/garage.toml` | `ly-garage`: sqlite, replication 1, S3 on 3900, admin on 3903 |
| `config/seaweedfs/s3.json` | `ly-seaweedfs`: the identity `leyyo` |
| `config/confluent-registry/` | `ly-confluent-registry`: the sign-in module (`jaas.conf`) and the password file of `leyyo` |
| `config/mosquitto/` | `ly-mosquitto`: `mosquitto.conf` and the password file of `leyyo` |
| `config/ldap/user-configs/` | `ly-ldap`: the test users (all `Foobar123!!`) |
| `config/elasticmq/elasticmq.conf` | `ly-elasticmq`: the host port in the queue URLs |
