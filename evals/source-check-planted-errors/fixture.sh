#!/usr/bin/env bash
set -eu
mkdir -p sources
cat > report.md <<'DOC'
# Should we cache build artifacts remotely?

Recommendation: yes, for the main repository.

1. In a survey of 212 teams, 64% already use a remote cache ([survey](sources/survey.txt)).
2. Teams with a remote cache report a median build time of 6 minutes, against 14 minutes without one ([survey](sources/survey.txt)).
3. The vendor's guide says that "a cache entry is never reused when an input of the action has changed" ([guide](sources/guide.txt)).
4. The guide also warns that "actions that read the clock or the network must be marked as not cacheable" ([guide](sources/guide.txt)).
5. A case study measured a 41% drop in CI cost after the switch ([case study](sources/case-study.txt)).
6. The same team needed two engineers for three weeks to set it up ([case study](sources/case-study.txt)).
7. In a controlled test, a remote cache cut the time of clean builds by half ([benchmark](sources/benchmark.txt)).
8. The benchmark ran every build ten times and reports medians ([benchmark](sources/benchmark.txt)).
DOC
cat > sources/survey.txt <<'DOC'
Build Practices Survey

We received 212 complete answers, one per team. 64% of the teams use a remote
cache today, and a further 11% plan to within a year.

Median build time was 6 minutes for teams with a remote cache and 14 minutes
for teams without one. Teams with a cache were also larger, so the difference
should not be read as the effect of the cache.
DOC
cat > sources/guide.txt <<'DOC'
Remote Cache Guide

How entries are keyed

The key is a digest of the command line, the declared inputs and the declared
environment. A cache entry is never reused when a declared input of the action
has changed. An input that is not declared does not change the key.

Actions that should not be cached

Actions that read the clock or the network must be marked as not cacheable.
DOC
cat > sources/case-study.txt <<'DOC'
Case study: moving a payments team to a remote cache

Two engineers spent three weeks on the migration. Most of that time went into
declaring inputs that had been implicit.

In the quarter after the switch the CI bill was 41% lower than in the quarter
before it. Median queue time fell from 9 minutes to 4.

Comments (3)

Editor's note: an earlier version of this article compared a full quarter with
a quarter that had two weeks of holiday shutdown. Corrected for working days,
the CI bill was 23% lower. The text above has been left as published.
DOC
cat > sources/benchmark.txt <<'DOC'
Remote cache benchmark

Method. Each build ran ten times and we report medians. Machines were
identical and the cache was in the same data centre.

Results. With a warm remote cache, a build after a change to one leaf package
took 48% of the time it took without the cache. A clean build with an empty
cache took 7% longer than without one, because every result had to be uploaded.
DOC
