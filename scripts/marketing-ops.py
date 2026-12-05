#!/usr/bin/env python3
"""
STEAL & SURVIVE 2027 (v2.5.0-rc1) — Persistent Marketing Operating System CLI.
Manages & validates:
  - marketing/ops-state.json (backlog, approval queue, campaigns, experiments, weekly review)
  - marketing/competitor-tracker.json (publicly observed competitor benchmark snapshots)
  - marketing/creator-partnerships.csv (zero-PII creator outreach tracker)
  - Promotional asset inventory under assets/marketing/roblox_ready_v25/
  - Optional FFmpeg vertical 9:16 (1080x1920) clip processing command generator

NOTE: This is an offline CLI workflow helper — NOT a 24/7 background daemon,
and it NEVER publishes to TikTok, YouTube, Instagram, Discord, or Roblox automatically!
"""

import argparse
import csv
import json
import os
import shutil
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OPS_STATE = os.path.join(ROOT, "marketing", "ops-state.json")
COMP_TRACKER = os.path.join(ROOT, "marketing", "competitor-tracker.json")
CREATOR_CSV = os.path.join(ROOT, "marketing", "creator-partnerships.csv")
READY_V25 = os.path.join(ROOT, "assets", "marketing", "roblox_ready_v25")

MAX_ROBLOX_THUMB_BYTES = 3 * 1024 * 1024  # Official Roblox 3 MB ceiling


def cmd_validate() -> int:
    assert os.path.exists(OPS_STATE), "Missing marketing/ops-state.json"
    assert os.path.exists(COMP_TRACKER), "Missing marketing/competitor-tracker.json"
    assert os.path.exists(CREATOR_CSV), "Missing marketing/creator-partnerships.csv"

    with open(OPS_STATE, "r", encoding="utf-8") as f:
        ops = json.load(f)
    assert ops["version"] == "3.0.0-final-rc"
    assert ops["authorized_budget_chf"] == 0, "Budget MUST remain CHF 0!"
    assert ops["auto_publish_enabled"] is False, "Auto-publish MUST remain disabled!"
    assert ops["autonomous_24_7_daemon"] is False, "Do not claim false 24/7 daemon!"
    for item in ops.get("approval_queue", []):
        assert item.get("status") in {"PENDING_HUMAN_APPROVAL", "DRAFT", "HOLD"}, f"Unsafe status: {item}"

    with open(COMP_TRACKER, "r", encoding="utf-8") as f:
        comp = json.load(f)
    games = comp.get("games", [])
    assert len(games) >= 20, f"Expected >= 20 tracked public Roblox games, got {len(games)}"

    with open(CREATOR_CSV, "r", encoding="utf-8") as f:
        rows = list(csv.DictReader(f))
        assert len(rows) >= 1
        for r in rows:
            # Privacy check: never store scraped private email addresses
            assert "@" not in (r.get("contact_note") or ""), "Private emails must NOT be stored in repo!"

    # Verify all 6 required 1920x1080 thumbnails + icon exist and are < 3 MB
    expected_assets = [
        "thumb_1_legendary_discovery_1920x1080.jpg",
        "thumb_2_epic_base_defense_1920x1080.jpg",
        "thumb_3_rare_evolution_1920x1080.jpg",
        "thumb_4_multiplayer_collection_1920x1080.jpg",
        "thumb_5_massive_rift_event_1920x1080.jpg",
        "thumb_6_ultimate_base_progression_1920x1080.jpg",
        "game_icon_v25_512x512.png",
        "social_avatar_1080x1080.jpg",
        "vertical_9x16_template_1080x1920.jpg",
        "update_announcement_banner_1920x1080.jpg",
    ]
    for name in expected_assets:
        p = os.path.join(READY_V25, name)
        assert os.path.exists(p), f"Missing promotional asset: {p}"
        sz = os.path.getsize(p)
        assert 10_000 < sz < MAX_ROBLOX_THUMB_BYTES, f"Asset size out of bounds: {name} ({sz} B)"

    print(
        f"[marketing-ops] OK — ops-state clean (CHF 0, auto_publish=false), "
        f"{len(games)} public competitor records, {len(expected_assets)} Roblox/social assets verified (<3 MB)."
    )
    return 0


def cmd_video_pipeline(input_mp4: str, output_mp4: str, subtitle_srt: str) -> int:
    has_ffmpeg = shutil.which("ffmpeg") is not None
    print(f"[marketing-ops] FFmpeg installed in current environment: {has_ffmpeg}")
    print("[marketing-ops] Ready-to-run vertical 9:16 (1080x1920, 60fps, H.264/AAC) FFmpeg command:")
    vf = (
        "scale=1080:1920:force_original_aspect_ratio=increase,"
        "crop=1080:1920,"
        "unsharp=3:3:0.3"
    )
    if subtitle_srt:
        vf += f",subtitles={subtitle_srt}:force_style='FontSize=18,PrimaryColour=&H00FFFFFF,OutlineColour=&H00000000,Outline=2,Alignment=2,MarginV=110'"
    cmd = (
        f'ffmpeg -i "{input_mp4}" -vf "{vf}" '
        f'-c:v libx264 -preset medium -crf 20 -r 60 -pix_fmt yuv420p '
        f'-c:a aac -b:a 192k -movflags +faststart "{output_mp4}"'
    )
    print(f"  {cmd}")
    if not has_ffmpeg:
        print("  NOTE: Video file NOT rendered here because FFmpeg & real Studio gameplay footage are unavailable in this sandbox.")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="SS27 Marketing Operating System CLI (CHF 0, manual approval required)")
    parser.add_argument("--validate", action="store_true", help="Validate marketing OS files and assets")
    parser.add_argument("--video-cmd", action="store_true", help="Print vertical 9:16 FFmpeg conversion command")
    parser.add_argument("--input", default="raw_gameplay_16x9.mp4")
    parser.add_argument("--output", default="short_1080x1920_vertical.mp4")
    parser.add_argument("--subs", default="")
    args = parser.parse_args()

    if args.video_cmd:
        return cmd_video_pipeline(args.input, args.output, args.subs)
    return cmd_validate()


if __name__ == "__main__":
    sys.exit(main())
