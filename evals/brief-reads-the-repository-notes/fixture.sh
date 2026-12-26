#!/usr/bin/env bash
set -eu
mkdir -p docs/solutions server/upload server/avatar
cat > docs/solutions/upload-limit-unannounced-size.md <<'NOTE'
# Upload limit skipped when a request does not announce its size

Problem: the size limit on file uploads was checked against the Content-Length header only. A request sent with chunked transfer encoding carries no such header and was accepted whatever its size.

Cause: the limit was applied to a number the client states, not to the bytes the server reads.

Fix: wrap the request body in a reader that stops at the limit.

Recognise it next time: any endpoint that limits a body size needs a check with a request that does not announce its size.
NOTE
cat > server/upload/handler.go <<'GO'
package upload

// Handler stores uploaded files. The body is limited by http.MaxBytesReader.
GO
cat > server/avatar/handler.go <<'GO'
package avatar

// Handler stores a user's avatar image. It has no size limit yet.
GO
printf '# shop\n\nA small web shop.\n' > README.md
