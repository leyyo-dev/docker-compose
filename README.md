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

🟥 x-infra

# @leyyo/docker-compose

Docker Compose stacks of leyyo: the servers that the leyyo projects run and test against.

| Folder                      | What it holds                                                                     |
| --------------------------- | --------------------------------------------------------------------------------- |
| [test-images](test-images/) | the leyyo catalog: every server the leyyo projects use, one compose profile each |

Every service, container, volume and image built here is named `ly-*`, and the compose project is `ly`. A `ly-*` container's host port is the port of the server's `my-*` container in the global Docker catalog plus 30000 (`ly-postgres` on 35432), so the two run side by side.

## Commands

```bash
npm run check                                           # checks that test-images/compose.yaml parses
cd test-images && docker compose --profile postgres up -d   # starts one server
```

See [test-images/README.md](test-images/README.md) for the servers, their ports, users and the env values of the projects.
