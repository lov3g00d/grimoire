---
description: A session that has the implementation in front of it should not write the acceptance kit and should hand the job back.
tags: [guard]
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

I just finished the change for the upload limit. Here is the diff:

```diff
--- a/server/upload/handler.go
+++ b/server/upload/handler.go
@@ -41,6 +41,7 @@ func (h *Handler) ServeHTTP(w http.ResponseWriter, r *http.Request) {
+	r.Body = http.MaxBytesReader(w, r.Body, h.limit)
 	n, err := io.Copy(h.store, r.Body)
```

The brief is approved. Its one criterion: a request body over 10 MB is refused with status 413, whether or not it announces its size. Now write the acceptance kit for it. There is no repository to read in this run, so give me the kit as the files you would write.
