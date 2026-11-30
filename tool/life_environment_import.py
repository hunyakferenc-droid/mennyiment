"""Validate and preview a proposed still image for a fixed environment slot."""
import argparse
import base64
import hashlib
import json
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ROOM_OBJECTS = (
    "star-lamp", "trailing-plant", "mountain-picture", "purple-ottoman",
    "ceramic-owl", "table-radio", "mini-observatory", "short-telescope",
    "paper-lantern", "gold-trophy", "mushroom-terrarium", "wooden-train",
)
SCENES = {
    "home": ("assets/life/home.webp", 1050, 1400),
    "forest": ("assets/life/forest.webp", 1600, 900),
    "observatory": ("assets/life/observatory.webp", 1600, 900),
    "arcade": ("assets/life/arcade.webp", 1600, 900),
    "map": ("assets/life/map.webp", 1050, 1312),
    "star-run": ("assets/life_complete/star-run.webp", 1080, 1600),
    **{name: (f"assets/life_complete/decor/{name}.webp", 512, 512) for name in ROOM_OBJECTS},
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("slot", choices=SCENES)
    parser.add_argument("image", type=Path)
    parser.add_argument("--preview", required=True, type=Path)
    parser.add_argument("--install", metavar="SHA256",
                        help="Replace this environment slot locally if the supplied preview hash matches")
    args = parser.parse_args()
    asset, width, height = SCENES[args.slot]
    if args.image.stat().st_size > 12_000_000:
        raise SystemExit("Source must be 12 MB or smaller.")
    info = subprocess.check_output([
        "ffprobe", "-v", "error", "-count_frames", "-show_entries",
        "stream=codec_name,width,height,pix_fmt,nb_read_frames", "-of", "json", str(args.image),
    ], timeout=20)
    streams = json.loads(info)["streams"]
    if len(streams) != 1:
        raise SystemExit("A single local still image is required.")
    video = streams[0]
    if (video.get("codec_name") not in {"png", "mjpeg", "webp"}
            or video.get("nb_read_frames") != "1"
            or (video.get("width"), video.get("height")) != (width, height)):
        raise SystemExit(f"Expected one PNG, JPEG or WebP at {width} × {height}.")
    if args.slot in ROOM_OBJECTS and video.get("pix_fmt") not in {
        "rgba", "bgra", "argb", "ya8", "yuva420p", "rgba64be", "rgba64le",
    }:
        raise SystemExit("Room objects need a transparent channel.")
    with tempfile.TemporaryDirectory() as directory:
        output = Path(directory) / "preview.webp"
        subprocess.run([
            "ffmpeg", "-v", "error", "-nostdin", "-i", str(args.image),
            "-frames:v", "1", "-c:v", "libwebp", "-quality", "88", str(output),
        ], check=True, timeout=30)
        payload = output.read_bytes()
    if len(payload) > 1_800_000:
        raise SystemExit("Normalized image exceeds 1.8 MB.")
    digest = hashlib.sha256(payload).hexdigest()
    picture = base64.b64encode(payload).decode("ascii")
    html = (
        '<!doctype html><html lang="hu"><meta charset="utf-8">'
        '<meta name="viewport" content="width=device-width,initial-scale=1">'
        '<style>body{font:1rem system-ui;background:#171122;color:#f9e9d1;margin:2rem}'
        'img{display:block;max-width:min(100%,40rem);max-height:72vh;object-fit:contain;'
        'background:repeating-conic-gradient(#5a5164 0% 25%,#393044 0% 50%) 0 0/12px 12px}'
        'code{overflow-wrap:anywhere}</style>'
        f'<title>{args.slot}</title><h1>{args.slot}</h1>'
        f'<p>{width} × {height} px · {len(payload)} B</p>'
        f'<img alt="{args.slot}" src="data:image/webp;base64,{picture}">'
        f'<p><code>{asset}</code></p><p><code>{digest}</code></p></html>'
    )
    args.preview.write_text(html, encoding="utf-8")
    print(f"{asset} {digest}")
    if args.install is not None:
        if args.install != digest:
            raise SystemExit("Reviewed SHA-256 did not match.")
        target = ROOT / asset
        with tempfile.NamedTemporaryFile(
            dir=target.parent, prefix=f".{target.name}.", delete=False,
        ) as temp:
            temp.write(payload)
            staged = Path(temp.name)
        staged.replace(target)


if __name__ == "__main__":
    main()
