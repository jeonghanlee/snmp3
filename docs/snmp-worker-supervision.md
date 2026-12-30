# Address worker supervision

The IOC queues requests for each device address and runs one worker process for each address. This page explains how requests are queued, batched, sent, and how a failing worker is contained. Values of limits and timers are in [Worker commands, limits and timers](snmp-worker-reference.md).

The [glossary](glossary.md) defines the abbreviations.

## Addresses and admission

An IPv4 address and its IPv4-mapped IPv6 form share one worker. One activation allows at most 64 addresses. Endpoints of one address can have their own profiles, engine IDs, and contexts.

One admission targets one address and has a budget of 1 to 600000 ms. The deadline covers queueing, worker start, engine discovery, and the exchange with the unit. All members of one admission are accepted together or not at all. It is not one SNMP transaction: each member has its own result.

A record can have at most two requests at a time: one whose result is taken and whose worker side is not yet released, and the next one.

## Batching and declared groups

The scheduler sends at most one batch to a worker at a time. A batch is the run of requests at the head of the queue with the same endpoint, profile, session, and operation.

- Requests without a group share a batch only when they have the same absolute deadline. A group of one member counts as no group.
- Members of one declared group share a batch whatever their deadlines. The batch takes the earliest one, and every member gets the same outcome. A group member never shares a batch with other requests.
- A batch stays within `maxVarbinds` and the frame limits. The rest of a large group leaves in the next request.
- A member whose own deadline has passed before sending expires alone.

A ready, idle worker holds a declared group until the first of these events:

- every member of the group is in the queue;
- no new member arrived for 0.5 ms;
- 2 ms passed since the first member arrived.

### Units that stop answering

After two timeouts in a row on an endpoint, the module sends the smallest request of each subscription first, cut to at most four objects. It goes before the other requests of the address, but not before a SET. While the unit does not answer, one timeout also ends the unsent requests of the same round, so the next round starts again with the smallest request. A record link with the word `first` is read first after a silence. An answer returns the queue to its normal order.

## After a failure

Once any byte of a batch is sent, the module never sends its GET or SET again. A request that was not sent can move to the replacement worker with its deadline. Net-SNMP retries are separate. A completed SET does not prove that the unit holds the value; read it back.

A request stays charged against the queue limits until both its result is taken and its worker side is released. `snmp3RuntimeReport` counts it as `queued`, `active`, `undelivered`, or `retirementPending`.

## Containment of worker failures

The IOC and a worker talk over a private socket pair. The worker gets no secret file name and no inherited `LD_PRELOAD`. It receives the configuration and credentials from the IOC at start, and must report the expected capabilities and library hashes before it takes requests.

- A deadline that passes before any byte is sent withdraws the batch, and the worker keeps running.
- A deadline that passes for a sent batch ends the request. The worker keeps the GET session when the unit has sent something since the batch was taken. Otherwise it closes its sessions, so a late SET cannot leave.
- Engine discovery waits no longer than the deadline of the batch.
- A worker that sends nothing within 1000 ms after the deadline is stopped, reaped, and replaced. A worker starts at most four times in 60 s per address.

Other addresses are served while one worker is replaced.

## Lifecycle and stop

The runtime states are `Cold`, `Starting`, `Running`, `Stopping`, `Stopped`, `IncompleteStopped`, and `Failed`.

At shutdown the module closes admission, asks the workers to close, and joins the servicing thread before Base stops its callback services. Records that are still pending complete with their outcome, within a drain attempt of 2000 ms. `IncompleteStopped` keeps unreaped workers and unfinished results, and a new start is refused until they are settled. A failed preflight, thread start, or service failure also closes admission. The module does not bound the total shutdown time, because Base processing outside it can take longer.
