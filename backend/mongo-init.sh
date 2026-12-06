#!/bin/bash
set -e

mongod --replSet rs0 --bind_ip_all &
MONGO_PID=$!

until mongosh --quiet --eval "db.adminCommand('ping').ok" | grep -q 1; do
  sleep 1
done

mongosh --quiet --eval '
try {
  rs.status();
  print("Replica set already initialized");
} catch (e) {
  if (e.code === 94) {
    rs.initiate({
      _id: "rs0",
      members: [
        { _id: 0, host: "database_container:27017" }
      ]
    });
    print("Replica set initialized");
  } else {
    throw e;
  }
}
'

wait "$MONGO_PID"