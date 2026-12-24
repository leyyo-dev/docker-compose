# test-containers

The leyyo catalog of test containers: every server that a leyyo project runs or tests against, as a service of [compose.yaml](compose.yaml), one section per server below with its commands, ports, addresses and the env values a project needs. Leyyo projects use only these `ly-*` containers; a server missing here is added here first (docs/development.md), then used. 81 servers, 83 services: `ly-milvus-etcd` belongs to [milvus](#milvus-milvusdbmilvuslatest) and `ly-exceptionless-elasticsearch` to [exceptionless](#exceptionless-exceptionlessapplatest); they have no section of their own.

[docs/values.md](docs/values.md) · [docs/development.md](docs/development.md)

## Rules

- **Names.** Every service, container, volume and image built here starts with `ly-`; the compose project is `leyyo-resources` (its group in Docker Desktop) and its network `ly`; the containers and volumes keep their `ly-*` names. Each service has a profile named after it without `ly-` (`ly-postgres` -> `postgres`); `ly-milvus` and `ly-milvus-etcd` share `milvus`, `ly-exceptionless` and `ly-exceptionless-elasticsearch` share `exceptionless`. The section headings below are the profile names, with the image.
- **Ports.** The host port of a `ly-*` container is the server's usual port plus **30000** (`ly-postgres` 5432 -> 35432, `ly-couchbase` 11210 -> 41210). So the `ly-*` ports never collide with a server on its usual port nor with the local ports of applications (4200–4299, 6006, 7100–7299). The exceptions: `ly-weaviate`'s gRPC port, 50051 + 30000 is past 65535, is **30051**; `ly-lambda` takes **39070**. A port that falls in macOS's dynamic range is noted in its section.
- **Announced ports.** A server that tells its clients where to connect is told the host port; its section says so.
- **Users.** The user is `leyyo` wherever it can be set; a fixed user of the image is named (`sa`, `neo4j`, `root`, `SYS`, `SYSTEM`). Every password that can be set is `Foobar123!!`, also the free-form keys and secrets (S3 secret keys, API and master keys, the lldap JWT secret); a value the server generates or fixes in its own format stays (the Garage keys). In a shell the password stands in single quotes (`'Foobar123!!'`), so zsh doesn't expand `!!`; in a URL (`postgres://`, `mysql://`, `mongodb://`, `redis://`, `amqp://`) `!` needs no percent-encoding. Keys fixed by an image (Azurite, the Cosmos DB emulator) stay as they are. A server whose tests run without authentication runs without it here too.
- **After a password change.** `docker compose -f test-containers/compose.yaml --profile <name> down -v`, then `up -d`. Images that set the password only when their volume is first created (PostgreSQL, MySQL, MongoDB, MinIO, Neo4j, ...) keep the old one otherwise; these are test volumes, nothing in them is kept.
- **Hosts.** The env values use `127.0.0.1` (`localhost` may resolve to `::1`).
- **Versions.** The newest version a leyyo project needs, one service per server.
- **Data.** Named volumes `ly-<name>-data` (`ly-<name>-<part>` for several paths). A server "in memory only" has none, and a restart starts it empty. Hand-written configs live in `config/<name>/` ([docs/values.md](docs/values.md#config-files)).
- **Heavy ones** (their Notes say so, and the amd64 images): start one at a time and stop it after its tests.
- **Sections.** Each server has Commands (start, stop, logs, a shell where useful, and the steps to run once, marked "once"), Ports, Urls, Environments (users, passwords, databases, buckets), Env (the lines a project's `.env` takes), and Notes or a Warning (a Warning when getting it wrong breaks the connection or loses data).

## Commands

From the root of the repository (in this folder, leave out `-f test-containers/compose.yaml`):

```bash
docker compose -f test-containers/compose.yaml --profile <name> up -d                     # one server
docker compose -f test-containers/compose.yaml --profile postgres --profile redis up -d   # several
docker compose -f test-containers/compose.yaml --profile <name> stop                      # stop it, keep the container
docker compose -f test-containers/compose.yaml ps                                         # what runs
docker compose -f test-containers/compose.yaml config -q                                  # check the file (npm run check)
cp test-containers/.env.example test-containers/.env   # optional: the profiles a plain `up -d` starts
docker volume rm ly-postgres-data                      # after `docker compose rm`: start empty
```

## One-time setup

Most servers set themselves up on start. These need a step once, after their first start, written in their Commands and Warning: [errbit](#errbit-errbiterrbitlatest), [exceptionless](#exceptionless-exceptionlessapplatest), [ftp](#ftp-delferalpine-ftp-server), [garage](#garage-dxflrsgaragev210), [ldap](#ldap-lldaplldapstable), [ollama](#ollama-ollamaollamalatest), [openssh](#openssh-lscriolinuxserveropenssh-serverlatest).

## Connecting from a container of this stack

A container on the stack's network (`ly`) uses the service name and the container port: `ly-postgres:5432`, `ly-redis:6379`, `ly-kafka:9092`, `ly-kafka-test:9092`, `ly-minio:9000`, ... Kafka and Redpanda advertise `ly-kafka:9092` / `ly-redpanda:9092` there.

## Not here

Verdaccio (the shared npm registry at `http://localhost:4873`, not a test server), Druid (several containers from Druid's own compose file), and the servers with no local image (cloud services, emulators too heavy for Docker), whose suites run against real accounts.

## Contents

- [apm-server](#apm-server-dockerelasticcoapmapm-server915)
- [arangodb](#arangodb-arangodb312)
- [arcadedb](#arcadedb-arcadedataarcadedblatest)
- [aspire-dashboard](#aspire-dashboard-mcrmicrosoftcomdotnetaspire-dashboard1365)
- [azurite](#azurite-mcrmicrosoftcomazure-storageazurite)
- [bigquery-emulator](#bigquery-emulator-ghcriogoccybigquery-emulatorlatest)
- [bigtable-emulator](#bigtable-emulator-gcriogooglecomcloudsdktoolgoogle-cloud-cliemulators)
- [ceph](#ceph-quayiocephdemolatest)
- [chroma](#chroma-chromadbchromalatest)
- [clamav](#clamav-clamavclamav-debian15)
- [clickhouse](#clickhouse-clickhouseclickhouse-server258)
- [cockroach](#cockroach-cockroachdbcockroachlatest)
- [cosmos](#cosmos-mcrmicrosoftcomcosmosdblinuxazure-cosmos-emulatorvnext-preview)
- [confluent-registry](#confluent-registry-confluentinccp-schema-registry841)
- [couchbase](#couchbase-couchbaseserver803)
- [couchdb](#couchdb-couchdb35)
- [dgraph](#dgraph-dgraphstandalonelatest)
- [dynamodb](#dynamodb-amazondynamodb-locallatest)
- [elasticmq](#elasticmq-softwaremillelasticmq-nativelatest)
- [elasticsearch](#elasticsearch-elasticsearch915)
- [errbit](#errbit-errbiterrbitlatest)
- [exceptionless](#exceptionless-exceptionlessapplatest)
- [fake-gcs](#fake-gcs-fsouzafake-gcs-serverlatest)
- [firebird](#firebird-firebirdsqlfirebird5)
- [firestore-emulator](#firestore-emulator-gcriogooglecomcloudsdktoolgoogle-cloud-cliemulators)
- [ftp](#ftp-delferalpine-ftp-server)
- [garage](#garage-dxflrsgaragev210)
- [greenmail](#greenmail-greenmailstandalone2115)
- [gremlin](#gremlin-tinkerpopgremlin-server373)
- [gremlin-tx](#gremlin-tx-tinkerpopgremlin-server373)
- [hbase](#hbase-dajobehbase)
- [influxdb](#influxdb-influxdb3-core)
- [kafka](#kafka-apachekafka410)
- [kafka-test](#kafka-test-apachekafka410)
- [kafka-ui](#kafka-ui-ghcriokafbatkafka-uilatest)
- [kibana](#kibana-kibana915)
- [lambda](#lambda-publicecrawslambdanodejs24)
- [ldap](#ldap-lldaplldapstable)
- [localstack](#localstack-localstacklocalstacklatest)
- [manticore](#manticore-manticoresearchmanticorelatest)
- [meilisearch](#meilisearch-getmeilimeilisearchlatest)
- [memcached](#memcached-memcached16)
- [memgraph](#memgraph-memgraphmemgraphlatest)
- [milvus](#milvus-milvusdbmilvuslatest)
- [minio](#minio-pgstyminiorelease2026-08-04t00-00-00z)
- [mongo](#mongo-mongo8)
- [mongo-atlas](#mongo-atlas-mongodbmongodb-atlas-local80)
- [mosquitto](#mosquitto-eclipse-mosquitto2)
- [mssql](#mssql-mcrmicrosoftcommssqlserver2025-latest)
- [mysql](#mysql-mysql84)
- [nats](#nats-nats2)
- [neo4j](#neo4j-neo4j5)
- [ollama](#ollama-ollamaollamalatest)
- [opensearch](#opensearch-ly-opensearch390)
- [openssh](#openssh-lscriolinuxserveropenssh-serverlatest)
- [oracle](#oracle-gvenzloracle-free23-slim)
- [pgvector](#pgvector-pgvectorpgvectorpg17)
- [pinot](#pinot-apachepinotpinotlatest)
- [postgres](#postgres-postgres16-alpine)
- [pubsub-emulator](#pubsub-emulator-gcriogooglecomcloudsdktoolgoogle-cloud-cliemulators)
- [qdrant](#qdrant-qdrantqdrantlatest)
- [questdb](#questdb-questdbquestdblatest)
- [rabbitmq](#rabbitmq-rabbitmq4-management)
- [redis](#redis-redis8)
- [redis-cluster](#redis-cluster-grokzenredis-cluster7010)
- [redis-insight](#redis-insight-redisredisinsightlatest)
- [redis-sentinel](#redis-sentinel-redis8)
- [redpanda](#redpanda-redpandadataredpandav2627)
- [schema-registry](#schema-registry-apicurioapicurio-registry34)
- [scylla](#scylla-scylladbscylla62)
- [seaweedfs](#seaweedfs-chrislusfseaweedfslatest)
- [solr](#solr-solr9)
- [spanner-emulator](#spanner-emulator-gcriocloud-spanner-emulatoremulatorlatest)
- [temporal](#temporal-temporaliotemporallatest)
- [tidb](#tidb-pingcaptidblatest)
- [timescale](#timescale-timescaletimescaledblatest-pg17)
- [twemproxy](#twemproxy-malexertwemproxylatest)
- [typesense](#typesense-typesensetypesense290)
- [upstash](#upstash-hiettserverless-redis-httplatest)
- [vault](#vault-hashicorpvault22)
- [victoria-metrics](#victoria-metrics-victoriametricsvictoria-metricslatest)
- [weaviate](#weaviate-crweaviateiosemitechnologiesweaviatelatest)
- [yugabyte](#yugabyte-yugabytedbyugabytelatest)

## apm-server (docker.elastic.co/apm/apm-server:9.1.5)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile elasticsearch --profile apm-server up -d
docker compose -f test-containers/compose.yaml --profile apm-server --profile elasticsearch stop
docker compose -f test-containers/compose.yaml logs -f ly-apm-server
curl -H 'Authorization: Bearer Foobar123!!' http://127.0.0.1:38200/   # publish_ready: true when Elasticsearch is up
```
### Ports
- 38200: intake API of the APM agents (-> 8200 in the container)
### Urls
- [127.0.0.1:38200](http://127.0.0.1:38200) -- server information (no web UI; the errors are seen in [kibana](#kibana-kibana915) or read from Elasticsearch)
- [localhost:39201/logs-apm.error-*/_search](http://localhost:39201/logs-apm.error-*/_search) -- the errors it wrote, in [elasticsearch](#elasticsearch-elasticsearch915)
### Environments
- SECRET TOKEN: `Foobar123!!` (sent as `Authorization: Bearer ...`)
### Env
```dotenv
# error-mono (@leyyo/error-elastic); ERROR_ELASTIC_ELASTICSEARCH_URL is read by its tests only
ERROR_ELASTIC_SERVER_URL=http://127.0.0.1:38200
ERROR_ELASTIC_SECRET_TOKEN=Foobar123!!
ERROR_ELASTIC_ELASTICSEARCH_URL=http://127.0.0.1:39201
```
### Notes
- Writes into [elasticsearch](#elasticsearch-elasticsearch915) (`ly-elasticsearch:9200` on the stack's network); start both profiles. Elasticsearch installs the templates of the APM data streams itself (`logs-apm.error-default`, `traces-apm-default`, ...), so neither Kibana nor the APM integration is needed.
- The same version as Elasticsearch, always.
- Keeps nothing of its own, so no volume; the events live in Elasticsearch's volume.
- Light by itself (about 100 MB), heavy with Elasticsearch: stop both after the work.

## arangodb (arangodb:3.12)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile arangodb up -d
docker compose -f test-containers/compose.yaml --profile arangodb stop
docker compose -f test-containers/compose.yaml logs -f ly-arangodb
docker exec -it ly-arangodb arangosh --server.password 'Foobar123!!'
```
### Ports
- 38529: HTTP API and web UI (-> 8529 in the container)
### Urls
- [127.0.0.1:38529](http://127.0.0.1:38529) -- web UI and HTTP API
### Environments
- USERNAME: `root` (fixed)
- PASSWORD: `Foobar123!!`
- DATABASE: `_system`
### Env
```dotenv
# graphdb-mono
GRAPHDB_ARANGO_URL=http://127.0.0.1:38529
GRAPHDB_ARANGO_DATABASE=_system
GRAPHDB_ARANGO_USER=root
GRAPHDB_ARANGO_PASSWORD=Foobar123!!
```

## arcadedb (arcadedata/arcadedb:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile arcadedb up -d
docker compose -f test-containers/compose.yaml --profile arcadedb stop
docker compose -f test-containers/compose.yaml logs -f ly-arcadedb
```
### Ports
- 32480: HTTP API and Studio (-> 2480 in the container)
- 32424: binary protocol (-> 2424 in the container)
### Urls
- [127.0.0.1:32480](http://127.0.0.1:32480) -- Studio and HTTP API
- [127.0.0.1:32424](http://127.0.0.1:32424) -- binary protocol (TCP, not HTTP)
### Environments
- USERNAME: `root` (fixed)
- PASSWORD: `Foobar123!!`
- DATABASE: `kg`
### Env
```dotenv
# graphdb-mono
GRAPHDB_ARCADE_URL=http://127.0.0.1:32480
GRAPHDB_ARCADE_DATABASE=kg
GRAPHDB_ARCADE_USER=root
GRAPHDB_ARCADE_PASSWORD=Foobar123!!
```
### Notes
- Creates the database `kg` on start. Named volumes start with the image's own config, so no copy step is needed.

## aspire-dashboard (mcr.microsoft.com/dotnet/aspire-dashboard:13.6.5)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile aspire-dashboard up -d
docker compose -f test-containers/compose.yaml --profile aspire-dashboard stop
docker compose -f test-containers/compose.yaml logs -f ly-aspire-dashboard
```
### Ports
- 48888: web UI (-> 18888 in the container)
- 48889: OTLP over gRPC (-> 18889 in the container)
- 48890: OTLP over HTTP (-> 18890 in the container)
### Urls
- [localhost:48888](http://localhost:48888) -- web UI
- [localhost:48889](http://localhost:48889) -- OTLP gRPC (not HTTP/1)
- [localhost:48890](http://localhost:48890) -- OTLP HTTP
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# leyyo services with @leyyo/app-otel (OTLP over HTTP)
OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:48890

# over gRPC instead
# OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:48889
# OTEL_EXPORTER_OTLP_PROTOCOL=grpc
```
### Notes
- A tool for the developer: no project's tests need it; a running leyyo service sends it telemetry only when its `.env` points `OTEL_EXPORTER_OTLP_ENDPOINT` here.
- Aspire Dashboard 13.6: traces, logs and metrics over OTLP, no login.
- In memory only: a restart starts empty.

## azurite (mcr.microsoft.com/azure-storage/azurite)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile azurite up -d
docker compose -f test-containers/compose.yaml --profile azurite stop
docker compose -f test-containers/compose.yaml logs -f ly-azurite
```
### Ports
- 40000: Blob (-> 10000 in the container)
- 40001: Queue (-> 10001 in the container)
- 40002: Table (-> 10002 in the container)
### Urls
- [127.0.0.1:40000/devstoreaccount1](http://127.0.0.1:40000/devstoreaccount1) -- Blob endpoint (no web UI)
- [127.0.0.1:40001/devstoreaccount1](http://127.0.0.1:40001/devstoreaccount1) -- Queue endpoint
- [127.0.0.1:40002/devstoreaccount1](http://127.0.0.1:40002/devstoreaccount1) -- Table endpoint
### Environments
- USERNAME (account): `devstoreaccount1` (fixed)
- PASSWORD (key): `Eby8vdM02xNOcqFlqUwJPLlmEtlCDXJ1OUzFT50uSRZ6IFsuFq2UVErCz4I6tq/K1SZFPTOtr/KBHBeksoGMGw==` (fixed)
- CONNECTION STRING: `DefaultEndpointsProtocol=http;AccountName=devstoreaccount1;AccountKey=Eby8vdM02xNOcqFlqUwJPLlmEtlCDXJ1OUzFT50uSRZ6IFsuFq2UVErCz4I6tq/K1SZFPTOtr/KBHBeksoGMGw==;BlobEndpoint=http://127.0.0.1:40000/devstoreaccount1;QueueEndpoint=http://127.0.0.1:40001/devstoreaccount1;TableEndpoint=http://127.0.0.1:40002/devstoreaccount1;`
### Env
```dotenv
# widecolumn-mono (table)
WIDECOLUMN_AZURE_CONNECTION_STRING=DefaultEndpointsProtocol=http;AccountName=devstoreaccount1;AccountKey=Eby8vdM02xNOcqFlqUwJPLlmEtlCDXJ1OUzFT50uSRZ6IFsuFq2UVErCz4I6tq/K1SZFPTOtr/KBHBeksoGMGw==;BlobEndpoint=http://127.0.0.1:40000/devstoreaccount1;QueueEndpoint=http://127.0.0.1:40001/devstoreaccount1;TableEndpoint=http://127.0.0.1:40002/devstoreaccount1;

# bucket-mono (blob)
BUCKET_AZURE_CONNECTION_STRING=DefaultEndpointsProtocol=http;AccountName=devstoreaccount1;AccountKey=Eby8vdM02xNOcqFlqUwJPLlmEtlCDXJ1OUzFT50uSRZ6IFsuFq2UVErCz4I6tq/K1SZFPTOtr/KBHBeksoGMGw==;BlobEndpoint=http://127.0.0.1:40000/devstoreaccount1;QueueEndpoint=http://127.0.0.1:40001/devstoreaccount1;TableEndpoint=http://127.0.0.1:40002/devstoreaccount1;
BUCKET_AZURE_NAME=leyyo-test

# scanner-mono (blob index tags)
SCANNER_AZURE_CONNECTION_STRING=DefaultEndpointsProtocol=http;AccountName=devstoreaccount1;AccountKey=Eby8vdM02xNOcqFlqUwJPLlmEtlCDXJ1OUzFT50uSRZ6IFsuFq2UVErCz4I6tq/K1SZFPTOtr/KBHBeksoGMGw==;BlobEndpoint=http://127.0.0.1:40000/devstoreaccount1;QueueEndpoint=http://127.0.0.1:40001/devstoreaccount1;TableEndpoint=http://127.0.0.1:40002/devstoreaccount1;
SCANNER_AZURE_CONTAINER=leyyo-scanner-test
```
### Notes
- Azure Storage emulator: Blob, Queue and Table; account `devstoreaccount1` with the fixed well-known key.
### Warning
- The host ports differ from Azurite's own (10000–10002), so `UseDevelopmentStorage=true` does not reach it: the projects give the full connection string of Env.

## bigquery-emulator (ghcr.io/goccy/bigquery-emulator:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile bigquery-emulator up -d
docker compose -f test-containers/compose.yaml --profile bigquery-emulator stop
docker compose -f test-containers/compose.yaml logs -f ly-bigquery-emulator
```
### Ports
- 39050: REST (-> 9050 in the container)
- 39060: gRPC (-> 9060 in the container)
### Urls
- [localhost:39050](http://localhost:39050) -- REST API (no web UI)
- [localhost:39060](http://localhost:39060) -- gRPC (not HTTP/1)
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
- PROJECT: `leyyo`
- DATASET: `suite`
### Env
```dotenv
# columnar-mono
COLUMNAR_BIGQUERY_API_ENDPOINT=http://localhost:39050
COLUMNAR_BIGQUERY_PROJECT_ID=leyyo
COLUMNAR_BIGQUERY_DATASET=suite
```
### Notes
- Starts with the project `leyyo` and the dataset `suite`.

## bigtable-emulator (gcr.io/google.com/cloudsdktool/google-cloud-cli:emulators)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile bigtable-emulator up -d
docker compose -f test-containers/compose.yaml --profile bigtable-emulator stop
docker compose -f test-containers/compose.yaml logs -f ly-bigtable-emulator
```
### Ports
- 38086: Bigtable emulator, gRPC (-> 8086 in the container)
### Urls
- [localhost:38086](http://localhost:38086) -- gRPC (not HTTP/1, no web UI)
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# widecolumn-mono
WIDECOLUMN_BIGTABLE_API_ENDPOINT=localhost:38086
WIDECOLUMN_BIGTABLE_PROJECT_ID=leyyo
WIDECOLUMN_BIGTABLE_INSTANCE_ID=leyyo-test
```
### Notes
- Any project and instance.
- In memory only: a restart starts empty.

## ceph (quay.io/ceph/demo:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile ceph up -d
docker compose -f test-containers/compose.yaml --profile ceph stop
docker compose -f test-containers/compose.yaml logs -f ly-ceph
```
### Ports
- 38088: RADOS Gateway, S3 API (-> 8080 in the container)
### Urls
- [127.0.0.1:38088](http://127.0.0.1:38088) -- S3 API (no web UI)
### Environments
- USERNAME (access key): `leyyo`
- PASSWORD (secret key): `Foobar123!!`
- BUCKET: `leyyo-test`
### Env
```dotenv
# bucket-mono
BUCKET_CEPH_ENDPOINT=http://127.0.0.1:38088
BUCKET_CEPH_ACCESS_KEY_ID=leyyo
BUCKET_CEPH_SECRET_ACCESS_KEY=Foobar123!!
BUCKET_CEPH_NAME=leyyo-test
```
### Notes
- Ceph demo with the RADOS Gateway (S3), amd64 (heavy: start it alone, stop it after its tests).
### Warning
- Reach it by IP (`127.0.0.1`), never by a host name: RGW reads an unknown host name as a bucket.

## chroma (chromadb/chroma:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile chroma up -d
docker compose -f test-containers/compose.yaml --profile chroma stop
docker compose -f test-containers/compose.yaml logs -f ly-chroma
```
### Ports
- 38000: REST API (-> 8000 in the container)
### Urls
- [127.0.0.1:38000/api/v2/heartbeat](http://127.0.0.1:38000/api/v2/heartbeat) -- health
- [127.0.0.1:38000](http://127.0.0.1:38000) -- REST API (no web UI)
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# vector-mono
VECTOR_CHROMA_HOST=127.0.0.1
VECTOR_CHROMA_PORT=38000
```

## clamav (clamav/clamav-debian:1.5)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile clamav up -d
docker compose -f test-containers/compose.yaml --profile clamav stop
docker compose -f test-containers/compose.yaml logs -f ly-clamav
```
### Ports
- 33310: clamd (-> 3310 in the container)
### Urls
- [localhost:33310](http://localhost:33310) -- clamd protocol (TCP, no web UI)
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# scanner-mono (@leyyo/scanner-clamav's server suite)
SCANNER_CLAMAV_HOST=localhost
SCANNER_CLAMAV_PORT=33310
```
### Notes
- ClamAV 1.5 (clamd and freshclam); streams, files and scans up to 1 GB.
- The first start downloads the signatures (minutes); clamd answers only after that.

## clickhouse (clickhouse/clickhouse-server:25.8)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile clickhouse up -d
docker compose -f test-containers/compose.yaml --profile clickhouse stop
docker compose -f test-containers/compose.yaml logs -f ly-clickhouse
docker exec -it ly-clickhouse clickhouse-client --user leyyo --password 'Foobar123!!' --database leyyo
```
### Ports
- 38123: HTTP interface and web UI (-> 8123 in the container)
- 39010: native protocol (-> 9000 in the container)
### Urls
- [localhost:38123/play](http://localhost:38123/play) -- web UI
- [localhost:38123](http://localhost:38123) -- HTTP interface
- [127.0.0.1:39010](http://127.0.0.1:39010) -- native protocol (TCP, not HTTP)
### Environments
- USERNAME: `leyyo`
- PASSWORD: `Foobar123!!`
- DATABASE: `leyyo`
### Env
```dotenv
# columnar-mono
COLUMNAR_CLICKHOUSE_URL=http://localhost:38123
COLUMNAR_CLICKHOUSE_USER=leyyo
COLUMNAR_CLICKHOUSE_PASSWORD=Foobar123!!
COLUMNAR_CLICKHOUSE_DATABASE=leyyo
```
### Notes
- Creates the database `leyyo` on start.

## cockroach (cockroachdb/cockroach:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile cockroach up -d
docker compose -f test-containers/compose.yaml --profile cockroach stop
docker compose -f test-containers/compose.yaml logs -f ly-cockroach
docker exec -it ly-cockroach ./cockroach sql --insecure
```
### Ports
- 56257: SQL, PostgreSQL wire (-> 26257 in the container)
- 38090: DB Console (-> 8080 in the container)
### Urls
- [localhost:38090](http://localhost:38090) -- DB Console
- [127.0.0.1:56257](http://127.0.0.1:56257) -- PostgreSQL wire protocol (TCP, no web UI)
### Environments
- USERNAME: `root` (fixed)
- PASSWORD: `<empty>` (`--insecure`)
- DATABASE: `defaultdb`
### Env
```dotenv
# newsql-mono
NEWSQL_COCKROACHDB_HOST=127.0.0.1
NEWSQL_COCKROACHDB_PORT=56257
NEWSQL_COCKROACHDB_DATABASE=defaultdb
NEWSQL_COCKROACHDB_USER=root
```
### Notes
- Single node, `--insecure`: no password, no TLS.
- 56257 lies in macOS's dynamic port range (49152–65535): if an outgoing connection holds it when the container starts, the start fails; start it again.

## cosmos (mcr.microsoft.com/cosmosdb/linux/azure-cosmos-emulator:vnext-preview)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile cosmos up -d
docker compose -f test-containers/compose.yaml --profile cosmos stop
docker compose -f test-containers/compose.yaml logs -f ly-cosmos
```
### Ports
- 38081: Cosmos DB API (-> 8081 in the container)
- 31234: Data Explorer (-> 1234 in the container)
### Urls
- [localhost:31234](http://localhost:31234) -- Data Explorer
- [localhost:38081](http://localhost:38081) -- Cosmos DB API endpoint
### Environments
- USERNAME: `<empty>` (key only)
- PASSWORD (key): `C2y6yDjf5/R+ob0N8A7Cgv30VRDJIWEHLM+4QDU5DE2nQ9nDuVTqobD4b8mGGyPMbIZnqyMsEcaGQy67XIw/Jw==` (fixed)
- DATABASE: `leyyo_test`
### Env
```dotenv
# document-mono (DocumentCosmosConfig), entity-mono
DOCUMENT_COSMOS_ENDPOINT=http://localhost:38081
DOCUMENT_COSMOS_KEY=C2y6yDjf5/R+ob0N8A7Cgv30VRDJIWEHLM+4QDU5DE2nQ9nDuVTqobD4b8mGGyPMbIZnqyMsEcaGQy67XIw/Jw==
DOCUMENT_COSMOS_DATABASE=leyyo_test
```
### Notes
- NoSQL API, the Linux vnext preview (heavy: start it alone). The key is the emulator's fixed well-known key.
### Warning
- The Cosmos SDK may follow the endpoint the emulator announces (port 8081, not the host port); if it does, turn endpoint discovery off in the client (`connectionPolicy.enableEndpointDiscovery: false`).

## confluent-registry (confluentinc/cp-schema-registry:8.4.1)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile kafka-test --profile confluent-registry up -d
docker compose -f test-containers/compose.yaml --profile confluent-registry stop
docker compose -f test-containers/compose.yaml logs -f ly-confluent-registry
curl -u 'leyyo:Foobar123!!' http://127.0.0.1:38098/subjects
docker exec ly-confluent-registry ls /usr/bin   # kafka-{avro,json-schema,protobuf}-console-{producer,consumer}
```
### Ports
- 38098: REST API (-> 8081 in the container; 38081 is `ly-cosmos`'s)
### Urls
- [127.0.0.1:38098](http://127.0.0.1:38098/subjects) -- the Schema Registry API (`/subjects`, `/schemas/ids/{id}`, `/schemas/types`, `/compatibility`, `/config`)
### Environments
- USERNAME: `leyyo`
- PASSWORD: `Foobar123!!`
### Env
```dotenv
# broker-mono (@leyyo/broker-schema-registry); its tests make subjects of their own and delete them
BROKER_SCHEMA_REGISTRY_URL=http://127.0.0.1:38098
BROKER_SCHEMA_REGISTRY_USER=leyyo
BROKER_SCHEMA_REGISTRY_PASSWORD='Foobar123!!'
# the tests with Confluent's own serializers, whose command line tools are in the image
BROKER_SCHEMA_REGISTRY_CONTAINER=ly-confluent-registry
BROKER_KAFKA_BROKERS=localhost:39095
```
### Notes
- Confluent's own registry beside `ly-schema-registry` (Apicurio): it answers what only Confluent has (`normalize`, `/schemas/ids/{id}/subjects`, `/schemas/types`) and signs in with HTTP Basic ([config/confluent-registry](config/confluent-registry)).
- The compatibility of a subject is `BACKWARD` until it is set.
- The schemas live in the topic `_schemas` of `ly-kafka-test`, which must run first; the image's one volume (`/etc/schema-registry/secrets`) holds nothing and is in memory.
- Light (about 350 MB).

## couchbase (couchbase/server:8.0.3)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile couchbase up -d
docker compose -f test-containers/compose.yaml --profile couchbase stop
docker compose -f test-containers/compose.yaml logs -f ly-couchbase
docker exec -it ly-couchbase cbq -e couchbase://localhost -u leyyo -p 'Foobar123!!'
```
### Ports
- 38091: web UI and REST API (-> 8091 in the container)
- 38092: views (-> 8092 in the container)
- 38093: query, SQL++ (-> 8093 in the container)
- 38094: search (-> 8094 in the container)
- 38095: analytics (-> 8095 in the container)
- 38096: eventing (-> 8096 in the container)
- 38097: backup service (-> 8097 in the container)
- 41210: data service, the SDK (-> 11210 in the container)
### Urls
- [localhost:38091](http://localhost:38091) -- web UI and REST API
- [localhost:38093](http://localhost:38093) -- query service REST
- [127.0.0.1:41210](http://127.0.0.1:41210) -- data service (Couchbase binary protocol, not HTTP): `couchbase://127.0.0.1:41210?network=external`
### Environments
- USERNAME: `leyyo`
- PASSWORD: `Foobar123!!`
- CLUSTER: `ly`
- BUCKETS: `leyyo` (the projects), `leyyo_test` (the tests)
### Env
```dotenv
# document-mono (DocumentCouchbaseConfig); entity-mono
DOCUMENT_COUCHBASE_URL=couchbase://127.0.0.1:41210?network=external
DOCUMENT_COUCHBASE_USERNAME=leyyo
DOCUMENT_COUCHBASE_PASSWORD=Foobar123!!
DOCUMENT_COUCHBASE_BUCKET=leyyo_test

# vector-mono (the other keys fall back to DOCUMENT_COUCHBASE_*)
VECTOR_COUCHBASE_PASSWORD=Foobar123!!

# search-mono (the other keys fall back to DOCUMENT_COUCHBASE_*, the password does not)
SEARCH_COUCHBASE_PASSWORD=Foobar123!!
```
### Notes
- Every start sets up the cluster `ly` when it is missing (data, index, query, search), sets the alternate address (the host ports) and creates a missing bucket: `leyyo` (1024 MB) for the projects, `leyyo_test` (512 MB) for their tests. The projects create their scopes, collections and indexes.
- Needs Docker memory: give Docker 16 GB (see [docs/development.md](docs/development.md#memory)).
### Warning
- The SDK must use the alternate address (the host ports): `network=external` in the connection string. Without it the SDK is told the container ports and can't connect.

## couchdb (couchdb:3.5)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile couchdb up -d
docker compose -f test-containers/compose.yaml --profile couchdb stop
docker compose -f test-containers/compose.yaml logs -f ly-couchdb
curl -u 'leyyo:Foobar123!!' http://127.0.0.1:35984/_all_dbs
```
### Ports
- 35984: HTTP API and Fauxton (-> 5984 in the container)
### Urls
- [localhost:35984](http://localhost:35984) -- HTTP API
- [localhost:35984/_utils](http://localhost:35984/_utils) -- Fauxton, the web UI
### Environments
- USERNAME: `leyyo` (the server admin)
- PASSWORD: `Foobar123!!`
### Env
```dotenv
# document-mono (DocumentCouchdbConfig); the tests make a database per store, leyyo_test_<store>
DOCUMENT_COUCHDB_URL=http://127.0.0.1:35984
DOCUMENT_COUCHDB_USERNAME=leyyo
DOCUMENT_COUCHDB_PASSWORD=Foobar123!!
DOCUMENT_COUCHDB_DATABASE=leyyo_test
```
### Notes
- One node: [config/couchdb/10-single-node.ini](config/couchdb/10-single-node.ini) sets `single_node = true`, so CouchDB creates `_users` and `_replicator` on its first start. Its name sorts before the image's `docker.ini`, the last file of `local.d`, where CouchDB writes what it changes at run time (the admin's hash, the uuid); the file in the repository stays as it is.
- Mounted writable: the entrypoint changes the owner of every file below `/opt/couchdb/etc`, and stops on a read-only one.

## dgraph (dgraph/standalone:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile dgraph up -d
docker compose -f test-containers/compose.yaml --profile dgraph stop
docker compose -f test-containers/compose.yaml logs -f ly-dgraph
```
### Ports
- 38083: HTTP API (-> 8080 in the container)
- 39080: gRPC (-> 9080 in the container)
### Urls
- [localhost:38083/health](http://localhost:38083/health) -- health
- [localhost:38083](http://localhost:38083) -- HTTP API
- [127.0.0.1:39080](http://127.0.0.1:39080) -- gRPC (not HTTP/1): `dgraph://127.0.0.1:39080`
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# graphdb-mono
GRAPHDB_DGRAPH_URL=dgraph://127.0.0.1:39080
```
### Notes
- Dgraph standalone (Zero and Alpha), no ACLs.

## dynamodb (amazon/dynamodb-local:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile dynamodb up -d
docker compose -f test-containers/compose.yaml --profile dynamodb stop
docker compose -f test-containers/compose.yaml logs -f ly-dynamodb
aws dynamodb list-tables --endpoint-url http://127.0.0.1:38001 --region us-east-1
```
### Ports
- 38001: DynamoDB API (-> 8000 in the container)
### Urls
- [127.0.0.1:38001](http://127.0.0.1:38001) -- DynamoDB API (HTTP, no web UI)
### Environments
- USERNAME (access key): any
- PASSWORD (secret key): any
### Env
```dotenv
# document-mono (DocumentDynamodbConfig), entity-mono
DOCUMENT_DYNAMODB_ENDPOINT=http://127.0.0.1:38001
```
### Notes
- DynamoDB Local with a shared database; any access key and secret.
- Runs as root: the volume's mount point is created by Docker and the image's own user can't write it.

## elasticmq (softwaremill/elasticmq-native:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile elasticmq up -d
docker compose -f test-containers/compose.yaml --profile elasticmq stop
docker compose -f test-containers/compose.yaml logs -f ly-elasticmq
aws sqs list-queues --endpoint-url http://127.0.0.1:39324 --region us-east-1
```
### Ports
- 39324: SQS API (-> 9324 in the container)
- 39325: web UI (-> 9325 in the container)
### Urls
- [localhost:39325](http://localhost:39325) -- web UI
- [127.0.0.1:39324](http://127.0.0.1:39324) -- SQS API
### Environments
- USERNAME (access key): any
- PASSWORD (secret key): any
### Env
```dotenv
# queue-mono, cqrs-mono (AWS_ENDPOINT_URL_SQS is an alias)
QUEUE_AWS_ENDPOINT=http://127.0.0.1:39324
QUEUE_AWS_REGION=us-east-1
```
### Notes
- `config/elasticmq/elasticmq.conf` puts the host port into the queue URLs. Any access key and secret.
- In memory only: a restart starts empty.

## elasticsearch (elasticsearch:9.1.5)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile elasticsearch up -d
docker compose -f test-containers/compose.yaml --profile elasticsearch stop
docker compose -f test-containers/compose.yaml logs -f ly-elasticsearch
```
### Ports
- 39201: REST API (-> 9200 in the container)
### Urls
- [localhost:39201](http://localhost:39201) -- REST API
- [localhost:39201/_cluster/health](http://localhost:39201/_cluster/health) -- health
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# search-mono
SEARCH_ELASTIC_NODES=http://localhost:39201
# error-mono (its tests read back what ly-apm-server wrote)
ERROR_ELASTIC_ELASTICSEARCH_URL=http://127.0.0.1:39201
```
### Notes
- Single node, security off, 512 MB heap.
- [apm-server](#apm-server-dockerelasticcoapmapm-server915) writes into it.

## errbit (errbit/errbit:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile mongo --profile errbit up -d
docker compose -f test-containers/compose.yaml --profile errbit stop
docker compose -f test-containers/compose.yaml logs -f ly-errbit
curl 'http://127.0.0.1:38087/api/v1/problems.json?auth_token=Foobar123!!'   # the problems it holds

# once, after the first start: the indexes and the admin user, then the app of the tests with its API key and the user's API token
docker exec ly-errbit bin/rails errbit:bootstrap
docker exec -e LY_KEY='Foobar123!!' ly-errbit bin/rails runner 'app = App.find_or_initialize_by(name: "leyyo-test"); app.api_key = ENV["LY_KEY"]; app.save!; user = User.find_by(email: "leyyo@example.com"); user.authentication_token = ENV["LY_KEY"]; user.save!'
```
### Ports
- 38087: web UI and the notice API (-> 8080 in the container; 38080 is `ly-kafka-ui`'s)
### Urls
- [127.0.0.1:38087](http://127.0.0.1:38087) -- web UI (sign in with the user below)
- [127.0.0.1:38087/api/v3/projects/1/notices](http://127.0.0.1:38087/api/v3/projects/1/notices) -- the Airbrake notice API (`POST`, the key of the app as `Authorization: Bearer ...`)
- [127.0.0.1:38087/api/v1/problems.json](http://127.0.0.1:38087/api/v1/problems.json) -- the problems, with `?auth_token=` of a user
### Environments
- USERNAME: `leyyo` (signs in with the e-mail `leyyo@example.com`)
- PASSWORD: `Foobar123!!`
- APP: `leyyo-test`, API KEY `Foobar123!!`
- USER API TOKEN: `Foobar123!!`
- DATABASE: `errbit`, in [mongo](#mongo-mongo8)
### Env
```dotenv
# error-mono (@leyyo/error-airbrake); ERROR_AIRBRAKE_ERRBIT_TOKEN is read by its tests only
ERROR_AIRBRAKE_HOST=http://127.0.0.1:38087
ERROR_AIRBRAKE_PROJECT_ID=1
ERROR_AIRBRAKE_PROJECT_KEY=Foobar123!!
ERROR_AIRBRAKE_ERRBIT_TOKEN=Foobar123!!
```
### Notes
- Errbit, the self-hosted server of the Airbrake notice API; amd64, emulated on Apple silicon (heavy: stop it after its tests). Its first answer takes about 20 seconds.
- Keeps its data in [mongo](#mongo-mongo8) (`ly-mongo:27017`, database `errbit`, `directConnection=true` since the replica set names itself `localhost`); start both profiles. No volume of its own.
- It finds the app by the key, so any project id does (`1`). The key is taken from `Authorization: Bearer ...`, `X-Airbrake-Token` or `?key=`; a user's API token only as the `auth_token` parameter.
### Warning
- Needs a step once, after its first start (the commands marked "once" above), and again after the database `errbit` is dropped; without it there is no user and no app, and every notice is refused with 422.

## exceptionless (exceptionless/app:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile exceptionless up -d
docker compose -f test-containers/compose.yaml --profile exceptionless stop
docker compose -f test-containers/compose.yaml logs -f ly-exceptionless
docker compose -f test-containers/compose.yaml logs -f ly-exceptionless-elasticsearch
curl http://127.0.0.1:35200/health   # Healthy, about a minute after the start

# once, after the first start (needs jq): the first user, its organization and the project of the tests
EX=http://127.0.0.1:35200/api/v2
T=$(curl -s -H 'Content-Type: application/json' -d '{"name":"leyyo","email":"leyyo@example.com","password":"Foobar123!!"}' $EX/auth/signup | jq -r .token)
O=$(curl -s -H "Authorization: Bearer $T" -H 'Content-Type: application/json' -d '{"name":"leyyo"}' $EX/organizations | jq -r .id)
curl -s -H "Authorization: Bearer $T" -H 'Content-Type: application/json' -d "{\"organization_id\":\"$O\",\"name\":\"leyyo-test\"}" $EX/projects

# the API key of the project (ERROR_EXCEPTIONLESS_API_KEY), any time after that
T=$(curl -s -H 'Content-Type: application/json' -d '{"email":"leyyo@example.com","password":"Foobar123!!"}' $EX/auth/login | jq -r .token)
curl -s -H "Authorization: Bearer $T" "$EX/projects/$(curl -s -H "Authorization: Bearer $T" $EX/projects | jq -r '.[0].id')/tokens/default" | jq -r .id
```
### Ports
- 35200: web UI and API (-> 8080 in the container; Exceptionless's own documents publish it as 5200)
- `ly-exceptionless-elasticsearch`: none (9200 inside the stack only)
### Urls
- [127.0.0.1:35200](http://127.0.0.1:35200) -- web UI (sign in with the user below)
- [127.0.0.1:35200/health](http://127.0.0.1:35200/health) -- health
- [127.0.0.1:35200/api/v2/events](http://127.0.0.1:35200/api/v2/events) -- the events (`POST` with the API key of the project, `GET` with a user's token)
### Environments
- USERNAME: `leyyo@example.com` (the first user: the admin of the server)
- PASSWORD: `Foobar123!!`
- ORGANIZATION: `leyyo`
- PROJECT: `leyyo-test`
- API KEY: made by the server for the project (40 characters; the last command above prints it)
### Env
```dotenv
# error-mono (@leyyo/error-exceptionless); the user's sign-in is read by its tests only
ERROR_EXCEPTIONLESS_SERVER_URL=http://127.0.0.1:35200
# the tests read the project's API key from the server by the sign-in; an application takes it from the last command above
ERROR_EXCEPTIONLESS_USER_EMAIL=leyyo@example.com
ERROR_EXCEPTIONLESS_USER_PASSWORD=Foobar123!!
```
### Notes
- Exceptionless 8 (`exceptionless/app`: the API, the jobs and the web UI in one container), amd64, emulated on Apple silicon (heavy: start it alone, stop it after its tests). Queues, cache and messages are in memory; the event files in `ly-exceptionless-storage`.
- Its Elasticsearch is `ly-exceptionless-elasticsearch` (`exceptionless/elasticsearch:8.19.22`, multi-arch, 512 MB heap, no host port, data in `ly-exceptionless-elasticsearch-data`); the `exceptionless` profile starts both. It is Exceptionless's own image, with the `mapper-size` plugin its event indices need: on [elasticsearch](#elasticsearch-elasticsearch915), which lacks the plugin, the server starts and then drops every event.
- Not the all-in-one image `exceptionless/exceptionless`: it is amd64 only and the Elasticsearch inside it does not start under the emulation (`seccomp unavailable`).
- The server makes its keys itself, so `Foobar123!!` can't be the API key; a user gets a new token at every sign-in, so the tests sign in with the e-mail and the password.
### Warning
- Needs a step once, after its first start (the commands marked "once" above); without it there is no user, no project and no API key. A new volume `ly-exceptionless-elasticsearch-data` makes a new API key: read it again (the last command) and put it into the projects' `.env`.

## fake-gcs (fsouza/fake-gcs-server:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile fake-gcs up -d
docker compose -f test-containers/compose.yaml --profile fake-gcs stop
docker compose -f test-containers/compose.yaml logs -f ly-fake-gcs
```
### Ports
- 34443: GCS JSON API, plain HTTP (-> 4443 in the container)
### Urls
- [localhost:34443/storage/v1/b](http://localhost:34443/storage/v1/b) -- the buckets (no web UI)
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# bucket-mono
BUCKET_GCS_API_ENDPOINT=http://localhost:34443
BUCKET_GCS_PROJECT_ID=leyyo-test
BUCKET_GCS_NAME=leyyo-test
```
### Notes
- `-external-url` makes its upload URLs carry the host port.

## firebird (firebirdsql/firebird:5)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile firebird up -d
docker compose -f test-containers/compose.yaml --profile firebird stop
docker compose -f test-containers/compose.yaml logs -f ly-firebird
docker exec -it ly-firebird isql -user leyyo -password 'Foobar123!!' localhost:leyyo_test.fdb
```
### Ports
- 33050: Firebird wire protocol (-> 3050 in the container)
### Urls
- [127.0.0.1:33050/leyyo_test.fdb](http://127.0.0.1:33050) -- Firebird (TCP, no web UI)
### Environments
- USERNAME: `leyyo` (and the fixed `SYSDBA`)
- PASSWORD: `Foobar123!!` (both)
- DATABASE: `leyyo_test.fdb` (UTF8, in `/var/lib/firebird/data`)
### Env
```dotenv
# sql-mono (SqlFirebirdConfig)
SQL_FIREBIRD_HOST=127.0.0.1
SQL_FIREBIRD_PORT=33050
SQL_FIREBIRD_DATABASE=leyyo_test.fdb
SQL_FIREBIRD_USER=leyyo
SQL_FIREBIRD_PASSWORD=Foobar123!!
```
### Notes
- Firebird 5, multi-arch (runs natively on arm64). The image creates the user and the database on the first start; the data stays in the volume `ly-firebird-data`.
- `DatabaseAccess = Restrict /var/lib/firebird/data` (`FIREBIRD_CONF_DatabaseAccess`) lets a client name the database without its folder (`leyyo_test.fdb`); without it the server answers with an I/O error.
- The server's wire encryption is on by default; the driver needs no TLS setting on loopback.

## firestore-emulator (gcr.io/google.com/cloudsdktool/google-cloud-cli:emulators)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile firestore-emulator up -d
docker compose -f test-containers/compose.yaml --profile firestore-emulator stop
docker compose -f test-containers/compose.yaml logs -f ly-firestore-emulator
```
### Ports
- 38180: Firestore emulator (-> 8080 in the container)
### Urls
- [127.0.0.1:38180](http://127.0.0.1:38180) -- Firestore emulator (gRPC and REST, no web UI)
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# document-mono (read by the Firestore client; alias of DOCUMENT_FIRESTORE_EMULATOR_HOST)
FIRESTORE_EMULATOR_HOST=127.0.0.1:38180
```
### Notes
- In memory only: a restart starts empty.

## ftp (delfer/alpine-ftp-server)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile ftp up -d
docker compose -f test-containers/compose.yaml --profile ftp stop
docker compose -f test-containers/compose.yaml logs -f ly-ftp

# once, after the first start: the tests' root folder
docker exec ly-ftp sh -c 'mkdir -p /ftp/leyyo/leyyo && chown leyyo /ftp/leyyo/leyyo'
```
### Ports
- 32121: FTP control (-> 21 in the container)
- 51000–51010: passive data ports (-> 51000–51010 in the container)
### Urls
- [127.0.0.1:32121](http://127.0.0.1:32121) -- FTP (not HTTP): `ftp://127.0.0.1:32121`
### Environments
- USERNAME: `leyyo`
- PASSWORD: `Foobar123!!`
- ROOT: `leyyo` (in `/ftp/leyyo`)
### Env
```dotenv
# legacy-mono
LEGACY_FTP_HOST=127.0.0.1
LEGACY_FTP_PORT=32121
LEGACY_FTP_USER=leyyo
LEGACY_FTP_PASSWORD=Foobar123!!
LEGACY_FTP_ROOT=leyyo
```
### Notes
- vsftpd, plain FTP, passive mode. The passive ports are the same inside and outside, since the server announces them.
- 51000–51010 lies in macOS's dynamic port range (49152–65535): if an outgoing connection holds it when the container starts, the start fails; start it again.
### Warning
- Needs a step once, after its first start (the commands marked "once" above); without it the tests have no root folder `leyyo`.

## garage (dxflrs/garage:v2.1.0)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile garage up -d
docker compose -f test-containers/compose.yaml --profile garage stop
docker compose -f test-containers/compose.yaml logs -f ly-garage

# once, after the first start: the layout (the node id from `status`), the key, the bucket
docker exec ly-garage /garage status
docker exec ly-garage /garage layout assign -z dc1 -c 1G <node id>
docker exec ly-garage /garage layout apply --version 1
docker exec ly-garage /garage key import --yes -n leyyo GK2906f9a4ea773e98d84e9d04 1320475ef66332e7c83328adad3292986adc21a0c5da819ee10232ed9e666219
docker exec ly-garage /garage bucket create leyyo-test
docker exec ly-garage /garage bucket allow --read --write --owner leyyo-test --key leyyo
```
### Ports
- 33900: S3 API (-> 3900 in the container)
- 33903: admin API (-> 3903 in the container)
### Urls
- [localhost:33900](http://localhost:33900) -- S3 API, region `garage`
- [localhost:33903/health](http://localhost:33903/health) -- admin API health
### Environments
- USERNAME (access key): `GK2906f9a4ea773e98d84e9d04` (key name `leyyo`)
- PASSWORD (secret key): `1320475ef66332e7c83328adad3292986adc21a0c5da819ee10232ed9e666219`
- REGION: `garage`
- BUCKET: `leyyo-test`
### Env
```dotenv
# bucket-mono
BUCKET_GARAGE_ENDPOINT=http://localhost:33900
BUCKET_GARAGE_REGION=garage
BUCKET_GARAGE_ACCESS_KEY_ID=GK2906f9a4ea773e98d84e9d04
BUCKET_GARAGE_SECRET_ACCESS_KEY=1320475ef66332e7c83328adad3292986adc21a0c5da819ee10232ed9e666219
BUCKET_GARAGE_NAME=leyyo-test
```
### Notes
- Config in `config/garage/garage.toml` (sqlite, replication 1, S3 on 3900, admin on 3903).
- Garage needs `GK` + 24 hex digits as the key id and a 64-digit secret, so `leyyo` / `Foobar123!!` can't be used (the key and secret are Garage's generated values): the key of Environments is imported with the name `leyyo`.
### Warning
- Needs a step once, after its first start (the commands marked "once" above); without it Garage has no layout, key or bucket and refuses every request.

## greenmail (greenmail/standalone:2.1.15)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile greenmail up -d
docker compose -f test-containers/compose.yaml --profile greenmail stop
docker compose -f test-containers/compose.yaml logs -f ly-greenmail
```
### Ports
- 33025: SMTP (-> 3025 in the container)
- 33143: IMAP (-> 3143 in the container)
- 33993: IMAPS (-> 3993 in the container)
### Urls
- [127.0.0.1:33025](http://127.0.0.1:33025) -- SMTP (TCP, not HTTP)
- [127.0.0.1:33143](http://127.0.0.1:33143) -- IMAP (TCP, not HTTP)
- [127.0.0.1:33993](http://127.0.0.1:33993) -- IMAPS (TLS, not HTTP)
### Environments
- USERNAME: `leyyo` (`leyyo@localhost`)
- PASSWORD: `Foobar123!!`
### Env
```dotenv
# legacy-mono (the tests relax TLS for the self-signed certificate)
LEGACY_IMAP_HOST=127.0.0.1
LEGACY_IMAP_PORT=33993
LEGACY_IMAP_SECURE=true
LEGACY_IMAP_USER=leyyo
LEGACY_IMAP_PASSWORD=Foobar123!!
```
### Notes
- SMTP, IMAP and IMAPS for `leyyo@localhost`; IMAPS has a self-signed certificate (the tests relax TLS).
- In memory only: a restart starts empty.

## gremlin (tinkerpop/gremlin-server:3.7.3)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile gremlin up -d
docker compose -f test-containers/compose.yaml --profile gremlin stop
docker compose -f test-containers/compose.yaml logs -f ly-gremlin
```
### Ports
- 38182: Gremlin over WebSocket (-> 8182 in the container)
### Urls
- [127.0.0.1:38182/gremlin](http://127.0.0.1:38182/gremlin) -- WebSocket (no web UI): `ws://127.0.0.1:38182/gremlin`
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# graphdb-mono
GRAPHDB_GREMLIN_URL=ws://127.0.0.1:38182/gremlin
```
### Notes
- Gremlin Server 3.7.3 with TinkerGraph.
- In memory only: a restart starts empty.

## gremlin-tx (tinkerpop/gremlin-server:3.7.3)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile gremlin-tx up -d
docker compose -f test-containers/compose.yaml --profile gremlin-tx stop
docker compose -f test-containers/compose.yaml logs -f ly-gremlin-tx
```
### Ports
- 38183: Gremlin over WebSocket (-> 8182 in the container)
### Urls
- [127.0.0.1:38183/gremlin](http://127.0.0.1:38183/gremlin) -- WebSocket (no web UI): `ws://127.0.0.1:38183/gremlin`
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# graphdb-mono
GRAPHDB_GREMLIN_TX_URL=ws://127.0.0.1:38183/gremlin
```
### Notes
- Gremlin Server 3.7.3 with TinkerTransactionGraph (transactions).
- In memory only: a restart starts empty.

## hbase (dajobe/hbase)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile hbase up -d
docker compose -f test-containers/compose.yaml --profile hbase stop
docker compose -f test-containers/compose.yaml logs -f ly-hbase
docker exec -it ly-hbase hbase shell
```
### Ports
- 38084: REST server (-> 8080 in the container)
- 46010: master web UI (-> 16010 in the container)
### Urls
- [127.0.0.1:38084](http://127.0.0.1:38084) -- REST server
- [localhost:46010](http://localhost:46010) -- master web UI
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# widecolumn-mono
WIDECOLUMN_HBASE_URL=http://127.0.0.1:38084
```
### Notes
- HBase with its REST server, amd64 (heavy: start it alone). It did not start on arm64 so far.

## influxdb (influxdb:3-core)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile influxdb up -d
docker compose -f test-containers/compose.yaml --profile influxdb stop
docker compose -f test-containers/compose.yaml logs -f ly-influxdb
docker exec -it ly-influxdb influxdb3 show databases
```
### Ports
- 38181: HTTP API (-> 8181 in the container)
### Urls
- [127.0.0.1:38181/health](http://127.0.0.1:38181/health) -- health
- [127.0.0.1:38181](http://127.0.0.1:38181) -- HTTP API (no web UI)
### Environments
- USERNAME: `<empty>`
- PASSWORD (token): any
- DATABASE: `leyyo`
### Env
```dotenv
# timeseries-mono
TIMESERIES_INFLUX_HOST=http://127.0.0.1:38181
TIMESERIES_INFLUX_DATABASE=leyyo
TIMESERIES_INFLUX_TOKEN=Foobar123!!
```
### Notes
- InfluxDB 3 Core without authentication: any token.

## kafka (apache/kafka:4.1.0)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile kafka up -d
docker compose -f test-containers/compose.yaml --profile kafka stop
docker compose -f test-containers/compose.yaml logs -f ly-kafka
docker exec -it ly-kafka /opt/kafka/bin/kafka-topics.sh --bootstrap-server ly-kafka:9092 --list
```
### Ports
- 39094: the external listener, advertised as `localhost:39094` (-> 9094 in the container)
### Urls
- [localhost:39094](http://localhost:39094) -- Kafka protocol (TCP, no web UI; see [kafka-ui](#kafka-ui-ghcriokafbatkafka-uilatest))
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# broker-mono, for running applications
BROKER_KAFKA_BROKERS=localhost:39094
```
### Notes
- KRaft, one node, PLAINTEXT; topics are not created automatically. Advertised as `localhost:39094` on the host and `ly-kafka:9092` inside the stack.
### Warning
- The Kafka of running applications: the tests never use it (they use [kafka-test](#kafka-test-apachekafka410)), so their events don't reach running apps.

## kafka-test (apache/kafka:4.1.0)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile kafka-test up -d
docker compose -f test-containers/compose.yaml --profile kafka-test stop
docker compose -f test-containers/compose.yaml logs -f ly-kafka-test
docker exec -it ly-kafka-test /opt/kafka/bin/kafka-topics.sh --bootstrap-server ly-kafka-test:9092 --list
```
### Ports
- 39095: the external listener, advertised as `localhost:39095` (-> 9094 in the container)
### Urls
- [localhost:39095](http://localhost:39095) -- Kafka protocol (TCP, no web UI)
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# broker-mono tests
BROKER_KAFKA_BROKERS=localhost:39095
```
### Notes
- KRaft, one node, PLAINTEXT; topics are not created automatically. Advertised as `localhost:39095` on the host and `ly-kafka-test:9092` inside the stack.

## kafka-ui (ghcr.io/kafbat/kafka-ui:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile kafka-ui up -d
docker compose -f test-containers/compose.yaml --profile kafka-ui stop
docker compose -f test-containers/compose.yaml logs -f ly-kafka-ui
```
### Ports
- 38080: web UI (-> 8080 in the container)
### Urls
- [localhost:38080](http://localhost:38080) -- Kafka UI
### Environments
- USERNAME: `leyyo`
- PASSWORD: `Foobar123!!`
### Env
```dotenv
# optional, in test-containers/.env of this stack (not a project's .env): the first cluster
# KAFKA_UI_BROKERS=ly-kafka:9092
# KAFKA_UI_CLUSTER_NAME=local
```
### Notes
- A tool for the developer; no project reads its keys.
- Clusters `local` (`ly-kafka`, or the brokers of `KAFKA_UI_BROKERS`) and `test` (`ly-kafka-test`).

## kibana (kibana:9.1.5)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile elasticsearch --profile kibana up -d
docker compose -f test-containers/compose.yaml --profile kibana stop
docker compose -f test-containers/compose.yaml logs -f ly-kibana
```
### Ports
- 35601: web UI and API (-> 5601 in the container)
### Urls
- [localhost:35601](http://localhost:35601) -- Kibana
- [localhost:35601/api/status](http://localhost:35601/api/status) -- status
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# nest-vs-leyyo-mono (the log topics): where the screenshots of a log search are taken
KIBANA_URL=http://localhost:35601
```
### Notes
- A tool for the developer on [elasticsearch](#elasticsearch-elasticsearch915) (`ly-elasticsearch:9200` on the stack's network); start both profiles. No sign-in, since Elasticsearch runs with security off.
- The same version as Elasticsearch, always: Kibana refuses a server of another version.
- Its first start takes about a minute (it writes its own indices into Elasticsearch); `api/status` answers `available` when it is ready. Heavy together with Elasticsearch (about 1.5 GB): stop both after the work.

## lambda (public.ecr.aws/lambda/nodejs:24)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile lambda up -d                     # the sample function of config/lambda
LY_LAMBDA_TASK=/path/to/built/function docker compose -f test-containers/compose.yaml --profile lambda up -d --force-recreate
docker compose -f test-containers/compose.yaml --profile lambda stop
docker compose -f test-containers/compose.yaml logs -f ly-lambda
curl -XPOST http://127.0.0.1:39070/2015-03-31/functions/function/invocations -d '{"rawPath":"/","requestContext":{"http":{"method":"GET"}}}'
```
### Ports
- 39070: the invoke endpoint of the runtime interface emulator (-> 8080 in the container)
### Urls
- [127.0.0.1:39070/2015-03-31/functions/function/invocations](http://127.0.0.1:39070/2015-03-31/functions/function/invocations) -- POST an event, get the function's result (no web UI)
### Environments
- No user or password: the emulator takes every invocation.
- `LY_LAMBDA_TASK`: the folder mounted as `/var/task` (the function), `config/lambda` when unset.
- `LY_LAMBDA_HANDLER`: the handler, `index.handler` when unset.
### Env
```dotenv
# server-mono (@leyyo/server-aws, the real run of server-462)
SERVER_AWS_LAMBDA_URL=http://127.0.0.1:39070/2015-03-31/functions/function/invocations
```
### Notes
- AWS Lambda's own Node.js 24 image (amd64 and arm64) with its runtime interface emulator: the function runs in Lambda's real runtime, as on AWS, without an account. One function per container; a new build needs `docker restart ly-lambda` (or `--force-recreate`), since the runtime keeps a loaded handler warm.
- Timeout 30 seconds and 512 MB, set through `AWS_LAMBDA_FUNCTION_TIMEOUT` and `AWS_LAMBDA_FUNCTION_MEMORY_SIZE` in compose.yaml.
- `NODE_ENV` is `test` (`LY_LAMBDA_NODE_ENV` changes it), so the routes of a test function that state no security answer; `production` closes them, as on AWS. The runtime sets `TZ=:/etc/localtime` (AWS sets `:UTC`); `@leyyo/core` 2.0.152 or later reads both.
- Its port, 39070, is its own, not a usual port plus 30000.

## ldap (lldap/lldap:stable)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile ldap up -d
docker compose -f test-containers/compose.yaml --profile ldap stop
docker compose -f test-containers/compose.yaml logs -f ly-ldap

# once, after the first start (again after changing the users): the test users
docker exec -e LLDAP_ADMIN_USERNAME=leyyo -e LLDAP_ADMIN_PASSWORD='Foobar123!!' ly-ldap /app/bootstrap.sh
```
### Ports
- 33890: LDAP (-> 3890 in the container)
- 47170: web UI (-> 17170 in the container)
### Urls
- [localhost:47170](http://localhost:47170) -- web UI
- [127.0.0.1:33890](http://127.0.0.1:33890) -- LDAP (TCP, not HTTP): `ldap://127.0.0.1:33890`
### Environments
- USERNAME: `leyyo` (bind DN `uid=leyyo,ou=people,dc=example,dc=com`)
- PASSWORD: `Foobar123!!`
- BASE DN: `dc=example,dc=com`
- TEST USERS: `ahmet`, `ali`, `ayse`, `can`, `elif`, `fatma`, `mehmet`, `zeynep` (`Foobar123!!`)
### Env
```dotenv
# legacy-mono (@leyyo/legacy-ldap; its tests use the test user ali)
LEGACY_LDAP_URL=ldap://127.0.0.1:33890
LEGACY_LDAP_BIND_DN=uid=leyyo,ou=people,dc=example,dc=com
LEGACY_LDAP_PASSWORD=Foobar123!!
LEGACY_LDAP_BASE_DN=dc=example,dc=com
```
### Notes
- lldap; the test users of `config/ldap/user-configs` all have the password `Foobar123!!`, the JWT secret is `Foobar123!!` too.
### Warning
- Needs a step once, after its first start (the commands marked "once" above); without it the test users don't exist. Run it again after changing the users.

## localstack (localstack/localstack:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile localstack up -d
docker compose -f test-containers/compose.yaml --profile localstack stop
docker compose -f test-containers/compose.yaml logs -f ly-localstack
docker exec -it ly-localstack awslocal sqs list-queues
docker exec -it ly-localstack awslocal kms list-keys
```
### Ports
- 34566: the AWS APIs (-> 4566 in the container)
### Urls
- [127.0.0.1:34566/_localstack/health](http://127.0.0.1:34566/_localstack/health) -- health
- [127.0.0.1:34566](http://127.0.0.1:34566) -- the AWS APIs (SNS, SQS, KMS)
### Environments
- USERNAME (access key): any
- PASSWORD (secret key): any
### Env
```dotenv
# optional, in test-containers/.env of this stack (not a project's .env): when the image asks for one
# LOCALSTACK_AUTH_TOKEN=

# broker-mono (SNS, SQS; AWS_ENDPOINT_URL and AWS_REGION are aliases)
BROKER_AWS_ENDPOINT=http://127.0.0.1:34566
BROKER_AWS_REGION=us-east-1

# queue-mono when LocalStack serves SQS
# QUEUE_AWS_ENDPOINT=http://127.0.0.1:34566
```
### Notes
- SNS, SQS and KMS (`SERVICES`); queue URLs by path, with the host port. Any access key and secret.
- KMS is there for protect-mono (`@leyyo/protect-aws`), which has no test against it yet: no project reads a KMS key of this server so far.
### Warning
- The image asks for an account (seen with 2026.10.6: without a token it stops at start with exit code 55, "License activation failed"): set `LOCALSTACK_AUTH_TOKEN` in `test-containers/.env`.
- A container made before 2026-12-23 has `SERVICES: sns,sqs` and serves no KMS: make it again (`docker compose -f test-containers/compose.yaml --profile localstack up -d --force-recreate`).

## manticore (manticoresearch/manticore:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile manticore up -d
docker compose -f test-containers/compose.yaml --profile manticore stop
docker compose -f test-containers/compose.yaml logs -f ly-manticore
docker exec -it ly-manticore mysql -h0 -P9306
```
### Ports
- 39308: HTTP API (-> 9308 in the container)
- 39306: SQL over the MySQL protocol (-> 9306 in the container)
### Urls
- [localhost:39308](http://localhost:39308) -- HTTP API (no web UI)
- [127.0.0.1:39306](http://127.0.0.1:39306) -- MySQL protocol (TCP, not HTTP)
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# search-mono
SEARCH_MANTICORE_URL=http://localhost:39308
```

## meilisearch (getmeili/meilisearch:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile meilisearch up -d
docker compose -f test-containers/compose.yaml --profile meilisearch stop
docker compose -f test-containers/compose.yaml logs -f ly-meilisearch
```
### Ports
- 37700: REST API and search preview (-> 7700 in the container)
### Urls
- [localhost:37700](http://localhost:37700) -- REST API and search preview
- [localhost:37700/health](http://localhost:37700/health) -- health
### Environments
- USERNAME: `<empty>`
- PASSWORD (master key): `Foobar123!!`
### Env
```dotenv
# search-mono
SEARCH_MEILI_URL=http://localhost:37700
SEARCH_MEILI_API_KEY=Foobar123!!
```

## memcached (memcached:1.6)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile memcached up -d
docker compose -f test-containers/compose.yaml --profile memcached stop
docker compose -f test-containers/compose.yaml logs -f ly-memcached
```
### Ports
- 41211: the memcached protocol (-> 11211 in the container)
### Urls
- [127.0.0.1:41211](http://127.0.0.1:41211) -- memcached (TCP, no web UI)
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# cache-mono (CacheMemcachedConfig)
CACHE_MEMCACHED_SERVER=127.0.0.1:41211
```
### Notes
- 64 MB.
- In memory only: a restart starts empty.

## memgraph (memgraph/memgraph:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile memgraph up -d
docker compose -f test-containers/compose.yaml --profile memgraph stop
docker compose -f test-containers/compose.yaml logs -f ly-memgraph
```
### Ports
- 37688: Bolt (-> 7687 in the container)
- 37444: log stream, WebSocket (-> 7444 in the container)
### Urls
- [127.0.0.1:37688](http://127.0.0.1:37688) -- Bolt (TCP, not HTTP): `bolt://127.0.0.1:37688`
- [127.0.0.1:37444](http://127.0.0.1:37444) -- log stream (WebSocket)
### Environments
- USERNAME: `leyyo`
- PASSWORD: `Foobar123!!`
### Env
```dotenv
# graphdb-mono
GRAPHDB_MEMGRAPH_URL=bolt://127.0.0.1:37688
GRAPHDB_MEMGRAPH_USER=leyyo
GRAPHDB_MEMGRAPH_PASSWORD=Foobar123!!
```
### Notes
- A named volume starts with the image's own `/etc/memgraph`, so no copy step is needed.

## milvus (milvusdb/milvus:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile milvus up -d
docker compose -f test-containers/compose.yaml --profile milvus stop
docker compose -f test-containers/compose.yaml logs -f ly-milvus
docker compose -f test-containers/compose.yaml logs -f ly-milvus-etcd
```
### Ports
- 49530: gRPC (-> 19530 in the container)
- 39091: health, metrics and web UI (-> 9091 in the container)
- `ly-milvus-etcd`: none (2379 inside the stack only)
### Urls
- [localhost:39091/webui/](http://localhost:39091/webui/) -- web UI
- [localhost:39091/healthz](http://localhost:39091/healthz) -- health
- [127.0.0.1:49530](http://127.0.0.1:49530) -- gRPC (not HTTP/1)
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# vector-mono
VECTOR_MILVUS_ADDRESS=127.0.0.1:49530
```
### Notes
- Milvus standalone with its metadata store in `ly-milvus-etcd` (quay.io/coreos/etcd:v3.5.25, no host port: 2379 inside the stack); local storage (no MinIO), authorization off. The `milvus` profile starts both.
- 49530 lies in macOS's dynamic port range (49152–65535): if an outgoing connection holds it when the container starts, the start fails; start it again.

## minio (pgsty/minio:RELEASE.2026-08-04T00-00-00Z)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile minio up -d
docker compose -f test-containers/compose.yaml --profile minio stop
docker compose -f test-containers/compose.yaml logs -f ly-minio
```
### Ports
- 39000: S3 API (-> 9000 in the container)
- 39001: console (-> 9001 in the container)
### Urls
- [localhost:39001](http://localhost:39001) -- console
- [localhost:39000](http://localhost:39000) -- S3 API
- [localhost:39000/minio/health/live](http://localhost:39000/minio/health/live) -- health
### Environments
- USERNAME (access key): `leyyo`
- PASSWORD (secret key): `Foobar123!!`
- BUCKETS: `leyyo-test` (bucket-mono), `leyyo-scanner-test` (scanner-mono)
### Env
```dotenv
# bucket-mono (the suite creates the bucket; the generic S3 driver's keys too)
BUCKET_MINIO_ENDPOINT=http://localhost:39000
BUCKET_MINIO_ACCESS_KEY_ID=leyyo
BUCKET_MINIO_SECRET_ACCESS_KEY=Foobar123!!
BUCKET_MINIO_NAME=leyyo-test
BUCKET_S3_ENDPOINT=http://localhost:39000
BUCKET_S3_ACCESS_KEY_ID=leyyo
BUCKET_S3_SECRET_ACCESS_KEY=Foobar123!!
BUCKET_S3_NAME=leyyo-test

# scanner-mono (the tests create the bucket)
SCANNER_AWS_ENDPOINT=http://localhost:39000
SCANNER_AWS_FORCE_PATH_STYLE=true
SCANNER_AWS_REGION=us-east-1
SCANNER_AWS_ACCESS_KEY_ID=leyyo
SCANNER_AWS_SECRET_ACCESS_KEY=Foobar123!!
SCANNER_AWS_BUCKET=leyyo-scanner-test
```
### Notes
- A community fork: MinIO's own images can no longer be pulled, and its later releases dropped the console's user, group and policy management, which this fork keeps (see [docs/development.md](docs/development.md#pinned-images)).
- The suites create their buckets.

## mongo (mongo:8)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile mongo up -d
docker compose -f test-containers/compose.yaml --profile mongo stop
docker compose -f test-containers/compose.yaml logs -f ly-mongo
docker exec -it ly-mongo mongosh leyyo_test
```
### Ports
- 57017: MongoDB (-> 27017 in the container)
### Urls
- [127.0.0.1:57017](http://127.0.0.1:57017) -- MongoDB wire protocol (TCP, no web UI): `mongodb://127.0.0.1:57017/?directConnection=true`
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
- DATABASE: `leyyo_test`
- REPLICA SET: `rs0`
### Env
```dotenv
# document-mono (DocumentMongodbConfig), entity-mono, orm-mono
DOCUMENT_MONGODB_URL=mongodb://127.0.0.1:57017/?directConnection=true
DOCUMENT_MONGODB_DATABASE=leyyo_test

# timeseries-mono (the URL is a secret, so it does not fall back; the database does)
TIMESERIES_MONGO_URL=mongodb://127.0.0.1:57017/?directConnection=true
MONGO_URL=mongodb://127.0.0.1:57017/leyyo_test?directConnection=true

# bucket-mono (BucketGridfsConfig)
BUCKET_GRIDFS_URL=mongodb://127.0.0.1:57017/?directConnection=true
BUCKET_GRIDFS_DATABASE=leyyo_test
```
### Notes
- A one-node replica set `rs0`; the health check initiates it on the first start.
- [errbit](#errbit-errbiterrbitlatest) keeps its data here, in the database `errbit`.
- 57017 lies in macOS's dynamic port range (49152–65535): if an outgoing connection holds it when the container starts, the start fails; start it again.

## mongo-atlas (mongodb/mongodb-atlas-local:8.0)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile mongo-atlas up -d
docker compose -f test-containers/compose.yaml --profile mongo-atlas stop
docker compose -f test-containers/compose.yaml logs -f ly-mongo-atlas
docker exec -it ly-mongo-atlas mongosh -u leyyo -p 'Foobar123!!' --authenticationDatabase admin leyyo_test
```
### Ports
- 57018: MongoDB (-> 27017 in the container)
### Urls
- [127.0.0.1:57018](http://127.0.0.1:57018) -- MongoDB wire protocol (TCP, no web UI): `mongodb://leyyo:Foobar123!!@127.0.0.1:57018/?directConnection=true&authSource=admin`
### Environments
- USERNAME: `leyyo`
- PASSWORD: `Foobar123!!`
- DATABASE: `leyyo_test` (users in `admin`)
### Env
```dotenv
# search-mono (Atlas Search)
SEARCH_MONGO_URL=mongodb://leyyo:Foobar123!!@127.0.0.1:57018/?directConnection=true&authSource=admin
SEARCH_MONGO_DATABASE=leyyo_test

# vector-mono
VECTOR_MONGO_URL=mongodb://leyyo:Foobar123!!@127.0.0.1:57018/?directConnection=true&authSource=admin
VECTOR_MONGO_DATABASE=leyyo_test
```
### Notes
- MongoDB Atlas Local: Atlas Search and Vector Search.
- 57018 lies in macOS's dynamic port range (49152–65535): if an outgoing connection holds it when the container starts, the start fails; start it again.

## mosquitto (eclipse-mosquitto:2)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile mosquitto up -d
docker compose -f test-containers/compose.yaml --profile mosquitto stop
docker compose -f test-containers/compose.yaml logs -f ly-mosquitto
docker exec -it ly-mosquitto mosquitto_sub -u leyyo -P 'Foobar123!!' -t '#' -v
```
### Ports
- 31883: MQTT (-> 1883 in the container)
### Urls
- [127.0.0.1:31883](http://127.0.0.1:31883) -- MQTT (TCP, no web UI): `mqtt://127.0.0.1:31883`
### Environments
- USERNAME: `leyyo`
- PASSWORD: `Foobar123!!`
### Env
```dotenv
# mqtt-mono
MQTT_JS_URL=mqtt://127.0.0.1:31883
MQTT_JS_USERNAME=leyyo
MQTT_JS_PASSWORD=Foobar123!!
MQTT_AWS_ENDPOINT=127.0.0.1
MQTT_AWS_PORT=31883
MQTT_AWS_AUTH=none
MQTT_AWS_USERNAME=leyyo
MQTT_AWS_PASSWORD=Foobar123!!
```
### Notes
- MQTT 5; config and the password file of `leyyo` in `config/mosquitto/`.

## mssql (mcr.microsoft.com/mssql/server:2025-latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile mssql up -d
docker compose -f test-containers/compose.yaml --profile mssql stop
docker compose -f test-containers/compose.yaml logs -f ly-mssql
docker exec -it ly-mssql /opt/mssql-tools18/bin/sqlcmd -C -S localhost -U sa -P 'Foobar123!!'
```
### Ports
- 31433: SQL Server, TDS (-> 1433 in the container)
### Urls
- [127.0.0.1:31433](http://127.0.0.1:31433) -- TDS (TCP, no web UI)
### Environments
- USERNAME: `sa` (fixed)
- PASSWORD: `Foobar123!!`
- DATABASE: `master` for sql-mono, `leyyo_test` for entity-mono
### Env
```dotenv
# sql-mono (SqlMssqlConfig), entity-mono
SQL_MSSQL_HOST=127.0.0.1
SQL_MSSQL_PORT=31433
SQL_MSSQL_DATABASE=master
SQL_MSSQL_USER=sa
SQL_MSSQL_PASSWORD=Foobar123!!
```
### Notes
- SQL Server 2025 Developer, amd64: emulated on Apple silicon, heavy (start it alone), limited to 2 GB.
- The health check creates the database `leyyo_test` once the server answers.

## mysql (mysql:8.4)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile mysql up -d
docker compose -f test-containers/compose.yaml --profile mysql stop
docker compose -f test-containers/compose.yaml logs -f ly-mysql
docker exec -it ly-mysql mysql -u root -p'Foobar123!!' leyyo_test
```
### Ports
- 33306: MySQL (-> 3306 in the container)
### Urls
- [127.0.0.1:33306](http://127.0.0.1:33306) -- MySQL protocol (TCP, no web UI)
### Environments
- USERNAME: `leyyo` (and the fixed `root`)
- PASSWORD: `Foobar123!!` (both users)
- DATABASE: `leyyo_test`
### Env
```dotenv
# sql-mono (SqlMysqlConfig), entity-mono
SQL_MYSQL_HOST=127.0.0.1
SQL_MYSQL_PORT=33306
SQL_MYSQL_DATABASE=leyyo_test
SQL_MYSQL_USER=root
SQL_MYSQL_PASSWORD=Foobar123!!
```

## nats (nats:2)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile nats up -d
docker compose -f test-containers/compose.yaml --profile nats stop
docker compose -f test-containers/compose.yaml logs -f ly-nats
curl http://localhost:38222/jsz
```
### Ports
- 44222: NATS clients (-> 4222 in the container)
- 38222: monitoring (-> 8222 in the container)
### Urls
- [localhost:38222](http://localhost:38222) -- monitoring
- [127.0.0.1:44222](http://127.0.0.1:44222) -- NATS protocol (TCP, not HTTP)
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# broker-mono, pubsub-mono
BROKER_NATS_SERVERS=127.0.0.1:44222
PUBSUB_NATS_SERVERS=127.0.0.1:44222
```
### Notes
- JetStream on, no authentication.

## neo4j (neo4j:5)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile neo4j up -d
docker compose -f test-containers/compose.yaml --profile neo4j stop
docker compose -f test-containers/compose.yaml logs -f ly-neo4j
docker exec -it ly-neo4j cypher-shell -u neo4j -p 'Foobar123!!'
```
### Ports
- 37474: browser and HTTP API (-> 7474 in the container)
- 37687: Bolt (-> 7687 in the container)
### Urls
- [localhost:37474](http://localhost:37474) -- Neo4j Browser
- [127.0.0.1:37687](http://127.0.0.1:37687) -- Bolt (TCP, not HTTP): `neo4j://127.0.0.1:37687`
### Environments
- USERNAME: `neo4j` (fixed)
- PASSWORD: `Foobar123!!`
### Env
```dotenv
# graphdb-mono
GRAPHDB_NEO4J_URL=neo4j://127.0.0.1:37687
GRAPHDB_NEO4J_USER=neo4j
GRAPHDB_NEO4J_PASSWORD=Foobar123!!
```
### Notes
- Neo4j 5 Community; the advertised addresses carry the host ports (`neo4j://` routes by them).

## ollama (ollama/ollama:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile ollama up -d
docker compose -f test-containers/compose.yaml --profile ollama stop
docker compose -f test-containers/compose.yaml logs -f ly-ollama

# once, after the first start: the models of the tests
docker exec ly-ollama ollama pull qwen2.5:1.5b
docker exec ly-ollama ollama pull all-minilm
# the chat model with 8 threads: with every vCPU of the Docker VM (the default) a token takes over a second
docker exec ly-ollama sh -c 'printf "FROM qwen2.5:1.5b\nPARAMETER num_thread 8\n" > /tmp/Modelfile && ollama create leyyo-test -f /tmp/Modelfile'
```
### Ports
- 41434: Ollama API (-> 11434 in the container)
### Urls
- [localhost:41434/api/tags](http://localhost:41434/api/tags) -- the pulled models
- [localhost:41434/v1](http://localhost:41434/v1) -- OpenAI-compatible API (no web UI)
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>` (the OpenAI driver sends `ollama` as its key)
- MODELS: `leyyo-test` (`qwen2.5:1.5b` with `num_thread 8`), `all-minilm` (embeddings)
### Env
```dotenv
# llm-mono (the Ollama driver, and the OpenAI driver at /v1)
LLM_OLLAMA_BASE_URL=http://localhost:41434
LLM_OLLAMA_MODEL=leyyo-test
LLM_OLLAMA_EMBEDDING_MODEL=all-minilm
LLM_OPENAI_BASE_URL=http://localhost:41434/v1
LLM_OPENAI_API_KEY=ollama
LLM_OPENAI_MODEL=leyyo-test
LLM_OPENAI_EMBEDDING_MODEL=all-minilm
```
### Warning
- Needs a step once, after its first start (the commands marked "once" above); without it the models of the tests are missing.

## opensearch (ly-opensearch:3.9.0)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile opensearch up -d
docker compose -f test-containers/compose.yaml --profile opensearch up -d --build ly-opensearch   # after changing its version
docker compose -f test-containers/compose.yaml --profile opensearch stop
docker compose -f test-containers/compose.yaml logs -f ly-opensearch
```
### Ports
- 39200: REST API (-> 9200 in the container)
### Urls
- [localhost:39200](http://localhost:39200) -- REST API
- [localhost:39200/_cluster/health](http://localhost:39200/_cluster/health) -- health
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# search-mono (the tests use their own index prefix)
SEARCH_OPEN_NODES=http://localhost:39200
```
### Notes
- Built here from `opensearchproject/opensearch:3.9.0` with `analysis-phonetic` (search-mono's Soundex); single node, security plugin off, 512 MB heap. After changing its version, rebuild it (the `--build` line).

## openssh (lscr.io/linuxserver/openssh-server:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile openssh up -d
docker compose -f test-containers/compose.yaml --profile openssh stop
docker compose -f test-containers/compose.yaml logs -f ly-openssh
ssh -p 32222 leyyo@127.0.0.1

# once, after the first start: the SFTP roots of the tests, made over SSH as leyyo
ssh -p 32222 leyyo@127.0.0.1 'mkdir -p leyyo-sftp leyyo-bucket'
# the host key fingerprint (the ED25519 line)
ssh-keyscan -p 32222 127.0.0.1 | ssh-keygen -lf -
```
### Ports
- 32222: SSH and SFTP (-> 2222 in the container)
### Urls
- [127.0.0.1:32222](http://127.0.0.1:32222) -- SSH and SFTP (TCP, not HTTP)
### Environments
- USERNAME: `leyyo`
- PASSWORD: `Foobar123!!`
- SFTP ROOTS: `leyyo-sftp` (legacy-mono), `leyyo-bucket` (bucket-mono)
### Env
```dotenv
# legacy-mono
LEGACY_SSH_HOST=127.0.0.1
LEGACY_SSH_PORT=32222
LEGACY_SSH_USER=leyyo
LEGACY_SSH_PASSWORD=Foobar123!!
LEGACY_SSH_HOST_FINGERPRINT=<SHA256:... of ly-openssh>
LEGACY_SFTP_HOST=127.0.0.1
LEGACY_SFTP_PORT=32222
LEGACY_SFTP_USER=leyyo
LEGACY_SFTP_PASSWORD=Foobar123!!
LEGACY_SFTP_ROOT=leyyo-sftp
LEGACY_SFTP_HOST_FINGERPRINT=<SHA256:... of ly-openssh>

# bucket-mono (the keys but the secrets fall back to LEGACY_SFTP_*)
BUCKET_SFTP_HOST=127.0.0.1
BUCKET_SFTP_PORT=32222
BUCKET_SFTP_USER=leyyo
BUCKET_SFTP_PASSWORD=Foobar123!!
BUCKET_SFTP_HOST_FINGERPRINT=<SHA256:... of ly-openssh>
BUCKET_SFTP_ROOT=leyyo-bucket
BUCKET_SFTP_NAME=suite
```
### Notes
- SSH and SFTP for `leyyo`.
### Warning
- The SSH host key is the container's own and stays while the volume `ly-openssh-config` is kept; a new volume makes a new key, and the `*_HOST_FINGERPRINT` values must be read again (the `ssh-keyscan` line), or the clients refuse the host.
- Needs a step once, after its first start (the commands marked "once" above); without it the SFTP roots `leyyo-sftp` and `leyyo-bucket` are missing.

## oracle (gvenzl/oracle-free:23-slim)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile oracle up -d
docker compose -f test-containers/compose.yaml --profile oracle stop
docker compose -f test-containers/compose.yaml logs -f ly-oracle
docker exec -it ly-oracle sqlplus 'leyyo/"Foobar123!!"@//localhost:1521/FREEPDB1'
```
### Ports
- 31521: Oracle Net listener (-> 1521 in the container)
### Urls
- [127.0.0.1:31521/FREEPDB1](http://127.0.0.1:31521) -- Oracle Net (TCP, no web UI)
### Environments
- USERNAME: `leyyo` (and the fixed `SYS`, `SYSTEM`)
- PASSWORD: `Foobar123!!` (all three)
- SERVICE: `FREEPDB1`
### Env
```dotenv
# sql-mono (SqlOracleConfig; thin mode without SQL_ORACLE_LIB_DIR); entity-mono uses SQL_ORACLE_USER=system (it creates and drops a user per run)
SQL_ORACLE_HOST=127.0.0.1
SQL_ORACLE_PORT=31521
SQL_ORACLE_DATABASE=FREEPDB1
SQL_ORACLE_USER=leyyo
SQL_ORACLE_PASSWORD=Foobar123!!
# optional, thick mode:
# SQL_ORACLE_LIB_DIR=/Users/samet/projects/instant-client
```
### Notes
- Oracle Database 23ai Free (heavy: start it alone). The driver runs in thin mode without `SQL_ORACLE_LIB_DIR`.
- `!` is not allowed in an unquoted Oracle password: sqlplus takes it in double quotes (`leyyo/"Foobar123!!"@...`, as above). The driver's `password` option takes it as it is.
- entity-mono uses `SQL_ORACLE_USER=system`: it creates and drops a user per run.

## pgvector (pgvector/pgvector:pg17)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile pgvector up -d
docker compose -f test-containers/compose.yaml --profile pgvector stop
docker compose -f test-containers/compose.yaml logs -f ly-pgvector
docker exec -it ly-pgvector psql -U leyyo -d leyyo_test
```
### Ports
- 35434: PostgreSQL (-> 5432 in the container)
### Urls
- [127.0.0.1:35434](http://127.0.0.1:35434) -- PostgreSQL wire protocol (TCP, no web UI)
### Environments
- USERNAME: `leyyo`
- PASSWORD: `Foobar123!!`
- DATABASE: `leyyo_test`
### Env
```dotenv
# vector-mono
VECTOR_POSTGRES_HOST=127.0.0.1
VECTOR_POSTGRES_PORT=35434
VECTOR_POSTGRES_DATABASE=leyyo_test
VECTOR_POSTGRES_USER=leyyo
VECTOR_POSTGRES_PASSWORD=Foobar123!!
```
### Notes
- PostgreSQL 17 with pgvector.

## pinot (apachepinot/pinot:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile pinot up -d
docker compose -f test-containers/compose.yaml --profile pinot stop
docker compose -f test-containers/compose.yaml logs -f ly-pinot
```
### Ports
- 39003: controller and web UI (-> 9000 in the container)
- 38099: broker (-> 8000 in the container)
### Urls
- [localhost:39003](http://localhost:39003) -- controller and web UI
- [localhost:38099](http://localhost:38099) -- broker
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# columnar-mono (the broker)
COLUMNAR_PINOT_URL=http://localhost:38099
```
### Notes
- The batch quick start (heavy: start it alone). A named volume starts with the image's own configs, so no copy step is needed.

## postgres (postgres:16-alpine)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile postgres up -d
docker compose -f test-containers/compose.yaml --profile postgres stop
docker compose -f test-containers/compose.yaml logs -f ly-postgres
docker exec -it ly-postgres psql -U leyyo -d leyyo_test
```
### Ports
- 35432: PostgreSQL (-> 5432 in the container)
### Urls
- [127.0.0.1:35432](http://127.0.0.1:35432) -- PostgreSQL wire protocol (TCP, no web UI)
### Environments
- USERNAME: `leyyo`
- PASSWORD: `Foobar123!!`
- DATABASE: `leyyo_test`
### Env
```dotenv
# SQL_POSTGRES_*: sql-mono and orm-mono (SqlPostgresConfig); entity-mono, scheduler-mono
SQL_POSTGRES_HOST=127.0.0.1
SQL_POSTGRES_PORT=35432
SQL_POSTGRES_DATABASE=leyyo_test
SQL_POSTGRES_USER=leyyo
SQL_POSTGRES_PASSWORD=Foobar123!!

# The keys of queue-mono (pg-boss), pubsub-mono and search-mono fall back to SQL_POSTGRES_*, the passwords do not
QUEUE_PGBOSS_PASSWORD=Foobar123!!
PUBSUB_POSTGRES_PASSWORD=Foobar123!!
SEARCH_POSTGRES_PASSWORD=Foobar123!!

# columnar-mono: Redshift's cluster mode against PostgreSQL (its own keys, no fallback)
COLUMNAR_REDSHIFT_HOST=127.0.0.1
COLUMNAR_REDSHIFT_PORT=35432
COLUMNAR_REDSHIFT_DATABASE=leyyo_test
COLUMNAR_REDSHIFT_USER=leyyo
COLUMNAR_REDSHIFT_PASSWORD=Foobar123!!
```

## pubsub-emulator (gcr.io/google.com/cloudsdktool/google-cloud-cli:emulators)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile pubsub-emulator up -d
docker compose -f test-containers/compose.yaml --profile pubsub-emulator stop
docker compose -f test-containers/compose.yaml logs -f ly-pubsub-emulator
```
### Ports
- 38085: Pub/Sub emulator (-> 8085 in the container)
### Urls
- [127.0.0.1:38085](http://127.0.0.1:38085) -- Pub/Sub emulator (gRPC and REST, no web UI)
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
- PROJECT: `leyyo`
### Env
```dotenv
# broker-mono (PUBSUB_EMULATOR_HOST is an alias)
BROKER_GCP_EMULATOR_HOST=127.0.0.1:38085
```
### Notes
- Project `leyyo`.

## qdrant (qdrant/qdrant:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile qdrant up -d
docker compose -f test-containers/compose.yaml --profile qdrant stop
docker compose -f test-containers/compose.yaml logs -f ly-qdrant
```
### Ports
- 36333: REST API and web UI (-> 6333 in the container)
- 36334: gRPC (-> 6334 in the container)
### Urls
- [127.0.0.1:36333/dashboard](http://127.0.0.1:36333/dashboard) -- web UI
- [127.0.0.1:36333](http://127.0.0.1:36333) -- REST API
- [127.0.0.1:36334](http://127.0.0.1:36334) -- gRPC (not HTTP/1)
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# vector-mono
VECTOR_QDRANT_URL=http://127.0.0.1:36333
```

## questdb (questdb/questdb:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile questdb up -d
docker compose -f test-containers/compose.yaml --profile questdb stop
docker compose -f test-containers/compose.yaml logs -f ly-questdb
```
### Ports
- 39002: web console and REST API (-> 9000 in the container)
- 38812: PostgreSQL wire (-> 8812 in the container)
- 39009: InfluxDB line protocol (-> 9009 in the container)
### Urls
- [127.0.0.1:39002](http://127.0.0.1:39002) -- web console and REST API
- [127.0.0.1:38812](http://127.0.0.1:38812) -- PostgreSQL wire protocol (TCP, not HTTP)
- [127.0.0.1:39009](http://127.0.0.1:39009) -- InfluxDB line protocol (TCP, not HTTP)
### Environments
- USERNAME: `leyyo` (PostgreSQL wire)
- PASSWORD: `Foobar123!!` (PostgreSQL wire)
### Env
```dotenv
# timeseries-mono
TIMESERIES_QUEST_HOST=127.0.0.1
TIMESERIES_QUEST_HTTP_PORT=39002
TIMESERIES_QUEST_PG_PORT=38812
TIMESERIES_QUEST_USER=leyyo
TIMESERIES_QUEST_PASSWORD=Foobar123!!
```
### Notes
- The user and password are those of the PostgreSQL wire; HTTP has no login.

## rabbitmq (rabbitmq:4-management)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile rabbitmq up -d
docker compose -f test-containers/compose.yaml --profile rabbitmq stop
docker compose -f test-containers/compose.yaml logs -f ly-rabbitmq
docker exec -it ly-rabbitmq rabbitmqctl list_queues
```
### Ports
- 35672: AMQP (-> 5672 in the container)
- 45672: management UI and API (-> 15672 in the container)
### Urls
- [localhost:45672](http://localhost:45672) -- management UI
- [127.0.0.1:35672](http://127.0.0.1:35672) -- AMQP (TCP, not HTTP): `amqp://leyyo:Foobar123!!@127.0.0.1:35672`
### Environments
- USERNAME: `leyyo`
- PASSWORD: `Foobar123!!`
### Env
```dotenv
# broker-mono
BROKER_RABBITMQ_URL=amqp://leyyo:Foobar123!!@127.0.0.1:35672
BROKER_RABBITMQ_MANAGEMENT_URL=http://127.0.0.1:45672
```

## redis (redis:8)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile redis up -d
docker compose -f test-containers/compose.yaml --profile redis stop
docker compose -f test-containers/compose.yaml logs -f ly-redis
docker exec -it ly-redis redis-cli --user leyyo --pass 'Foobar123!!'
```
### Ports
- 36379: Redis (-> 6379 in the container)
### Urls
- [127.0.0.1:36379](http://127.0.0.1:36379) -- RESP (TCP, no web UI; see [redis-insight](#redis-insight-redisredisinsightlatest)): `redis://leyyo:Foobar123!!@127.0.0.1:36379`
### Environments
- USERNAME: `leyyo`
- PASSWORD: `Foobar123!!` (also the default user's)
### Env
```dotenv
# cache-mono (CacheRedisConfig, CacheIoredisConfig)
CACHE_REDIS_URL=redis://leyyo:Foobar123!!@127.0.0.1:36379
CACHE_IOREDIS_URL=redis://leyyo:Foobar123!!@127.0.0.1:36379

# queue-mono (BullMQ; also cqrs-mono)
QUEUE_BULLMQ_URL=redis://leyyo:Foobar123!!@127.0.0.1:36379/1

# pubsub-mono
PUBSUB_REDIS_URL=redis://leyyo:Foobar123!!@127.0.0.1:36379

# timeseries-mono (RedisTimeSeries of Redis 8)
TIMESERIES_REDIS_URL=redis://leyyo:Foobar123!!@127.0.0.1:36379/2

# search-mono
SEARCH_REDIS_URL=redis://leyyo:Foobar123!!@127.0.0.1:36379

# vector-mono
VECTOR_REDIS_URL=redis://leyyo:Foobar123!!@127.0.0.1:36379
```
### Notes
- AOF on; the user `leyyo` and the default user's password are both `Foobar123!!`.

## redis-cluster (grokzen/redis-cluster:7.0.10)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile redis-cluster up -d
docker compose -f test-containers/compose.yaml --profile redis-cluster stop
docker compose -f test-containers/compose.yaml logs -f ly-redis-cluster
docker exec -it ly-redis-cluster redis-cli -c -p 47000
```
### Ports
- 47000: node 1 (-> 47000 in the container)
- 47001: node 2 (-> 47001 in the container)
- 47002: node 3 (-> 47002 in the container)
- 47003: node 4 (-> 47003 in the container)
- 47004: node 5 (-> 47004 in the container)
- 47005: node 6 (-> 47005 in the container)
### Urls
- [127.0.0.1:47000](http://127.0.0.1:47000) -- RESP, cluster mode (TCP, no web UI): `redis://127.0.0.1:47000`
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# cache-mono's cluster topology, queue-mono's BullMQ on a cluster; the timeseries-mono and pubsub-mono tests of the refusal of a cluster
CACHE_REDIS_CLUSTER_URL=redis://127.0.0.1:47000
CACHE_IOREDIS_CLUSTER_URL=redis://127.0.0.1:47000
QUEUE_BULLMQ_CLUSTER_URL=redis://127.0.0.1:47000
```
### Notes
- Six nodes (3 primaries, 3 replicas) in one container, amd64. `INITIAL_PORT` makes the nodes listen on and announce the host ports; AOF and RDB are off (`config/redis-cluster/redis-cluster.tmpl`).
- In memory only: every start builds a fresh, empty cluster.

## redis-insight (redis/redisinsight:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile redis-insight up -d
docker compose -f test-containers/compose.yaml --profile redis-insight stop
docker compose -f test-containers/compose.yaml logs -f ly-redis-insight
```
### Ports
- 35540: web UI (-> 5540 in the container)
### Urls
- [localhost:35540](http://localhost:35540) -- Redis Insight
### Environments
- USERNAME: `<empty>` (no login)
- PASSWORD: `<empty>`
### Env
```dotenv
# optional, in test-containers/.env of this stack (not a project's .env): optional; the defaults reach ly-redis
# RI_REDIS_HOST=ly-redis
# RI_REDIS_PORT=6379
# RI_REDIS_ALIAS=ly-redis
# RI_REDIS_USERNAME=leyyo
# RI_REDIS_PASSWORD=Foobar123!!
```
### Notes
- A tool for the developer; no project reads its keys.
- Connected to `ly-redis`, or to the Redis of `RI_REDIS_HOST` in `test-containers/.env`.

## redis-sentinel (redis:8)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile redis-sentinel up -d
docker compose -f test-containers/compose.yaml --profile redis-sentinel stop
docker compose -f test-containers/compose.yaml logs -f ly-redis-sentinel
docker exec -it ly-redis-sentinel redis-cli -p 56379 --pass 'Foobar123!!' sentinel get-master-addr-by-name mymaster   # which server is the primary
docker exec -it ly-redis-sentinel redis-cli -p 56379 --pass 'Foobar123!!' sentinel failover mymaster                  # a planned failover
docker exec -it ly-redis-sentinel redis-cli -p 36380 --user leyyo --pass 'Foobar123!!' shutdown nosave now force      # an unplanned one, when 36380 is the primary
```
### Ports
- 36380: Redis, the primary at the start (-> 36380 in the container)
- 36381: Redis, its replica at the start (-> 36381 in the container)
- 56379: sentinel 1 (-> 56379 in the container)
- 56380: sentinel 2 (-> 56380 in the container)
- 56381: sentinel 3 (-> 56381 in the container)
### Urls
- [127.0.0.1:56379](http://127.0.0.1:56379), [127.0.0.1:56380](http://127.0.0.1:56380), [127.0.0.1:56381](http://127.0.0.1:56381) -- the sentinels (RESP over TCP, no web UI)
- [127.0.0.1:36380](http://127.0.0.1:36380), [127.0.0.1:36381](http://127.0.0.1:36381) -- the two servers (RESP over TCP, no web UI): `redis://leyyo:Foobar123!!@127.0.0.1:36380`
### Environments
- USERNAME: `leyyo` (the servers; the sentinels have no user)
- PASSWORD: `Foobar123!!` (the servers, their default user and the sentinels)
- MASTER NAME: `mymaster`
### Env
```dotenv
# mqtt-mono (the clustered broker of @leyyo/mqtt-aedes-redis over a failover); the URL gives the user and the password
CACHE_IOREDIS_SENTINEL_URL=redis://leyyo:Foobar123!!@127.0.0.1:36380
CACHE_IOREDIS_SENTINELS=127.0.0.1:56379,127.0.0.1:56380,127.0.0.1:56381
CACHE_IOREDIS_SENTINEL_NAME=mymaster
```
### Notes
- A primary, a replica and three sentinels (quorum 2) in one container (`config/redis-sentinel/start.sh`), at most 256 MB. In memory only: every start builds a fresh, empty set with 36380 as the primary.
- One container, because the sentinels tell a client the address they use themselves: every process listens inside on its host port and announces `127.0.0.1`, so the address is right on the host and in the container, also after a failover, and a client needs no `natMap`.
- The sentinels take a server for lost after 2 seconds without an answer. An ended server is started again when the sentinels have promoted the other one, as its replica; an ended sentinel after a second.
- After `sentinel failover` the old primary stays writable for about ten seconds, until the sentinels make it a replica; a client that does not listen to the sentinels loses what it writes there.
- 56379–56381 fall in macOS's dynamic range (49152–65535): when a start fails with "address already in use", a program of the Mac has the port for the moment.
### Warning
- Only for clients on the host: another container of the stack would be told `127.0.0.1`, which is itself.
- A test that fails the primary over disturbs every other user of the container; run one such suite at a time.

## redpanda (redpandadata/redpanda:v26.2.7)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile redpanda up -d
docker compose -f test-containers/compose.yaml --profile redpanda stop
docker compose -f test-containers/compose.yaml logs -f ly-redpanda
docker exec -it ly-redpanda rpk cluster info
```
### Ports
- 49092: the external Kafka listener, advertised as `localhost:49092` (-> 19092 in the container)
### Urls
- [localhost:49092](http://localhost:49092) -- Kafka protocol (TCP, no web UI)
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# the Kafka driver's suite of broker-mono against Redpanda
BROKER_KAFKA_BROKERS=localhost:49092
```
### Notes
- Dev-container mode; topics are not created automatically.
### Warning
- In memory only (on a volume of Docker Desktop it stops at start): a restart starts empty.

## schema-registry (apicurio/apicurio-registry:3.4)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile schema-registry up -d
docker compose -f test-containers/compose.yaml --profile schema-registry stop
docker compose -f test-containers/compose.yaml logs -f ly-schema-registry
curl http://127.0.0.1:38089/apis/ccompat/v7/subjects
```
### Ports
- 38089: REST APIs and web UI (-> 8080 in the container; 38080 is `ly-kafka-ui`'s)
### Urls
- [localhost:38089](http://localhost:38089) -- web UI
- [127.0.0.1:38089/apis/ccompat/v7](http://127.0.0.1:38089/apis/ccompat/v7/subjects) -- the Confluent Schema Registry API (`/subjects`, `/schemas/ids/{id}`, `/compatibility`, `/config`)
- [127.0.0.1:38089/apis/registry/v3](http://127.0.0.1:38089/apis/registry/v3/system/info) -- Apicurio's own API
- [127.0.0.1:38089/health/ready](http://127.0.0.1:38089/health/ready) -- health
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# broker-mono (@leyyo/broker-schema-registry); its tests make subjects of their own and delete them
BROKER_SCHEMA_REGISTRY_URL=http://127.0.0.1:38089/apis/ccompat/v7
```
### Notes
- Apicurio Registry 3.4, which also serves the Confluent Schema Registry API (v7) below `/apis/ccompat/v7`; it needs no Kafka. No authentication. Light (about 400 MB).
- The compatibility of a subject is `NONE` until it is set (`PUT /config/{subject}`); Confluent's own registry starts with `BACKWARD`.
- The image declares no volume.
### Warning
- In memory only: a restart starts empty, and the schema ids start at 1 again, so a message that carries an id of before the restart names another schema or none.

## scylla (scylladb/scylla:6.2)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile scylla up -d
docker compose -f test-containers/compose.yaml --profile scylla stop
docker compose -f test-containers/compose.yaml logs -f ly-scylla
docker exec -it ly-scylla cqlsh
```
### Ports
- 39042: CQL (-> 9042 in the container)
### Urls
- [127.0.0.1:39042](http://127.0.0.1:39042) -- CQL native protocol (TCP, no web UI)
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
- DATA CENTER: `datacenter1`
- KEYSPACE: `leyyo_test` (created when missing)
### Env
```dotenv
# widecolumn-mono
WIDECOLUMN_CASSANDRA_CONTACT_POINTS=127.0.0.1:39042
WIDECOLUMN_CASSANDRA_LOCAL_DATA_CENTER=datacenter1
WIDECOLUMN_CASSANDRA_KEYSPACE=leyyo_test
```
### Notes
- ScyllaDB 6.2 (Cassandra protocol), no authentication; one core, 400 MB, developer mode. The keyspace is created when missing.

## seaweedfs (chrislusf/seaweedfs:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile seaweedfs up -d
docker compose -f test-containers/compose.yaml --profile seaweedfs stop
docker compose -f test-containers/compose.yaml logs -f ly-seaweedfs
```
### Ports
- 38333: S3 API (-> 8333 in the container)
- 39333: master and web UI (-> 9333 in the container)
### Urls
- [localhost:39333](http://localhost:39333) -- master web UI
- [localhost:38333](http://localhost:38333) -- S3 API
### Environments
- USERNAME (access key): `leyyo`
- PASSWORD (secret key): `Foobar123!!`
- BUCKET: `leyyo-test`
### Env
```dotenv
# bucket-mono
BUCKET_SEAWEEDFS_ENDPOINT=http://localhost:38333
BUCKET_SEAWEEDFS_ACCESS_KEY_ID=leyyo
BUCKET_SEAWEEDFS_SECRET_ACCESS_KEY=Foobar123!!
BUCKET_SEAWEEDFS_NAME=leyyo-test
```
### Notes
- The S3 gateway's identities are in `config/seaweedfs/s3.json` (`leyyo`).

## solr (solr:9)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile solr up -d
docker compose -f test-containers/compose.yaml --profile solr stop
docker compose -f test-containers/compose.yaml logs -f ly-solr
```
### Ports
- 38983: admin UI and API (-> 8983 in the container)
### Urls
- [localhost:38983/solr](http://localhost:38983/solr) -- admin UI and API
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# search-mono
SEARCH_SOLR_URL=http://localhost:38983/solr
```
### Notes
- SolrCloud with embedded ZooKeeper.

## spanner-emulator (gcr.io/cloud-spanner-emulator/emulator:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile spanner-emulator up -d
docker compose -f test-containers/compose.yaml --profile spanner-emulator stop
docker compose -f test-containers/compose.yaml logs -f ly-spanner-emulator
```
### Ports
- 39011: gRPC (-> 9010 in the container)
- 39020: REST (-> 9020 in the container)
### Urls
- [127.0.0.1:39020](http://127.0.0.1:39020) -- REST API
- [127.0.0.1:39011](http://127.0.0.1:39011) -- gRPC (not HTTP/1)
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
- INSTANCE / DATABASE: the suite creates `leyyo/suite/suite`
### Env
```dotenv
# newsql-mono
SPANNER_EMULATOR_HOST=127.0.0.1:39011
```
### Notes
- The suite creates `leyyo/suite/suite`.
- In memory only: a restart starts empty.

## temporal (temporalio/temporal:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile temporal up -d
docker compose -f test-containers/compose.yaml --profile temporal stop
docker compose -f test-containers/compose.yaml logs -f ly-temporal
```
Once, before the first start: the image runs as user `temporal` (1000), a new volume belongs to
root, and the server then stops with "unable to create SQLite admin DB".
```bash
docker run --rm -v ly-temporal-data:/data alpine chown 1000:1000 /data
```
### Ports
- 47233: frontend, gRPC (-> 7233 in the container)
- 48233: web UI (-> 8233 in the container)
### Urls
- [localhost:48233](http://localhost:48233) -- web UI
- [127.0.0.1:47233](http://127.0.0.1:47233) -- gRPC (not HTTP/1)
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
- NAMESPACE: `default`
### Env
```dotenv
# flow-mono (saga-temporal)
FLOW_TEMPORAL_ADDRESS=127.0.0.1:47233
FLOW_TEMPORAL_NAMESPACE=default
```
### Notes
- The Temporal CLI's development server (server, SQLite, web UI); namespace `default`.

## tidb (pingcap/tidb:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile tidb up -d
docker compose -f test-containers/compose.yaml --profile tidb stop
docker compose -f test-containers/compose.yaml logs -f ly-tidb
mysql -h 127.0.0.1 -P 34000 -u root test   # a local MySQL client; the image has none
```
### Ports
- 34000: SQL, MySQL protocol (-> 4000 in the container)
- 40080: status API (-> 10080 in the container)
### Urls
- [localhost:40080/status](http://localhost:40080/status) -- status API
- [127.0.0.1:34000](http://127.0.0.1:34000) -- MySQL protocol (TCP, no web UI)
### Environments
- USERNAME: `root` (fixed)
- PASSWORD: `<empty>`
- DATABASE: `test`
### Env
```dotenv
# newsql-mono
NEWSQL_TIDB_HOST=127.0.0.1
NEWSQL_TIDB_PORT=34000
NEWSQL_TIDB_DATABASE=test
NEWSQL_TIDB_USER=root
```
### Notes
- The image has no SQL client: use a local MySQL client.

## timescale (timescale/timescaledb:latest-pg17)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile timescale up -d
docker compose -f test-containers/compose.yaml --profile timescale stop
docker compose -f test-containers/compose.yaml logs -f ly-timescale
docker exec -it ly-timescale psql -U leyyo -d leyyo_test
```
### Ports
- 35435: PostgreSQL (-> 5432 in the container)
### Urls
- [127.0.0.1:35435](http://127.0.0.1:35435) -- PostgreSQL wire protocol (TCP, no web UI)
### Environments
- USERNAME: `leyyo`
- PASSWORD: `Foobar123!!`
- DATABASE: `leyyo_test`
### Env
```dotenv
# timeseries-mono
TIMESERIES_POSTGRES_HOST=127.0.0.1
TIMESERIES_POSTGRES_PORT=35435
TIMESERIES_POSTGRES_DATABASE=leyyo_test
TIMESERIES_POSTGRES_USER=leyyo
TIMESERIES_POSTGRES_PASSWORD=Foobar123!!
```
### Notes
- TimescaleDB on PostgreSQL 17.

## twemproxy (malexer/twemproxy:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile redis --profile twemproxy up -d
docker compose -f test-containers/compose.yaml --profile twemproxy stop
docker compose -f test-containers/compose.yaml logs -f ly-twemproxy
docker exec -it ly-redis redis-cli -h ly-twemproxy -p 22121 -a 'Foobar123!!'
```
### Ports
- 52121: the proxy, RESP (-> 22121 in the container)
### Urls
- [127.0.0.1:52121](http://127.0.0.1:52121) -- RESP (TCP, no web UI): `redis://:Foobar123!!@127.0.0.1:52121`
### Environments
- USERNAME: `<empty>` (Twemproxy takes no user name)
- PASSWORD: `Foobar123!!`
### Env
```dotenv
# cache-mono's proxy topology; the timeseries-mono and pubsub-mono tests of the refusal of a proxy
CACHE_REDIS_PROXY_URL=redis://:Foobar123!!@127.0.0.1:52121
CACHE_IOREDIS_PROXY_URL=redis://:Foobar123!!@127.0.0.1:52121
```
### Notes
- Twemproxy in front of `ly-redis`: two shards, one server, `redis_auth` (`config/twemproxy/nutcracker.conf`); amd64. It takes a password only, no user name.
- 52121 lies in macOS's dynamic port range (49152–65535): if an outgoing connection holds it when the container starts, the start fails; start it again.
### Warning
- Needs `ly-redis`: start the `redis` profile too, or every command fails.

## typesense (typesense/typesense:29.0)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile typesense up -d
docker compose -f test-containers/compose.yaml --profile typesense stop
docker compose -f test-containers/compose.yaml logs -f ly-typesense
```
### Ports
- 38108: REST API (-> 8108 in the container)
### Urls
- [localhost:38108/health](http://localhost:38108/health) -- health
- [localhost:38108](http://localhost:38108) -- REST API (no web UI)
### Environments
- USERNAME: `<empty>`
- PASSWORD (API key): `Foobar123!!`
### Env
```dotenv
# search-mono
SEARCH_TYPESENSE_NODES=http://localhost:38108
SEARCH_TYPESENSE_API_KEY=Foobar123!!
```

## upstash (hiett/serverless-redis-http:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile redis --profile upstash up -d
docker compose -f test-containers/compose.yaml --profile upstash stop
docker compose -f test-containers/compose.yaml logs -f ly-upstash
curl -s -X POST http://127.0.0.1:38079 -H 'Content-Type: application/json' -H 'Authorization: Bearer leyyo-upstash-token' -d '["PING"]'
```
### Ports
- 38079: the REST API of Upstash Redis (-> 80 in the container)
### Urls
- [127.0.0.1:38079](http://127.0.0.1:38079) -- REST API (no web UI), `POST` with a JSON command, `/pipeline`, `/multi-exec`
### Environments
- TOKEN: `leyyo-upstash-token`
### Env
```dotenv
# cache-mono's @leyyo/cache-upstash
CACHE_UPSTASH_URL=http://127.0.0.1:38079
CACHE_UPSTASH_TOKEN=leyyo-upstash-token
```
### Notes
- serverless-redis-http (SRH): the REST API of Upstash Redis in front of `ly-redis`, so `@upstash/redis` runs without an Upstash account. Its keys are those of `ly-redis` (database 0).
- `SRH_CONNECTION_STRING` holds the password of `ly-redis` as it is: SRH does not decode `%21`.
### Warning
- Needs `ly-redis`: start the `redis` profile too, or every command fails with "Unable to connect to the Redis server".

## vault (hashicorp/vault:2.2)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile vault up -d
docker compose -f test-containers/compose.yaml --profile vault stop
docker compose -f test-containers/compose.yaml logs -f ly-vault
docker exec -it ly-vault vault read transit/keys/leyyo
```
### Ports
- 38201: HTTP API and web UI (-> 8200 in the container; 38200 is `ly-apm-server`'s)
### Urls
- [127.0.0.1:38201/ui](http://127.0.0.1:38201/ui) -- web UI (sign in with the token)
- [127.0.0.1:38201/v1/sys/health](http://127.0.0.1:38201/v1/sys/health) -- health
- [127.0.0.1:38201/v1/transit](http://127.0.0.1:38201/v1/transit) -- the transit engine (`X-Vault-Token`)
### Environments
- USERNAME: `<empty>` (token only)
- PASSWORD (root token): `Foobar123!!`
- TRANSIT MOUNT: `transit`
- TRANSIT KEY: `leyyo` (`aes256-gcm96`)
### Env
```dotenv
# protect-mono (@leyyo/protect-vault); read by its tests only, which make and delete transit keys of their own
PROTECT_VAULT_URL=http://127.0.0.1:38201
PROTECT_VAULT_TOKEN=Foobar123!!
# app-mono (@leyyo/app-config-vault); read by its tests only, which write secrets, mounts, policies and tokens of their own and delete them
APP_VAULT_URL=http://127.0.0.1:38201
APP_VAULT_TOKEN=Foobar123!!
```
### Notes
- HashiCorp Vault 2.2 in dev mode: unsealed, plain HTTP, the root token fixed. Light (about 150 MB).
- Every start enables the transit engine at `transit` and makes the key `leyyo`, so no one-time step is needed.
- The image's `/vault/file` and `/vault/logs` are given `ly-vault-file` and `ly-vault-logs`, so no anonymous volume is created; dev mode writes nothing there.
### Warning
- In memory only: a restart starts empty, with a new key `leyyo`, and what the old one encrypted can't be opened any more.

## victoria-metrics (victoriametrics/victoria-metrics:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile victoria-metrics up -d
docker compose -f test-containers/compose.yaml --profile victoria-metrics stop
docker compose -f test-containers/compose.yaml logs -f ly-victoria-metrics
```
### Ports
- 38428: HTTP API and web UI (-> 8428 in the container)
### Urls
- [127.0.0.1:38428/vmui](http://127.0.0.1:38428/vmui) -- web UI
- [127.0.0.1:38428](http://127.0.0.1:38428) -- HTTP API
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# timeseries-mono
TIMESERIES_VICTORIA_URL=http://127.0.0.1:38428
```
### Notes
- Single node, a retention of 100 years (the suite writes points of 2026-01-01).

## weaviate (cr.weaviate.io/semitechnologies/weaviate:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile weaviate up -d
docker compose -f test-containers/compose.yaml --profile weaviate stop
docker compose -f test-containers/compose.yaml logs -f ly-weaviate
```
### Ports
- 38082: REST and GraphQL (-> 8080 in the container)
- 30051: gRPC (-> 50051 in the container; the one exception to "+30000": 50051 + 30000 is past 65535)
### Urls
- [127.0.0.1:38082/v1/.well-known/ready](http://127.0.0.1:38082/v1/.well-known/ready) -- health
- [127.0.0.1:38082](http://127.0.0.1:38082) -- REST and GraphQL (no web UI)
- [127.0.0.1:30051](http://127.0.0.1:30051) -- gRPC (not HTTP/1)
### Environments
- USERNAME: `<empty>`
- PASSWORD: `<empty>`
### Env
```dotenv
# vector-mono
VECTOR_WEAVIATE_HTTP_HOST=127.0.0.1
VECTOR_WEAVIATE_HTTP_PORT=38082
VECTOR_WEAVIATE_GRPC_PORT=30051
```
### Notes
- No vectorizer module, anonymous access. Its gRPC host port is the one exception to "+30000": 50051 + 30000 is past 65535, so it is 30051.

## yugabyte (yugabytedb/yugabyte:latest)
### Commands
```bash
docker compose -f test-containers/compose.yaml --profile yugabyte up -d
docker compose -f test-containers/compose.yaml --profile yugabyte stop
docker compose -f test-containers/compose.yaml logs -f ly-yugabyte
docker exec -it ly-yugabyte sh -c 'bin/ysqlsh -h $(hostname) -U yugabyte'
```
### Ports
- 35433: YSQL, PostgreSQL wire (-> 5433 in the container)
- 45433: yugabyted web UI (-> 15433 in the container)
### Urls
- [localhost:45433](http://localhost:45433) -- yugabyted web UI
- [127.0.0.1:35433](http://127.0.0.1:35433) -- PostgreSQL wire protocol (TCP, no web UI)
### Environments
- USERNAME: `yugabyte` (fixed)
- PASSWORD: `<empty>`
- DATABASE: `yugabyte`
### Env
```dotenv
# newsql-mono
NEWSQL_YUGABYTEDB_HOST=127.0.0.1
NEWSQL_YUGABYTEDB_PORT=35433
NEWSQL_YUGABYTEDB_DATABASE=yugabyte
NEWSQL_YUGABYTEDB_USER=yugabyte
```
### Notes
- Runs as root: the image's own user (`yugabyte`, uid 10001) can't write the volumes, whose mount
  points Docker creates as root; as that user it stops at start with
  `PermissionError /home/yugabyte/yb_data/conf`.
- Data in `ly-yugabyte-data`; the image's `/mnt/disk0` (cores) and `/mnt/disk1` are given
  `ly-yugabyte-disk0` and `ly-yugabyte-disk1`, so no anonymous volume is created.
