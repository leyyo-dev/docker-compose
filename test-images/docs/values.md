# Values

## External resources

None. The stack runs its own servers and calls no other project; only the web UIs connect to a server of the dev environment when `RI_REDIS_HOST` or `KAFKA_UI_BROKERS` points there.

## Couchbase buckets

The stack creates the buckets; each project creates its own scopes, collections and indexes in them.

| Bucket | What for |
| --- | --- |
| `leyyo` | the projects' data, 1024 MB |
| `leyyo_test` | the same scopes for tests against the local stack, 512 MB |

## Keys of `.env`

| Name | Type | Default / required / secret |
| --- | --- | --- |
| `COMPOSE_PROFILES` | comma-separated profile names | required; `.env.example` lists every service |
| `COUCHBASE_ADMIN_USER` | string | `Administrator` |
| `COUCHBASE_ADMIN_PASSWORD` | string | `Fener77!!`, secret |
| `COUCHBASE_CLUSTER` | string | `leyyo` |
| `COUCHBASE_UI_PORT` | port | `8091` |
| `REDIS_PASSWORD` | string | `Fener77!!`, secret |
| `REDIS_PORT` | port | `6379` |
| `KAFKA_PORT` | port | `9094` |
| `KAFKA_TEST_PORT` | port | `9095` |
| `MEMCACHED_TEST_PORT` | port | `11212` |
| `MINIO_ROOT_USER` | string | `minio` |
| `MINIO_ROOT_PASSWORD` | string | `Fener77!!`, secret |
| `MINIO_API_PORT` | port | `9000` |
| `MINIO_CONSOLE_PORT` | port | `9001` |
| `CLICKHOUSE_USER` | string | `default` |
| `CLICKHOUSE_PASSWORD` | string | `Fener77!!`, secret |
| `CLICKHOUSE_HTTP_PORT` | port | `8123` |
| `CLICKHOUSE_NATIVE_PORT` | port | `9010` |
| `OPENSEARCH_PORT` | port | `9200` |
| `RI_REDIS_HOST` | host | `ly-redis` |
| `RI_REDIS_PORT` | port | `6379` |
| `RI_REDIS_ALIAS` | string | `local` |
| `RI_REDIS_PASSWORD` | string | `Fener77!!`, secret |
| `REDIS_INSIGHT_PORT` | port | `5540` |
| `KAFKA_UI_CLUSTER_NAME` | string | `local` |
| `KAFKA_UI_BROKERS` | `host:port` list | `ly-kafka:9092` |
| `KAFKA_UI_USER` | string | `admin` |
| `KAFKA_UI_PASSWORD` | string | `Fener77!!`, secret |
| `KAFKA_UI_PORT` | port | `8080` |
