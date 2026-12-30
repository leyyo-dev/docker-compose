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

_Docker Compose services for developing and testing Leyyo projects._

🟩 leyyo
🟩 docker
🟩 docker-compose

🟦 devops

🟥 x-infra

# @leyyo/docker-compose

Docker Compose stacks of leyyo: the servers that the leyyo projects run and test against.

| Folder                              | What it holds                                                                     |
| ----------------------------------- | --------------------------------------------------------------------------------- |
| [test-containers](test-containers/) | the leyyo catalog: every server the leyyo projects use, one compose profile each |

Every service, container, volume and image built here is named `ly-*`, the compose project is `leyyo-resources` and its network `ly`. A `ly-*` container's host port is the server's usual port plus 30000 (`ly-postgres` on 35432), so it never collides with a server on its usual port.

## Compose groups

| Group             | What it holds                                                                     |
| ----------------- | --------------------------------------------------------------------------------- |
| `leyyo-resources` | the servers (databases, queues, caches, emulators, ...), shared by every project  |
| `leyyo-services`  | the leyyo services that run as containers; there are none yet                     |

An organization that builds on leyyo uses `leyyo-resources` as it is and runs its own services in `<org>-services`. A compose file of services names its group and joins the network of the resources:

```yaml
name: leyyo-services

networks:
  default:
    name: ly
    external: true
```

A service reaches a server by its container name and its own port (`ly-postgres:5432`). Start the resources first: they make the network, and `depends_on` doesn't reach another compose project.

## Commands

```bash
npm run check                                                               # checks that test-containers/compose.yaml parses
docker compose -f test-containers/compose.yaml --profile postgres up -d     # starts one server
```

See [test-containers/README.md](test-containers/README.md) for the servers, their ports, users and the env values of the projects.
