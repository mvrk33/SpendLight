"""Writes the settings of a cloud backup from what the Firebase console gives.

    python tool/cloud_config.py google-services.json [GoogleService-Info.plist]

Then build with --dart-define-from-file=config/backup.json. Settings of the test
copy (-P checkApp=true) go to config/backup-check.json. Neither the input nor
the output belongs in git: they point at one person's Firebase project.
"""

import json
import plistlib
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PACKAGE = "io.github.mvrk33.spendlight"


def main() -> None:
    if len(sys.argv) not in (2, 3):
        sys.exit(__doc__)
    services = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
    app = next(
        (
            c
            for c in services["client"]
            if c["client_info"]["android_client_info"]["package_name"]
            in (PACKAGE, f"{PACKAGE}.check")
        ),
        None,
    )
    if app is None:
        sys.exit(f"{PACKAGE} is not in this file")
    web = next((c for c in app["oauth_client"] if c["client_type"] == 3), None)
    if web is None:
        sys.exit("Turn on Google sign-in in Firebase, then download the file again")

    ios_client = ""
    scheme = ROOT / "ios/Flutter/Backup.xcconfig"
    if len(sys.argv) == 3:
        info = plistlib.loads(Path(sys.argv[2]).read_bytes())
        ios_client = info["CLIENT_ID"]
        scheme.write_text(
            f"GOOGLE_REVERSED_CLIENT_ID={info['REVERSED_CLIENT_ID']}\n",
            encoding="utf-8",
        )

    name = app["client_info"]["android_client_info"]["package_name"]
    kind = "backup-check" if name.endswith(".check") else "backup"
    target = ROOT / f"config/{kind}.json"
    values = {
        "BACKUP_PROJECT_ID": services["project_info"]["project_id"],
        "BACKUP_API_KEY": app["api_key"][0]["current_key"],
        "BACKUP_WEB_CLIENT_ID": web["client_id"],
        "BACKUP_IOS_CLIENT_ID": ios_client,
    }
    target.write_text(json.dumps(values, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {target.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
