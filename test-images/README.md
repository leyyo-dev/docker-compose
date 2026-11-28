# test-images

Local stack of Couchbase, Redis, Kafka, MinIO, ClickHouse and OpenSearch, with web UIs, in one `compose.yaml`, for running and testing the leyyo projects. Each service has its own profile and none depends on another, so any of them can be left out and replaced by the dev environment's server.

[docs/values.md](docs/values.md)

## Names and ports

The compose project is `ly`; every service, container and volume is named `ly-*` (`ly-couchbase`, `ly-kafka`, `ly-couchbase-data`, ...), and the built OpenSearch image is `ly/opensearch:3.9.0`.

The host ports are the same as those of the `my-*` containers of the Docker catalog (`my-couchbase`, `my-redis`, `my-kafka`, `my-minio`, `my-clickhouse`, `my-opensearch`, ...). A `ly-*` container and the `my-*` container of the same server can't run at the same time: stop one before starting the other.

## Examples

All commands run in this folder (`test-images/`).

### Starting the whole stack

```bash
cp .env.example .env
docker compose up -d
docker compose ps
```

`docker compose up` starts only the profiles in `COMPOSE_PROFILES` of `.env`.

### Starting some services

In `.env`:

```dotenv
COMPOSE_PROFILES=couchbase,minio
```

Add a service for this run only, without changing `.env`:

```bash
docker compose --profile couchbase --profile redis up -d
```

A project that needs several services can get a profile of its own; see [docs/development.md](docs/development.md).

### Kafka with its UI

```dotenv
COMPOSE_PROFILES=kafka,kafka-ui
```

Open <http://localhost:8080> and sign in with `admin` / `Fener77!!`. Topic auto-creation is off; create topics in the UI or from the project.

### Kafka of the tests

Tests that run against the local stack (e2e, integration) use their own Kafka, `ly-kafka-test` on `localhost:9095`, never the shared one on `localhost:9094`, so their events don't reach the running applications. Topics, patterns and consumer groups keep their names; only the test's `KAFKA_BROKERS` points to it. In `.env`:

```dotenv
COMPOSE_PROFILES=kafka,kafka-test,kafka-ui
```

Kafka UI shows it as the cluster `test`.

### Couchbase and Redis of the tests

Tests use the bucket `leyyo_test` instead of `leyyo`, with the same scopes, collections and indexes, and Redis database `1` (`REDIS_DATABASE=1`) on the same Redis. Couchbase creates both buckets on start.

### Memcached of the tests

Real-server tests of a Memcached cache use `ly-memcached-test` on `localhost:11212`; there is no shared Memcached. In `.env`:

```dotenv
COMPOSE_PROFILES=memcached-test
```

### Looking at the dev environment's Redis

Only the viewer runs; it connects to the dev Redis instead of a local one. In `.env`:

```dotenv
COMPOSE_PROFILES=redis-insight
RI_REDIS_HOST=redis.dev.example.com
RI_REDIS_PORT=6379
RI_REDIS_PASSWORD=
RI_REDIS_ALIAS=dev
```

Open <http://localhost:5540>.

### Connecting a project

The addresses a project started with npm on the host uses; the password is `Fener77!!` everywhere:

```text
couchbase       couchbase://localhost               Administrator   web UI http://localhost:8091
redis           redis://:Fener77!!@localhost:6379                   web UI http://localhost:5540
kafka           localhost:9094                      no auth         web UI http://localhost:8080 (admin)
kafka-test      localhost:9095                      no auth         tests only; web UI cluster "test"
memcached-test  localhost:11212                     no auth         tests only
minio           http://localhost:9000               minio           console http://localhost:9001
clickhouse      http://localhost:8123 (native 9010) default         web UI http://localhost:8123/play
opensearch      http://localhost:9200               no auth         tests use their own index prefix
```

A project running as a container of this stack uses the container names instead: `ly-couchbase`, `ly-redis:6379`, `ly-kafka:9092`, `ly-kafka-test:9092`, `ly-memcached-test:11211`, `ly-minio:9000`, `ly-clickhouse:8123`, `ly-opensearch:9200`.

### Resetting the data

```bash
docker compose down      # keeps the data
docker compose down -v   # deletes every volume
```

A password changed in `.env` takes effect only on a fresh volume for Couchbase (set up once) and Redis Insight (connection saved once); delete their volume to apply it:

```bash
docker compose down
docker volume rm ly-couchbase-data
```
