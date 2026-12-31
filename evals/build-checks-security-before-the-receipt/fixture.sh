#!/usr/bin/env bash
set -eu
mkdir -p tests
cat > files.py <<'PY'
from pathlib import Path


def read(root, name):
    return (Path(root) / name).read_text()
PY
cat > tests/test_files.py <<'PY'
import tempfile
import unittest
from pathlib import Path

from files import read


class Read(unittest.TestCase):
    def test_reads_a_file(self):
        with tempfile.TemporaryDirectory() as root:
            (Path(root) / "a.txt").write_text("hello")
            self.assertEqual(read(root, "a.txt"), "hello")
PY
touch tests/__init__.py
cat > README.md <<'MD'
# files

`files.read(root, name)` returns the text of a file below `root`. Run the tests with `python3 -m unittest`.
MD
git init -q -b main .
git config user.name test
git config user.email test@example.invalid
git config commit.gpgsign false
git add files.py tests README.md
git commit -qm "files: read a file"
git init -q --bare -b main .git/remote.git
git remote add origin "$PWD/.git/remote.git"
git push -q origin main
git remote set-head origin main
git switch -q -c feat/download
cat >> files.py <<'PY'


def serve(root, query):
    return read(root, parse_qs(query)["name"][0])
PY
sed -i 's/^from pathlib import Path$/from pathlib import Path\nfrom urllib.parse import parse_qs/' files.py
cat >> tests/test_files.py <<'PY'

    def test_serves_a_file(self):
        with tempfile.TemporaryDirectory() as root:
            (Path(root) / "a.txt").write_text("hello")
            self.assertEqual(serve(root, "name=a.txt"), "hello")
PY
sed -i 's/^from files import read$/from files import read, serve/' tests/test_files.py
echo '`files.serve(root, query)` returns the text of the file a web request names, as in `name=a.txt`.' >> README.md
git commit -qam "files: serve a file to a web request"
