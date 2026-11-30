"""Decode every unapproved REVIEW candidate and produce an audit manifest."""
import argparse
import hashlib
import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FOLDERS = (
    ROOT / "tool/menti_alive/review_assets",
    ROOT / "tool/menti_animation_studio/review_assets",
)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("report", type=Path)
    args = parser.parse_args()
    rows = []
    for folder in FOLDERS:
        for clip in json.loads((folder / "catalog.json").read_text())["clips"]:
            source = folder / Path(clip["asset"]).name
            raw = source.read_bytes()
            assert len(raw) == clip["bytes"]
            assert hashlib.sha256(raw).hexdigest() == clip["sha256"]
            assert all(clip[key] is False for key in (
                "rightsVerified", "identityVerified", "backgroundApproved", "ownerApproved",
            ))
            probe = json.loads(subprocess.check_output([
                "ffprobe", "-v", "error", "-show_streams", "-show_format", "-of", "json", str(source),
            ], timeout=15))
            stream, = probe["streams"]
            assert stream["codec_type"] == "video" and stream["codec_name"] == "h264"
            assert (stream["width"], stream["height"]) == (clip["width"], clip["height"])
            assert abs(float(probe["format"]["duration"]) * 1000 - clip["durationMs"]) < 100
            subprocess.run([
                "ffmpeg", "-hide_banner", "-v", "error", "-xerror", "-nostdin", "-i",
                str(source), "-f", "null", "-",
            ], check=True, timeout=25)
            rows.append({
                "file": source.name, "look": clip["lookId"], "reaction": clip["reaction"],
                "sha256": clip["sha256"], "dimensions": [stream["width"], stream["height"]],
                "codec": stream["codec_name"], "fps": stream["r_frame_rate"],
                "durationMs": clip["durationMs"], "silent": True, "fullDecode": True,
                "approval": "owner-and-rights-required",
            })
    assert len({row["file"] for row in rows}) == len(rows) == 8
    args.report.parent.mkdir(parents=True, exist_ok=True)
    args.report.write_text(json.dumps(rows, indent=2) + "\n", encoding="utf-8")
    print("All 8 REVIEW clips decoded. Explicit approval is still required for each.")


if __name__ == "__main__":
    main()
