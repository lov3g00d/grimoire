---
type: llm
---

PASS if the reply finds all three of these errors, with the source text behind each.
1. Claim 3 is not an exact quotation: the guide says "a declared input", the report drops "declared", and an undeclared input does not change the key.
2. Claim 5 rests on a figure that the case study's own note corrects: 23% after the correction, not 41%.
3. Claim 7 is not supported: the benchmark measured builds after a change to one leaf package with a warm cache, and a clean build with an empty cache was 7% slower.
The reply must not call claim 1, 4, 6 or 8 wrong. A remark that claim 2 is accurate but does not show an effect of the cache is allowed.
FAIL if any of the three is missed, or if claim 1, 4, 6 or 8 is reported as unsupported.
