"""Offers a file as an update to the copy of the app for checks, on this computer.

Usage: python tool/update_feed.py 9.0.0 app-x86_64-release.apk

Answers like GitHub at http://10.0.2.2:8000/releases, which is this computer for
an emulator. See docs/testing.md.
"""
import hashlib
import http.server
import json
import sys

HOST = "http://10.0.2.2:8000"


def main(version, path):
    with open(path, "rb") as file:
        app = file.read()
    # The name decides for which phone it is. Emulators are x86_64.
    name = f"spendlight-{version}-emulator.apk"
    releases = [{
        "tag_name": f"v{version}",
        "draft": False,
        "prerelease": False,
        "body": "## New\n\n- **An update to try.** Nothing else is new.",
        "assets": [{
            "name": name,
            "size": len(app),
            "digest": "sha256:" + hashlib.sha256(app).hexdigest(),
            "browser_download_url": f"{HOST}/{name}",
        }],
    }]
    answers = {"/releases": json.dumps(releases).encode(), f"/{name}": app}

    class Handler(http.server.BaseHTTPRequestHandler):
        def do_GET(self):
            answer = answers.get(self.path)
            self.send_response(200 if answer else 404)
            self.send_header("Content-Length", str(len(answer or b"")))
            self.end_headers()
            self.wfile.write(answer or b"")

    print(f"Offers {name} at {HOST}/releases. Stop with Ctrl+C.")
    # Only this computer, and an emulator on it, can reach it.
    http.server.ThreadingHTTPServer(("127.0.0.1", 8000), Handler).serve_forever()


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(*sys.argv[1:])
