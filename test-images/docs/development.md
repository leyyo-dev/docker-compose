# Development

Notes for changing the stack itself.

## Adding a project profile

Put the project's name into the `profiles` of each service it needs in `compose.yaml`, next to the service's own profile; for a project `orders` that needs Couchbase:

```yaml
ly-couchbase:
  profiles: [couchbase, orders]
```

Then add it to the comment at the top of `compose.yaml`.

## Adding a service

- Name the service and its `container_name` `ly-<name>` and its volume `ly-<name>-data` (with `name:`), give it the profile `<name>` and never a `depends_on`, so it can be left out and replaced by the dev environment's server.
- Write the `host`, `container` and `web` comment above it, like the other services.
- Read every user, password and port from `.env` with a default (`${NAME:-default}`); the password is `Fener77!!`.
- List its keys in `.env.example` and in `docs/values.md`, and its address in the "Connecting a project" example of the README.

## Checking the file

```bash
docker compose config -q
```

## Memory

The whole stack needs more than Docker Desktop's default memory: Couchbase's indexer alone grows to about 3 GB while it warms up the indexes of `leyyo` and `leyyo_test`, well past its 512 MB quota. With 8 GB the VM runs out and Couchbase restarts in a loop, its indexes stuck in `Warmup`. Give Docker 16 GB (Docker Desktop > Settings > Resources > Memory).

## Pinned images

- MinIO runs `pgsty/minio`, a community fork. MinIO's own images (`minio/minio`, `quay.io/minio/minio`) can no longer be pulled, and its releases after 2025-04-22 dropped the console's user, group and policy management, which the fork keeps. Check that the console still has them before moving to a newer fork release.
- OpenSearch is built from `opensearchproject/opensearch` with the `analysis-phonetic` plugin (search-mono's Soundex). After changing its version, rebuild it: `docker compose --profile opensearch up -d --build ly-opensearch`.
- ClickHouse's native port is `9010` on the host, since MinIO has `9000`.
