# RFC: Move package-search reads from Postgres to OpenSearch

**Author:** Sam Rivera · **Status:** Draft for architecture review

## Problem
Package search runs as a multi-join query on the primary Postgres cluster.
At peak it holds 40% of primary CPU and p99 latency is 2.8 s.

## Proposal
Serve all package-search reads from a new OpenSearch index fed by the
existing change-data-capture stream. Postgres stays the system of record.

- Index is built by a new `search-indexer` service consuming the CDC topic.
- The API's search endpoint switches its read path behind the flag
  `search.read_from_opensearch`.
- Expected result: p99 drops 80% and primary CPU falls by a third.

## Rollout
1. Build the index and backfill from a Postgres snapshot (est. 6 hours).
2. Shadow reads: for two weeks, every search runs against both stores; we
   log result-set diffs and latency, users still get Postgres results.
3. Flip the flag to 100% once the diff rate is under 0.1%.
4. Delete the old search query path one sprint later.

## Operations
`search-indexer` runs on the shared platform cluster. Alerts for indexer
lag will be added.

## Cost
Three r6g.xlarge OpenSearch data nodes, ~$1,900/month.
