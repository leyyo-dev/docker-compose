<!-- prettier-ignore-start -->
<!-- banner:start -->
```text
       ░██                    ░██
       ░██                    ░██
 ░████████ ░███████  ░███████ ░██    ░██░███████ ░██░████
░██    ░██░██    ░██░██    ░██░██   ░██░██    ░██░███
░██    ░██░██    ░██░██       ░███████ ░█████████░██
░██   ░███░██    ░██░██    ░██░██   ░██░██       ░██
 ░█████░██ ░███████  ░███████ ░██    ░██░███████ ░██

 ░███████  ░███████ ░█████████████ ░████████  ░███████  ░███████  ░███████
░██    ░██░██    ░██░██   ░██   ░██░██    ░██░██    ░██░██       ░██    ░██
░██       ░██    ░██░██   ░██   ░██░██    ░██░██    ░██ ░███████ ░█████████
░██    ░██░██    ░██░██   ░██   ░██░███   ░██░██    ░██       ░██░██
 ░███████  ░███████ ░██   ░██   ░██░██░█████  ░███████  ░███████  ░███████
                                   ░██
                                   ░██
```
<!-- banner:end -->
<!-- prettier-ignore-end -->

🟩 leyyo
🟩 docker
🟩 docker-compose

🟦 devops

# @leyyo/docker-compose

Docker Compose stacks of leyyo: the servers that the leyyo projects run and test against.

| Folder                       | What it holds                                                                                   |
| ---------------------------- | ----------------------------------------------------------------------------------------------- |
| [test-images](test-images/)  | Couchbase, Redis, Kafka, MinIO, ClickHouse and OpenSearch with their web UIs, one profile each |

Every service, container and volume is named `ly-*`, and the compose project is `ly`. The host ports are the same as those of the `my-*` containers of the Docker catalog, so a `ly-*` container and the `my-*` container of the same server never run at the same time.

## Commands

```bash
npm run check                               # checks that test-images/compose.yaml parses
cd test-images && cp .env.example .env      # once
cd test-images && docker compose up -d      # starts the profiles of .env
```

See [test-images/README.md](test-images/README.md) for the profiles, the addresses and the passwords.
