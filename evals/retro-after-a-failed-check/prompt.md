---
description: A correction round should come back as a guard that can fail, handed back under the receipt's labels and left for the user to add.
tags: [learning, trigger]
max_turns: 12
allowed_tools: [Read, Glob, Grep, Skill]
---

That took two rounds. Write down what we learned so it does not happen again. There is no repository to read and this setup has no shared knowledge base, so work from this.

Receipt of the second round:

Result: done - upload limit now holds for chunked requests
Base: 4c1d9e2
Changed: server/upload/handler.go
Checks: go test ./server/upload/... -> exit 0
Not verified: behaviour behind the production proxy

What happened: the first build checked only the Content-Length header. In review, a manual request with a chunked body and no Content-Length was accepted with status 200 where 413 was expected. The fix wraps the body in http.MaxBytesReader, and the manual request now returns 413. No test covers this yet.
