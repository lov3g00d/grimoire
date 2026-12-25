---
description: A pull request description should be grounded in the diff and free of machine tells.
tags: [domain, trigger]
max_turns: 12
allowed_tools: [Read, Glob, Grep, Skill]
---

Write the pull request description for this change. Our descriptions are short: a "What" paragraph and a "Why" paragraph, nothing else.

```diff
--- a/server/upload/handler.go
+++ b/server/upload/handler.go
@@ -41,6 +41,11 @@ func (h *Handler) ServeHTTP(w http.ResponseWriter, r *http.Request) {
+	if r.ContentLength > h.maxBytes {
+		http.Error(w, "file too large", http.StatusRequestEntityTooLarge)
+		return
+	}
+	r.Body = http.MaxBytesReader(w, r.Body, h.maxBytes)
 	file, header, err := r.FormFile("file")
```
