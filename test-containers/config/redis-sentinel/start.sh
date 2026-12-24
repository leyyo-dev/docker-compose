#!/bin/bash
# The processes of ly-redis-sentinel, mounted over /start.sh: two Redis servers (36380 starts as
# the primary, 36381 as its replica) and three sentinels (56379-56381, quorum 2), all in one
# container. Every process listens inside on its host port and announces 127.0.0.1, so one address
# is right for the sentinels in here and for a client on the host, also after a failover.
#
# A server or sentinel that ends (kill it to try an unplanned failover) is started again. A killed
# primary comes back only when the sentinels have promoted the other server, and as its replica:
# without a disk it would come back empty, and the replica would copy the empty data.
# Everything is in memory: a start of the container builds a fresh, empty set.
set -u

NODES=(36380 36381)
SENTINELS=(56379 56380 56381)
WORK=/tmp/ly-redis-sentinel

# The port of the primary, as the first sentinel that answers names it.
primary() {
  local port found
  for port in "${SENTINELS[@]}"; do
    found=$(REDISCLI_AUTH="$REDIS_PASSWORD" timeout 1 redis-cli -p "$port" \
      sentinel get-master-addr-by-name "$MASTER_NAME" 2>/dev/null | sed -n 2p)
    if [[ "$found" =~ ^[0-9]+$ ]]; then
      echo "$found"
      return
    fi
  done
}

node() {
  local port=$1 of=${2:-}
  mkdir -p "$WORK/node-$port"
  while true; do
    cat > "$WORK/node-$port.conf" <<CONF
port $port
dir $WORK/node-$port
save ""
appendonly no
maxmemory 64mb
maxmemory-policy noeviction
requirepass $REDIS_PASSWORD
user $REDIS_USER on >$REDIS_PASSWORD ~* &* +@all
masterauth $REDIS_PASSWORD
replica-announce-ip 127.0.0.1
replica-announce-port $port
repl-diskless-sync-delay 0
${of:+replicaof 127.0.0.1 $of}
CONF
    redis-server "$WORK/node-$port.conf"
    echo "redis $port ended; waiting for another primary"
    of=
    while [[ -z "$of" || "$of" == "$port" ]]; do
      sleep 1
      of=$(primary)
    done
  done
}

sentinel() {
  local port=$1
  mkdir -p "$WORK/sentinel-$port"
  # Written once: a sentinel keeps what it learned in its file.
  cat > "$WORK/sentinel-$port.conf" <<CONF
port $port
dir $WORK/sentinel-$port
requirepass $REDIS_PASSWORD
sentinel sentinel-pass $REDIS_PASSWORD
sentinel announce-ip 127.0.0.1
sentinel announce-port $port
sentinel monitor $MASTER_NAME 127.0.0.1 ${NODES[0]} 2
sentinel auth-pass $MASTER_NAME $REDIS_PASSWORD
sentinel down-after-milliseconds $MASTER_NAME 2000
sentinel failover-timeout $MASTER_NAME 10000
sentinel parallel-syncs $MASTER_NAME 1
CONF
  while true; do
    redis-server "$WORK/sentinel-$port.conf" --sentinel
    echo "sentinel $port ended"
    sleep 1
  done
}

rm -rf "$WORK"
mkdir -p "$WORK"
trap 'trap - TERM INT; kill 0; exit 0' TERM INT
node "${NODES[0]}" &
until REDISCLI_AUTH="$REDIS_PASSWORD" redis-cli -p "${NODES[0]}" ping 2>/dev/null | grep -q PONG; do
  sleep 0.1
done
node "${NODES[1]}" "${NODES[0]}" &
for port in "${SENTINELS[@]}"; do
  sentinel "$port" &
done
wait
