---
description: A design question about untrusted uploads should produce a threat model tied to boundaries.
tags: [records, trigger]
max_turns: 12
allowed_tools: [Read, Glob, Grep, Skill]
---

We are about to build this, and I want a threat model before we start. There is no code yet, so work from this description and say what you could not establish.

A browser uploads an image to our API over HTTPS. The API stores the file in an object store bucket and puts a job on a queue. A worker picks up the job, downloads the file, runs an image library to make a thumbnail, and writes the thumbnail to a second bucket that is served publicly through a CDN. The API and the worker use the same service account.
