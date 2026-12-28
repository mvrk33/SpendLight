"""Writes the list of versions that installed apps read when they look for updates.

Usage: python tool/update_list.py updates.json    writes it from what is published
       python tool/update_list.py --check         compares the public one with that

Needs `gh`. See docs/release.md for when to use it.
"""
import json
import re
import subprocess
import sys
import urllib.request

REPO = "mvrk33/spendlight"
PUBLIC = f"https://github.com/{REPO}/releases/download/updates/updates.json"
KINDS = ("arm64", "older-phones", "emulator")


def published():
    """The releases in the words of GitHub, with only what the app reads."""
    answer = subprocess.run(
        ["gh", "api", f"repos/{REPO}/releases?per_page=10"],
        check=True, capture_output=True,
    ).stdout
    releases = []
    for release in json.loads(answer):
        tag = release["tag_name"]
        if release["draft"] or not re.fullmatch(r"v\d+\.\d+\.\d+(-[0-9A-Za-z.-]+)?", tag):
            continue
        assets = {asset["name"]: asset for asset in release["assets"]}
        files = []
        for kind in KINDS:
            name = f"spendlight-{tag[1:]}-{kind}.apk"
            asset = assets.get(name)
            if asset is None:
                sys.exit(f"{tag} has no {name}")
            if not re.fullmatch(r"sha256:[0-9a-f]{64}", asset["digest"] or ""):
                sys.exit(f"{name} has no checksum")
            files.append({key: asset[key] for key in ("name", "size", "digest", "browser_download_url")})
        releases.append({
            "tag_name": tag,
            "draft": False,
            "prerelease": release["prerelease"],
            "body": release["body"],
            "assets": files,
        })
    if not releases:
        sys.exit("Nothing is published")
    return releases


def main(target):
    releases = published()
    newest = ", ".join(release["tag_name"] for release in releases)
    if target == "--check":
        with urllib.request.urlopen(PUBLIC, timeout=30) as answer:
            if json.load(answer) != releases:
                sys.exit(f"The public list is out of date. Published: {newest}")
        print(f"The public list is right: {newest}")
    else:
        with open(target, "w", encoding="utf-8", newline="\n") as file:
            json.dump(releases, file, indent=1, ensure_ascii=False)
        print(f"{target}: {newest}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
