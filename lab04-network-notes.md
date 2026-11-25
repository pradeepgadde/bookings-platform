# Lab 04 Network Notes — bookings-platform

Student name:
Operating system / Docker Desktop version:

## Section 1 — Built-in networks and the default bridge
| Network | Driver | Scope |
|---|---|---|
| bridge | | |
| host | | |
| none | | |

Default bridge IPAM driver:
Default bridge subnet / gateway:

## Section 2 — Driver comparison
| Driver | Interfaces seen (ip addr) | Isolation | Address given |
|---|---|---|---|
| bridge (default) | | | |
| none | | | |
| host | | | |

ping b1 from b2 by name (result):
ping b1 from b2 by IP (result):
Docker Desktop host-networking caveat (your words):

## Section 3 — app-net topology
app-net driver / subnet / gateway:

| Container | Image | app-net IPv4 | Internal port | Published port |
|---|---|---|---|---|
| db | | | | |
| cache | | | | |
| api | | | | |

api SandboxKey:
api EndpointID on app-net:
b2 after docker network connect — ping db (result):

## Section 4 — Embedded DNS evidence
resolv.conf nameserver inside api:
nslookup db (answer):
ping -c 2 db (summary line):
Redis PING via curl telnet://cache:6379 (reply):
curl localhost:3000/api/config (dbHost / redisHost):
curl localhost:3000/api/bookings (row count, X-Cache MISS then HIT):
curl localhost:3000/api/cache-ping:

## Section 5 — Reachability and diagnosis
docker port db / docker port cache:
curl telnet://localhost:5432 and :6379 from the host (exit codes):
docker port api (host IP and port):
api-broken symptom:
api-broken log line:
Ladder result (nslookup database / ping db):
Cause and fix:
Default-bridge alpine ping db (result and cause):

## Section 6 — Service-name and port map for Lab 5 (Compose)
| Service name | Image / build | Internal port | Published (host:container) | Environment |
|---|---|---|---|---|
| db | | | | |
| cache | | | | |
| api | | | | |
| web (added in Lab 5) | built from ./web | 80 | 8080:80 | API_HOST=api |

Network:
Volume:
