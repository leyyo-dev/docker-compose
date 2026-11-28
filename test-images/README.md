# test-images

The leyyo catalog of test containers: every server that a leyyo project runs or tests against, as a service of [compose.yaml](compose.yaml). Leyyo projects use these `ly-*` containers; samet-it and impala keep the `my-*` containers of the global catalog (`~/projects/manage/docker/README.md`). A server missing here is used from the global catalog until it is added.

[docs/values.md](docs/values.md) · [docs/development.md](docs/development.md)

## Rules

- **Names.** Every service, container, volume and image built here starts with `ly-`; the compose project is `ly`. Each service has a profile named after it without `ly-` (`ly-postgres` -> `postgres`); `ly-milvus` and `ly-milvus-etcd` share `milvus`.
- **Ports.** The host port of a `ly-*` container is the host port of the server's `my-*` container plus **30000** (`my-postgres` 5432 -> `ly-postgres` 35432, `my-couchbase` 11210 -> 41210). So the `ly-*` ports never collide with a port of the global catalog nor with the local ports of applications (4200–4299, 6006, 7100–7299), and a `ly-*` container runs next to the `my-*` container of the same server. The one exception: `ly-weaviate`'s gRPC port, 50051 + 30000 is past 65535, is **30051**. A few ports (49530, 51000–57018) fall in macOS's dynamic range (49152–65535); if one is taken by an outgoing connection when the container starts, start it again.
- **Announced ports.** Servers that tell their clients where to connect are told the host port: Kafka and Redpanda (advertised listeners), the Redis cluster (`INITIAL_PORT`), FTP (passive ports), Couchbase (alternate address, `network=external`), Neo4j (advertised Bolt address), ElasticMQ and LocalStack (queue URLs), fake-gcs (`-external-url`).
- **Users.** `yelmer` / `Fener77!!` wherever they can be set; a fixed user is named. A server whose tests run without authentication runs without it here too.
- **Versions.** The global catalog's version of each server.
- **Data.** Named volumes `ly-<name>-data` (`ly-<name>-<part>` for several paths). A server marked "in memory" has none, and a restart starts it empty.
- **Heavy ones** (`ly-mssql`, `ly-oracle`, `ly-cosmos`, `ly-pinot`, `ly-ceph`, `ly-hbase` and the other amd64 images): start one at a time and stop it after its tests.

## Commands

All commands run in this folder.

```bash
docker compose --profile postgres up -d                       # one server
docker compose --profile postgres --profile redis up -d       # several
docker compose --profile postgres stop                        # stop it, keep the container
docker compose ps                                             # what runs
docker compose config -q                                      # check the file (npm run check)
cp .env.example .env                                          # optional: profiles started by `docker compose up -d`
docker volume rm ly-postgres-data                             # after `docker compose rm`: start empty
```

## Servers

| Service | Profile | Image | User / password | Host -> container |
| --- | --- | --- | --- | --- |
| ly-couchbase | couchbase | couchbase/server:8.0.3 | yelmer / Fener77!! | 38091-38097 -> 8091-8097, 41210 -> 11210 |
| ly-redis | redis | redis:8 | yelmer / Fener77!! | 36379 -> 6379 |
| ly-redis-insight | redis-insight | redis/redisinsight:latest | none (UI) | 35540 -> 5540 |
| ly-redis-cluster | redis-cluster | grokzen/redis-cluster:7.0.10 (amd64) | none | 47000-47005 -> 47000-47005 |
| ly-twemproxy | twemproxy | malexer/twemproxy:latest (amd64) | password Fener77!! | 52121 -> 22121 |
| ly-memcached | memcached | memcached:1.6 | none | 41211 -> 11211 |
| ly-kafka | kafka | apache/kafka:4.1.0 | none | 39094 -> 9094 |
| ly-kafka-test | kafka-test | apache/kafka:4.1.0 | none | 39095 -> 9094 |
| ly-kafka-ui | kafka-ui | ghcr.io/kafbat/kafka-ui:latest | yelmer / Fener77!! | 38080 -> 8080 |
| ly-redpanda | redpanda | redpandadata/redpanda:v26.2.7 | none | 49092 -> 19092 |
| ly-postgres | postgres | postgres:16-alpine | yelmer / Fener77!! | 35432 -> 5432 |
| ly-mysql | mysql | mysql:8.4 | yelmer / Fener77!! (root / Fener77!!) | 33306 -> 3306 |
| ly-mssql | mssql | mcr.microsoft.com/mssql/server:2025-latest (amd64) | sa (fixed) / Fener77!! | 31433 -> 1433 |
| ly-oracle | oracle | gvenzl/oracle-free:23-slim | yelmer / Fener77!! (SYS, SYSTEM) | 31521 -> 1521 |
| ly-cockroach | cockroach | cockroachdb/cockroach:latest | root (fixed), no password | 56257 -> 26257, 38090 -> 8080 |
| ly-yugabyte | yugabyte | yugabytedb/yugabyte:latest | yugabyte (fixed), no password | 35433 -> 5433, 45433 -> 15433 |
| ly-tidb | tidb | pingcap/tidb:latest | root (fixed), no password | 34000 -> 4000, 40080 -> 10080 |
| ly-spanner-emulator | spanner-emulator | gcr.io/cloud-spanner-emulator/emulator:latest | none | 39011 -> 9010, 39020 -> 9020 |
| ly-mongo | mongo | mongo:8 | none | 57017 -> 27017 |
| ly-mongo-atlas | mongo-atlas | mongodb/mongodb-atlas-local:8.0 | yelmer / Fener77!! | 57018 -> 27017 |
| ly-dynamodb | dynamodb | amazon/dynamodb-local:latest | any key | 38001 -> 8000 |
| ly-firestore-emulator | firestore-emulator | gcr.io/google.com/cloudsdktool/google-cloud-cli:emulators | none | 38180 -> 8080 |
| ly-cosmos | cosmos | mcr.microsoft.com/cosmosdb/linux/azure-cosmos-emulator:vnext-preview | fixed key | 38081 -> 8081, 31234 -> 1234 |
| ly-scylla | scylla | scylladb/scylla:6.2 | none | 39042 -> 9042 |
| ly-bigtable-emulator | bigtable-emulator | gcr.io/google.com/cloudsdktool/google-cloud-cli:emulators | none | 38086 -> 8086 |
| ly-hbase | hbase | dajobe/hbase (amd64) | none | 38084 -> 8080, 46010 -> 16010 |
| ly-azurite | azurite | mcr.microsoft.com/azure-storage/azurite | devstoreaccount1, fixed key | 40000-40002 -> 10000-10002 |
| ly-clickhouse | clickhouse | clickhouse/clickhouse-server:25.8 | yelmer / Fener77!! | 38123 -> 8123, 39010 -> 9000 |
| ly-bigquery-emulator | bigquery-emulator | ghcr.io/goccy/bigquery-emulator:latest | none | 39050 -> 9050, 39060 -> 9060 |
| ly-pinot | pinot | apachepinot/pinot:latest | none | 39003 -> 9000, 38099 -> 8000 |
| ly-influxdb | influxdb | influxdb:3-core | none (any token) | 38181 -> 8181 |
| ly-timescale | timescale | timescale/timescaledb:latest-pg17 | yelmer / Fener77!! | 35435 -> 5432 |
| ly-questdb | questdb | questdb/questdb:latest | yelmer / Fener77!! (PG wire) | 39002 -> 9000, 38812 -> 8812, 39009 -> 9009 |
| ly-victoria-metrics | victoria-metrics | victoriametrics/victoria-metrics:latest | none | 38428 -> 8428 |
| ly-opensearch | opensearch | ly-opensearch:3.9.0 (built here) | none | 39200 -> 9200 |
| ly-elasticsearch | elasticsearch | elasticsearch:9.1.5 | none | 39201 -> 9200 |
| ly-meilisearch | meilisearch | getmeili/meilisearch:latest | master key Fener77!! | 37700 -> 7700 |
| ly-typesense | typesense | typesense/typesense:29.0 | API key Fener77!! | 38108 -> 8108 |
| ly-manticore | manticore | manticoresearch/manticore:latest | none | 39308 -> 9308, 39306 -> 9306 |
| ly-solr | solr | solr:9 | none | 38983 -> 8983 |
| ly-qdrant | qdrant | qdrant/qdrant:latest | none | 36333 -> 6333, 36334 -> 6334 |
| ly-chroma | chroma | chromadb/chroma:latest | none | 38000 -> 8000 |
| ly-pgvector | pgvector | pgvector/pgvector:pg17 | yelmer / Fener77!! | 35434 -> 5432 |
| ly-weaviate | weaviate | cr.weaviate.io/semitechnologies/weaviate:latest | none | 38082 -> 8080, 30051 -> 50051 |
| ly-milvus-etcd | milvus | quay.io/coreos/etcd:v3.5.25 | none | none (2379 inside the stack) |
| ly-milvus | milvus | milvusdb/milvus:latest | none | 49530 -> 19530, 39091 -> 9091 |
| ly-neo4j | neo4j | neo4j:5 | neo4j (fixed) / Fener77!! | 37474 -> 7474, 37687 -> 7687 |
| ly-memgraph | memgraph | memgraph/memgraph:latest | yelmer / Fener77!! | 37688 -> 7687, 37444 -> 7444 |
| ly-dgraph | dgraph | dgraph/standalone:latest | none | 38083 -> 8080, 39080 -> 9080 |
| ly-arangodb | arangodb | arangodb:3.12 | root (fixed) / Fener77!! | 38529 -> 8529 |
| ly-arcadedb | arcadedb | arcadedata/arcadedb:latest | root (fixed) / Fener77!! | 32480 -> 2480, 32424 -> 2424 |
| ly-gremlin | gremlin | tinkerpop/gremlin-server:3.7.3 | none | 38182 -> 8182 |
| ly-gremlin-tx | gremlin-tx | tinkerpop/gremlin-server:3.7.3 | none | 38183 -> 8182 |
| ly-minio | minio | pgsty/minio:RELEASE.2026-08-04T00-00-00Z | yelmer / Fener77!! | 39000 -> 9000, 39001 -> 9001 |
| ly-fake-gcs | fake-gcs | fsouza/fake-gcs-server:latest | none | 34443 -> 4443 |
| ly-garage | garage | dxflrs/garage:v2.1.0 | key below | 33900 -> 3900, 33903 -> 3903 |
| ly-seaweedfs | seaweedfs | chrislusf/seaweedfs:latest | yelmer / Fener77!! | 38333 -> 8333, 39333 -> 9333 |
| ly-ceph | ceph | quay.io/ceph/demo:latest (amd64) | yelmer / Fener77!! | 38088 -> 8080 |
| ly-rabbitmq | rabbitmq | rabbitmq:4-management | yelmer / Fener77!! | 35672 -> 5672, 45672 -> 15672 |
| ly-nats | nats | nats:2 | none | 44222 -> 4222, 38222 -> 8222 |
| ly-elasticmq | elasticmq | softwaremill/elasticmq-native:latest | any key | 39324 -> 9324, 39325 -> 9325 |
| ly-localstack | localstack | localstack/localstack:latest | any key | 34566 -> 4566 |
| ly-pubsub-emulator | pubsub-emulator | gcr.io/google.com/cloudsdktool/google-cloud-cli:emulators | none | 38085 -> 8085 |
| ly-mosquitto | mosquitto | eclipse-mosquitto:2 | yelmer / Fener77!! | 31883 -> 1883 |
| ly-temporal | temporal | temporalio/temporal:latest | none | 47233 -> 7233, 48233 -> 8233 |
| ly-ollama | ollama | ollama/ollama:latest | none | 41434 -> 11434 |
| ly-aspire-dashboard | aspire-dashboard | mcr.microsoft.com/dotnet/aspire-dashboard:13.6.5 | none | 48888 -> 18888, 48889 -> 18889, 48890 -> 18890 |
| ly-ldap | ldap | lldap/lldap:stable | yelmer / Fener77!! | 33890 -> 3890, 47170 -> 17170 |
| ly-openssh | openssh | lscr.io/linuxserver/openssh-server:latest | yelmer / Fener77!! | 32222 -> 2222 |
| ly-ftp | ftp | delfer/alpine-ftp-server | yelmer / Fener77!! | 32121 -> 21, 51000-51010 -> 51000-51010 |
| ly-greenmail | greenmail | greenmail/standalone:2.1.15 | yelmer / Fener77!! | 33025 -> 3025, 33143 -> 3143, 33993 -> 3993 |
| ly-clamav | clamav | clamav/clamav-debian:1.5 | none | 33310 -> 3310 |

Not here: `my-verdaccio` (the shared npm registry of every org, not a test server: `publish:verdaccio` keeps `localhost:4873`), `my-druid` (several containers from Druid's own compose file; the global catalog pulls only the image), `my-memcached-test` (samet-it only), and the servers of the global catalog's "No local image" list.

## One-time setup

Most servers set themselves up: Couchbase creates its cluster and the buckets `leyyo` and `leyyo_test` on start, `ly-mongo`'s health check initiates the replica set, `ly-mssql`'s health check creates `leyyo_test`, and named volumes start with the image's own files (Pinot, Memgraph and ArcadeDB need no copy step). These need a step once, after their first start:

```bash
# ly-garage: layout, the key imported as yelmer, the bucket (the node id from `status`)
docker exec ly-garage /garage status
docker exec ly-garage /garage layout assign -z dc1 -c 1G <node id>
docker exec ly-garage /garage layout apply --version 1
docker exec ly-garage /garage key import --yes -n yelmer GK2906f9a4ea773e98d84e9d04 1320475ef66332e7c83328adad3292986adc21a0c5da819ee10232ed9e666219
docker exec ly-garage /garage bucket create leyyo-test
docker exec ly-garage /garage bucket allow --read --write --owner leyyo-test --key yelmer

# ly-ollama: the models of the tests
docker exec ly-ollama ollama pull qwen2.5:1.5b
docker exec ly-ollama ollama pull all-minilm

# ly-ldap: the test users of config/ldap/user-configs (again after changing them)
docker exec -e LLDAP_ADMIN_USERNAME=yelmer -e 'LLDAP_ADMIN_PASSWORD=Fener77!!' ly-ldap /app/bootstrap.sh

# ly-openssh: the SFTP roots of the tests, made over SSH as yelmer
ssh -p 32222 yelmer@127.0.0.1 'mkdir -p leyyo-sftp leyyo-bucket'

# ly-ftp: the tests' root folder
docker exec ly-ftp sh -c 'mkdir -p /ftp/yelmer/leyyo && chown yelmer /ftp/yelmer/leyyo'
```

## Env

The values a leyyo project's env file (`.env`, `.env.test`) needs for each container, grouped by server. Hosts are `127.0.0.1` where the global catalog has it (`localhost` may resolve to `::1`).

### Couchbase

The SDK must use the alternate address (the host ports): `network=external` in the connection string.

```dotenv
# document-mono (DocumentCouchbaseConfig); entity-mono
DOCUMENT_COUCHBASE_URL=couchbase://127.0.0.1:41210?network=external
DOCUMENT_COUCHBASE_USERNAME=yelmer
DOCUMENT_COUCHBASE_PASSWORD=Fener77!!
DOCUMENT_COUCHBASE_BUCKET=leyyo_test
# vector-mono (the other keys fall back to DOCUMENT_COUCHBASE_*)
VECTOR_COUCHBASE_PASSWORD=Fener77!!
# search-mono (the other keys fall back to DOCUMENT_COUCHBASE_*, the password does not)
SEARCH_COUCHBASE_PASSWORD=Fener77!!
```

### Redis, Redis cluster, Twemproxy, Memcached

```dotenv
# cache-mono (CacheRedisConfig, CacheIoredisConfig)
CACHE_REDIS_URL=redis://yelmer:Fener77!!@127.0.0.1:36379
CACHE_IOREDIS_URL=redis://yelmer:Fener77!!@127.0.0.1:36379
# queue-mono (BullMQ; also cqrs-mono)
QUEUE_BULLMQ_URL=redis://yelmer:Fener77!!@127.0.0.1:36379/1
# pubsub-mono
PUBSUB_REDIS_URL=redis://yelmer:Fener77!!@127.0.0.1:36379
# timeseries-mono (RedisTimeSeries of Redis 8)
TIMESERIES_REDIS_URL=redis://yelmer:Fener77!!@127.0.0.1:36379/2
# search-mono
SEARCH_REDIS_URL=redis://yelmer:Fener77!!@127.0.0.1:36379
# vector-mono
VECTOR_REDIS_URL=redis://yelmer:Fener77!!@127.0.0.1:36379

# ly-redis-cluster: cache-mono's cluster topology, queue-mono's BullMQ on a cluster;
# timeseries-mono and pubsub-mono tests of the refusal of a cluster
CACHE_REDIS_CLUSTER_URL=redis://127.0.0.1:47000
CACHE_IOREDIS_CLUSTER_URL=redis://127.0.0.1:47000
QUEUE_BULLMQ_CLUSTER_URL=redis://127.0.0.1:47000

# ly-twemproxy (needs ly-redis): cache-mono's proxy topology; timeseries-mono and pubsub-mono
# tests of the refusal of a proxy
CACHE_REDIS_PROXY_URL=redis://:Fener77!!@127.0.0.1:52121
CACHE_IOREDIS_PROXY_URL=redis://:Fener77!!@127.0.0.1:52121

# ly-memcached: cache-mono (CacheMemcachedConfig)
CACHE_MEMCACHED_SERVER=127.0.0.1:41211
```

Redis Insight: <http://localhost:35540>, connected to `ly-redis` (or to `RI_REDIS_HOST` of `.env`).

### Kafka and Redpanda

```dotenv
# broker-mono tests: ly-kafka-test
BROKER_KAFKA_BROKERS=localhost:39095
# ly-kafka, for running applications (never the tests)
# BROKER_KAFKA_BROKERS=localhost:39094
# the Kafka driver's suite against ly-redpanda
# BROKER_KAFKA_BROKERS=localhost:49092
```

Kafka UI: <http://localhost:38080> (yelmer / Fener77!!), clusters `local` (ly-kafka) and `test` (ly-kafka-test).

### PostgreSQL, MySQL, SQL Server, Oracle

```dotenv
# ly-postgres: sql-mono and orm-mono (SqlPostgresConfig); entity-mono, scheduler-mono
SQL_POSTGRES_HOST=127.0.0.1
SQL_POSTGRES_PORT=35432
SQL_POSTGRES_DATABASE=leyyo_test
SQL_POSTGRES_USER=yelmer
SQL_POSTGRES_PASSWORD=Fener77!!
# the other keys fall back to SQL_POSTGRES_*, the passwords do not
QUEUE_PGBOSS_PASSWORD=Fener77!!
PUBSUB_POSTGRES_PASSWORD=Fener77!!
SEARCH_POSTGRES_PASSWORD=Fener77!!
# columnar-mono: Redshift's cluster mode against PostgreSQL (its own keys, no fallback)
COLUMNAR_REDSHIFT_HOST=127.0.0.1
COLUMNAR_REDSHIFT_PORT=35432
COLUMNAR_REDSHIFT_DATABASE=leyyo_test
COLUMNAR_REDSHIFT_USER=yelmer
COLUMNAR_REDSHIFT_PASSWORD=Fener77!!

# ly-mysql: sql-mono (SqlMysqlConfig), entity-mono
SQL_MYSQL_HOST=127.0.0.1
SQL_MYSQL_PORT=33306
SQL_MYSQL_DATABASE=leyyo_test
SQL_MYSQL_USER=root
SQL_MYSQL_PASSWORD=Fener77!!

# ly-mssql: sql-mono (SqlMssqlConfig; database master), entity-mono (leyyo_test)
SQL_MSSQL_HOST=127.0.0.1
SQL_MSSQL_PORT=31433
SQL_MSSQL_DATABASE=master
SQL_MSSQL_USER=sa
SQL_MSSQL_PASSWORD=Fener77!!

# ly-oracle: sql-mono (SqlOracleConfig; thin mode without SQL_ORACLE_LIB_DIR); entity-mono uses
# SQL_ORACLE_USER=system (it creates and drops a user per run)
SQL_ORACLE_HOST=127.0.0.1
SQL_ORACLE_PORT=31521
SQL_ORACLE_DATABASE=FREEPDB1
SQL_ORACLE_USER=yelmer
SQL_ORACLE_PASSWORD=Fener77!!
# SQL_ORACLE_LIB_DIR=/Users/samet/projects/instant-client
```

### NewSQL

```dotenv
# ly-cockroach (--insecure, no password)
NEWSQL_COCKROACHDB_HOST=127.0.0.1
NEWSQL_COCKROACHDB_PORT=56257
NEWSQL_COCKROACHDB_DATABASE=defaultdb
NEWSQL_COCKROACHDB_USER=root
# ly-yugabyte (no password)
NEWSQL_YUGABYTEDB_HOST=127.0.0.1
NEWSQL_YUGABYTEDB_PORT=35433
NEWSQL_YUGABYTEDB_DATABASE=yugabyte
NEWSQL_YUGABYTEDB_USER=yugabyte
# ly-tidb (no password)
NEWSQL_TIDB_HOST=127.0.0.1
NEWSQL_TIDB_PORT=34000
NEWSQL_TIDB_DATABASE=test
NEWSQL_TIDB_USER=root
# ly-spanner-emulator (the suite creates leyyo/suite/suite)
SPANNER_EMULATOR_HOST=127.0.0.1:39011
```

### Document databases

```dotenv
# ly-mongo: document-mono (DocumentMongodbConfig), entity-mono, orm-mono
DOCUMENT_MONGODB_URL=mongodb://127.0.0.1:57017/?directConnection=true
DOCUMENT_MONGODB_DATABASE=leyyo_test
# timeseries-mono (the URL is a secret, so it does not fall back; the database does)
TIMESERIES_MONGO_URL=mongodb://127.0.0.1:57017/?directConnection=true
MONGO_URL=mongodb://127.0.0.1:57017/leyyo_test?directConnection=true
# bucket-mono (BucketGridfsConfig)
BUCKET_GRIDFS_URL=mongodb://127.0.0.1:57017/?directConnection=true
BUCKET_GRIDFS_DATABASE=leyyo_test

# ly-mongo-atlas: search-mono (Atlas Search), vector-mono
SEARCH_MONGO_URL=mongodb://yelmer:Fener77!!@127.0.0.1:57018/?directConnection=true&authSource=admin
SEARCH_MONGO_DATABASE=leyyo_test
VECTOR_MONGO_URL=mongodb://yelmer:Fener77!!@127.0.0.1:57018/?directConnection=true&authSource=admin
VECTOR_MONGO_DATABASE=leyyo_test

# ly-dynamodb: document-mono (DocumentDynamodbConfig), entity-mono
DOCUMENT_DYNAMODB_ENDPOINT=http://127.0.0.1:38001

# ly-firestore-emulator: read by the Firestore client; alias of DOCUMENT_FIRESTORE_EMULATOR_HOST
FIRESTORE_EMULATOR_HOST=127.0.0.1:38180

# ly-cosmos: document-mono (DocumentCosmosConfig), entity-mono; the emulator's fixed key
DOCUMENT_COSMOS_ENDPOINT=http://localhost:38081
DOCUMENT_COSMOS_KEY=C2y6yDjf5/R+ob0N8A7Cgv30VRDJIWEHLM+4QDU5DE2nQ9nDuVTqobD4b8mGGyPMbIZnqyMsEcaGQy67XIw/Jw==
DOCUMENT_COSMOS_DATABASE=leyyo_test
```

The Cosmos SDK may follow the endpoint the emulator announces (port 8081); if it does, turn endpoint discovery off in the client (`connectionPolicy.enableEndpointDiscovery: false`).

### Wide-column stores and Azurite

`UseDevelopmentStorage=true` means Azurite's own ports (10000–10002), so the projects give the full connection string of `ly-azurite`, with the fixed well-known account and key.

```dotenv
# ly-scylla: widecolumn-mono (the keyspace is created when missing)
WIDECOLUMN_CASSANDRA_CONTACT_POINTS=127.0.0.1:39042
WIDECOLUMN_CASSANDRA_LOCAL_DATA_CENTER=datacenter1
WIDECOLUMN_CASSANDRA_KEYSPACE=leyyo_test
# ly-bigtable-emulator (any project and instance)
WIDECOLUMN_BIGTABLE_API_ENDPOINT=localhost:38086
WIDECOLUMN_BIGTABLE_PROJECT_ID=leyyo
WIDECOLUMN_BIGTABLE_INSTANCE_ID=leyyo-test
# ly-hbase
WIDECOLUMN_HBASE_URL=http://127.0.0.1:38084

# ly-azurite: widecolumn-mono (table), bucket-mono (blob), scanner-mono (blob index tags)
WIDECOLUMN_AZURE_CONNECTION_STRING=DefaultEndpointsProtocol=http;AccountName=devstoreaccount1;AccountKey=Eby8vdM02xNOcqFlqUwJPLlmEtlCDXJ1OUzFT50uSRZ6IFsuFq2UVErCz4I6tq/K1SZFPTOtr/KBHBeksoGMGw==;BlobEndpoint=http://127.0.0.1:40000/devstoreaccount1;QueueEndpoint=http://127.0.0.1:40001/devstoreaccount1;TableEndpoint=http://127.0.0.1:40002/devstoreaccount1;
BUCKET_AZURE_CONNECTION_STRING=DefaultEndpointsProtocol=http;AccountName=devstoreaccount1;AccountKey=Eby8vdM02xNOcqFlqUwJPLlmEtlCDXJ1OUzFT50uSRZ6IFsuFq2UVErCz4I6tq/K1SZFPTOtr/KBHBeksoGMGw==;BlobEndpoint=http://127.0.0.1:40000/devstoreaccount1;QueueEndpoint=http://127.0.0.1:40001/devstoreaccount1;TableEndpoint=http://127.0.0.1:40002/devstoreaccount1;
BUCKET_AZURE_NAME=leyyo-test
SCANNER_AZURE_CONNECTION_STRING=DefaultEndpointsProtocol=http;AccountName=devstoreaccount1;AccountKey=Eby8vdM02xNOcqFlqUwJPLlmEtlCDXJ1OUzFT50uSRZ6IFsuFq2UVErCz4I6tq/K1SZFPTOtr/KBHBeksoGMGw==;BlobEndpoint=http://127.0.0.1:40000/devstoreaccount1;QueueEndpoint=http://127.0.0.1:40001/devstoreaccount1;TableEndpoint=http://127.0.0.1:40002/devstoreaccount1;
SCANNER_AZURE_CONTAINER=leyyo-scanner-test
```

### Columnar and time series

```dotenv
# ly-clickhouse: columnar-mono
COLUMNAR_CLICKHOUSE_URL=http://localhost:38123
COLUMNAR_CLICKHOUSE_USER=yelmer
COLUMNAR_CLICKHOUSE_PASSWORD=Fener77!!
COLUMNAR_CLICKHOUSE_DATABASE=leyyo
# ly-bigquery-emulator: columnar-mono
COLUMNAR_BIGQUERY_API_ENDPOINT=http://localhost:39050
COLUMNAR_BIGQUERY_PROJECT_ID=leyyo
COLUMNAR_BIGQUERY_DATASET=suite
# ly-pinot: columnar-mono (the broker)
COLUMNAR_PINOT_URL=http://localhost:38099

# ly-influxdb: timeseries-mono (any token without auth)
TIMESERIES_INFLUX_HOST=http://127.0.0.1:38181
TIMESERIES_INFLUX_DATABASE=leyyo
TIMESERIES_INFLUX_TOKEN=Fener77!!
# ly-timescale: timeseries-mono
TIMESERIES_POSTGRES_HOST=127.0.0.1
TIMESERIES_POSTGRES_PORT=35435
TIMESERIES_POSTGRES_DATABASE=leyyo_test
TIMESERIES_POSTGRES_USER=yelmer
TIMESERIES_POSTGRES_PASSWORD=Fener77!!
# ly-questdb: timeseries-mono
TIMESERIES_QUEST_HOST=127.0.0.1
TIMESERIES_QUEST_HTTP_PORT=39002
TIMESERIES_QUEST_PG_PORT=38812
TIMESERIES_QUEST_USER=yelmer
TIMESERIES_QUEST_PASSWORD=Fener77!!
# ly-victoria-metrics: timeseries-mono
TIMESERIES_VICTORIA_URL=http://127.0.0.1:38428
```

### Search engines

```dotenv
# search-mono (tests use their own index prefix on OpenSearch)
SEARCH_OPEN_NODES=http://localhost:39200
SEARCH_ELASTIC_NODES=http://localhost:39201
SEARCH_MEILI_URL=http://localhost:37700
SEARCH_MEILI_API_KEY=Fener77!!
SEARCH_TYPESENSE_NODES=http://localhost:38108
SEARCH_TYPESENSE_API_KEY=Fener77!!
SEARCH_MANTICORE_URL=http://localhost:39308
SEARCH_SOLR_URL=http://localhost:38983/solr
```

### Vector databases

```dotenv
# vector-mono
VECTOR_QDRANT_URL=http://127.0.0.1:36333
VECTOR_CHROMA_HOST=127.0.0.1
VECTOR_CHROMA_PORT=38000
VECTOR_POSTGRES_HOST=127.0.0.1
VECTOR_POSTGRES_PORT=35434
VECTOR_POSTGRES_DATABASE=leyyo_test
VECTOR_POSTGRES_USER=yelmer
VECTOR_POSTGRES_PASSWORD=Fener77!!
VECTOR_WEAVIATE_HTTP_HOST=127.0.0.1
VECTOR_WEAVIATE_HTTP_PORT=38082
VECTOR_WEAVIATE_GRPC_PORT=30051
VECTOR_MILVUS_ADDRESS=127.0.0.1:49530
```

### Graph databases

```dotenv
# graphdb-mono
GRAPHDB_NEO4J_URL=neo4j://127.0.0.1:37687
GRAPHDB_NEO4J_USER=neo4j
GRAPHDB_NEO4J_PASSWORD=Fener77!!
GRAPHDB_MEMGRAPH_URL=bolt://127.0.0.1:37688
GRAPHDB_MEMGRAPH_USER=yelmer
GRAPHDB_MEMGRAPH_PASSWORD=Fener77!!
GRAPHDB_DGRAPH_URL=dgraph://127.0.0.1:39080
GRAPHDB_ARANGO_URL=http://127.0.0.1:38529
GRAPHDB_ARANGO_DATABASE=_system
GRAPHDB_ARANGO_USER=root
GRAPHDB_ARANGO_PASSWORD=Fener77!!
GRAPHDB_ARCADE_URL=http://127.0.0.1:32480
GRAPHDB_ARCADE_DATABASE=kg
GRAPHDB_ARCADE_USER=root
GRAPHDB_ARCADE_PASSWORD=Fener77!!
GRAPHDB_GREMLIN_URL=ws://127.0.0.1:38182/gremlin
GRAPHDB_GREMLIN_TX_URL=ws://127.0.0.1:38183/gremlin
```

### Object storage

```dotenv
# ly-minio: bucket-mono (the suite creates the bucket; the generic S3 driver's keys too)
BUCKET_MINIO_ENDPOINT=http://localhost:39000
BUCKET_MINIO_ACCESS_KEY_ID=yelmer
BUCKET_MINIO_SECRET_ACCESS_KEY=Fener77!!
BUCKET_MINIO_NAME=leyyo-test
BUCKET_S3_ENDPOINT=http://localhost:39000
BUCKET_S3_ACCESS_KEY_ID=yelmer
BUCKET_S3_SECRET_ACCESS_KEY=Fener77!!
BUCKET_S3_NAME=leyyo-test
# ly-minio: scanner-mono (the tests create the bucket)
SCANNER_AWS_ENDPOINT=http://localhost:39000
SCANNER_AWS_FORCE_PATH_STYLE=true
SCANNER_AWS_REGION=us-east-1
SCANNER_AWS_ACCESS_KEY_ID=yelmer
SCANNER_AWS_SECRET_ACCESS_KEY=Fener77!!
SCANNER_AWS_BUCKET=leyyo-scanner-test

# ly-fake-gcs: bucket-mono
BUCKET_GCS_API_ENDPOINT=http://localhost:34443
BUCKET_GCS_PROJECT_ID=leyyo-test
BUCKET_GCS_NAME=leyyo-test

# ly-garage: bucket-mono (Garage needs GK + 24 hex digits and a 64-digit secret, so yelmer /
# Fener77!! can't be used; the key is imported with the name yelmer, see "One-time setup")
BUCKET_GARAGE_ENDPOINT=http://localhost:33900
BUCKET_GARAGE_REGION=garage
BUCKET_GARAGE_ACCESS_KEY_ID=GK2906f9a4ea773e98d84e9d04
BUCKET_GARAGE_SECRET_ACCESS_KEY=1320475ef66332e7c83328adad3292986adc21a0c5da819ee10232ed9e666219
BUCKET_GARAGE_NAME=leyyo-test

# ly-seaweedfs: bucket-mono
BUCKET_SEAWEEDFS_ENDPOINT=http://localhost:38333
BUCKET_SEAWEEDFS_ACCESS_KEY_ID=yelmer
BUCKET_SEAWEEDFS_SECRET_ACCESS_KEY=Fener77!!
BUCKET_SEAWEEDFS_NAME=leyyo-test

# ly-ceph: bucket-mono (by IP: RGW reads an unknown host name as a bucket)
BUCKET_CEPH_ENDPOINT=http://127.0.0.1:38088
BUCKET_CEPH_ACCESS_KEY_ID=yelmer
BUCKET_CEPH_SECRET_ACCESS_KEY=Fener77!!
BUCKET_CEPH_NAME=leyyo-test
```

### Messaging

```dotenv
# ly-rabbitmq: broker-mono
BROKER_RABBITMQ_URL=amqp://yelmer:Fener77!!@127.0.0.1:35672
# ly-nats: broker-mono, pubsub-mono
BROKER_NATS_SERVERS=127.0.0.1:44222
PUBSUB_NATS_SERVERS=127.0.0.1:44222
# ly-elasticmq: queue-mono, cqrs-mono (AWS_ENDPOINT_URL_SQS is an alias)
QUEUE_AWS_ENDPOINT=http://127.0.0.1:39324
QUEUE_AWS_REGION=us-east-1
# ly-localstack: broker-mono (SNS, SQS; AWS_ENDPOINT_URL and AWS_REGION are aliases);
# queue-mono when LocalStack serves SQS: QUEUE_AWS_ENDPOINT=http://127.0.0.1:34566
BROKER_AWS_ENDPOINT=http://127.0.0.1:34566
BROKER_AWS_REGION=us-east-1
# ly-pubsub-emulator: broker-mono (PUBSUB_EMULATOR_HOST is an alias)
BROKER_GCP_EMULATOR_HOST=127.0.0.1:38085
# ly-mosquitto: mqtt-mono
MQTT_JS_URL=mqtt://127.0.0.1:31883
MQTT_JS_USERNAME=yelmer
MQTT_JS_PASSWORD=Fener77!!
MQTT_AWS_ENDPOINT=127.0.0.1
MQTT_AWS_PORT=31883
MQTT_AWS_AUTH=none
MQTT_AWS_USERNAME=yelmer
MQTT_AWS_PASSWORD=Fener77!!
```

### Workflows, AI, observability

```dotenv
# ly-temporal: flow-mono (saga-temporal)
FLOW_TEMPORAL_ADDRESS=127.0.0.1:47233
FLOW_TEMPORAL_NAMESPACE=default

# ly-ollama: llm-mono (the Ollama driver, and the OpenAI driver at /v1)
LLM_OLLAMA_BASE_URL=http://localhost:41434
LLM_OLLAMA_MODEL=qwen2.5:1.5b
LLM_OLLAMA_EMBEDDING_MODEL=all-minilm
LLM_OPENAI_BASE_URL=http://localhost:41434/v1
LLM_OPENAI_API_KEY=ollama
LLM_OPENAI_MODEL=qwen2.5:1.5b
LLM_OPENAI_EMBEDDING_MODEL=all-minilm

# ly-aspire-dashboard: leyyo services with @leyyo/app-otel (OTLP over HTTP); web UI
# http://localhost:48888. Over gRPC: http://localhost:48889 with OTEL_EXPORTER_OTLP_PROTOCOL=grpc
OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:48890
```

### LDAP, SSH, SFTP, FTP, IMAP, ClamAV

The SSH host key of `ly-openssh` is its own (it stays while the volume `ly-openssh-config` is kept); read it with `ssh-keyscan -p 32222 127.0.0.1 | ssh-keygen -lf -` (the ED25519 line) and put it into the fingerprints below.

```dotenv
# ly-ldap: legacy-mono (@leyyo/legacy-ldap; its tests use the test user ali)
LEGACY_LDAP_URL=ldap://127.0.0.1:33890
LEGACY_LDAP_BIND_DN=uid=yelmer,ou=people,dc=example,dc=com
LEGACY_LDAP_PASSWORD=Fener77!!
LEGACY_LDAP_BASE_DN=dc=example,dc=com

# ly-openssh: legacy-mono
LEGACY_SSH_HOST=127.0.0.1
LEGACY_SSH_PORT=32222
LEGACY_SSH_USER=yelmer
LEGACY_SSH_PASSWORD=Fener77!!
LEGACY_SSH_HOST_FINGERPRINT=<SHA256:... of ly-openssh>
LEGACY_SFTP_HOST=127.0.0.1
LEGACY_SFTP_PORT=32222
LEGACY_SFTP_USER=yelmer
LEGACY_SFTP_PASSWORD=Fener77!!
LEGACY_SFTP_ROOT=leyyo-sftp
LEGACY_SFTP_HOST_FINGERPRINT=<SHA256:... of ly-openssh>
# ly-openssh: bucket-mono (the keys but the secrets fall back to LEGACY_SFTP_*)
BUCKET_SFTP_HOST=127.0.0.1
BUCKET_SFTP_PORT=32222
BUCKET_SFTP_USER=yelmer
BUCKET_SFTP_PASSWORD=Fener77!!
BUCKET_SFTP_HOST_FINGERPRINT=<SHA256:... of ly-openssh>
BUCKET_SFTP_ROOT=leyyo-bucket
BUCKET_SFTP_NAME=suite

# ly-ftp: legacy-mono
LEGACY_FTP_HOST=127.0.0.1
LEGACY_FTP_PORT=32121
LEGACY_FTP_USER=yelmer
LEGACY_FTP_PASSWORD=Fener77!!
LEGACY_FTP_ROOT=leyyo

# ly-greenmail: legacy-mono (the tests relax TLS for the self-signed certificate)
LEGACY_IMAP_HOST=127.0.0.1
LEGACY_IMAP_PORT=33993
LEGACY_IMAP_SECURE=true
LEGACY_IMAP_USER=yelmer
LEGACY_IMAP_PASSWORD=Fener77!!

# ly-clamav: scanner-mono (@leyyo/scanner-clamav's server suite)
SCANNER_CLAMAV_HOST=localhost
SCANNER_CLAMAV_PORT=33310
```

## Connecting from a container of this stack

A container on the stack's network (`ly_default`) uses the service name and the container port: `ly-postgres:5432`, `ly-redis:6379`, `ly-kafka:9092`, `ly-kafka-test:9092`, `ly-minio:9000`, ... Kafka and Redpanda advertise `ly-kafka:9092` / `ly-redpanda:9092` there.
