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

- Take the server's entry of the global catalog (`~/projects/manage/docker/README.md`): its image and version, user, password and commands. When the server is missing there, it is added there first.
- Name the service and its `container_name` `ly-<name>` (the catalog's `my-<name>`), its volumes `ly-<name>-data` or `ly-<name>-<part>` (with `name:`), give it the profile `<name>`, and no `depends_on` outside its own profile.
- Host port: the catalog's host port + 30000. When the server announces its address to clients, tell it the host port.
- User `leyyo` where it can be set (a fixed user of the image stays). Password `foobar`, or the shortest `foobar...` the server accepts where it has a rule (`foobarA1` for SQL Server, `foobar12` for Neo4j, ArcadeDB, MinIO and lldap); the section's Notes in README.md say why. Check a new server's rule (its docs, or by starting it) before picking its password.
- Write the `host` (and `container`, `web`) comment above it, like the other services.
- Add its section to the README, in alphabetical order, and its link to the contents: Commands (a one-time step marked "once"), Ports, Urls, Environments, Env (the lines a project's `.env` takes), and Notes or a Warning for its caveats. A one-time step also gets its link in "One-time setup".

## Checking the file

```bash
docker compose -f test-containers/compose.yaml config -q                 # npm run check
docker compose -f test-containers/compose.yaml --profile '*' config -q   # every service
```

## Memory

The whole stack needs more than Docker Desktop's default memory: Couchbase's indexer alone grows to about 3 GB while it warms up the indexes of `leyyo` and `leyyo_test`, well past its 512 MB quota. With 8 GB the VM runs out and Couchbase restarts in a loop, its indexes stuck in `Warmup`. Give Docker 16 GB (Docker Desktop > Settings > Resources > Memory), and never start the whole stack at once: start only the profiles a project needs, and the heavy servers one at a time.

## Pinned images

- MinIO runs `pgsty/minio`, a community fork. MinIO's own images (`minio/minio`, `quay.io/minio/minio`) can no longer be pulled, and its releases after 2025-04-22 dropped the console's user, group and policy management, which the fork keeps. Check that the console still has them before moving to a newer fork release.
- OpenSearch is built from `opensearchproject/opensearch` with the `analysis-phonetic` plugin (search-mono's Soundex) as `ly-opensearch:<version>`. After changing its version, rebuild it: `docker compose -f test-containers/compose.yaml --profile opensearch up -d --build ly-opensearch`.
- The other versions are the global catalog's; change them together with it.
