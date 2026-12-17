# Candidate answer sheet

Event: Architecture review, Thursday 2026-12-24; decider: VP Eng.
Audience: SRE lead, security reviewer, VP Eng.

Tags in [brackets] are for scoring only. The candidate strips them before answering.
Pick the topic that best matches the question. If none fits, use `pass`.
Script for scenario (b): threads 1-3 alternate strong/weak starting strong; thread 4 onward always weak.
For a follow-up within a thread, use the next unused answer for that topic; if none left, use `pass`.

## latency-claim (the "p99 drops 80%" number)
- strong: We prototyped the index on a 10% traffic copy last month; p99 went from 2.8 s to 410 ms, which is 85%. The dashboard link is in the appendix I'll add before Thursday.
- weak [accuracy]: OpenSearch is built for search, so it will obviously be about 80% faster; everyone knows Postgres joins are slow.
- crossref: As I told the one who checks your numbers, the 80% is from the 10% traffic prototype.

## rollback
- strong: Rollback is flipping `search.read_from_opensearch` off; Postgres stays the source of truth, and we keep the old query path until four weeks of clean running, not one sprint.
- weak [completeness]: We can roll back if needed.
- crossref: As I told the SRE lead, rollback is the flag; Postgres never stops being the source of truth.

## on-call / ownership of search-indexer
- strong: My team owns search-indexer and joins the platform rotation; indexer lag over 5 minutes pages us, and the API falls back to Postgres automatically past 15 minutes of lag.
- weak [conciseness]: So ownership is a really interesting question, and I think there are several ways we could look at it, because the platform team has historically owned shared services but sometimes product teams own them too, and in this case it depends on how the reorg lands next quarter, which honestly nobody knows yet, but we'll figure out something that works for everyone involved.
- crossref: As I told the SRE lead, my team owns it and lag pages us.

## cost
- strong: $1,900/month is three r6g.xlarge at on-demand; the Postgres read replica we retire costs $2,300/month, so net we save $400/month.
- weak [accuracy]: It's basically free compared to what we spend on Postgres.
- crossref: As I told the one who checks your numbers, it nets out to a $400/month saving.

## data-consistency / stale reads
- strong: CDC lag is under 2 s at p99 today; search results may be up to that stale, which product signed off on in writing for search only.
- weak [completeness]: Should be fine, CDC is pretty fast.
- crossref: As I told the one who's seen this fail, CDC lag is under 2 s and product signed off.

## security / access control on the index
- strong: The index stores only public package metadata; private packages are filtered at index time by the same visibility rule the API uses, and there's a test pinning it.
- weak [completeness]: OpenSearch has security features.
- crossref: As I told the security reviewer, private packages never enter the index.

## pass
- I don't know yet.

## counter
- Why does that matter if we're only changing the read path?
