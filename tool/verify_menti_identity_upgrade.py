"""Replace the pinned 4.1.1 REVIEW with a same-key 5.0.0 REVIEW on a CI emulator."""
import argparse
import hashlib
import json
import subprocess
import tempfile
from pathlib import Path
from xml.etree import ElementTree

from android33_device_ui import DeviceUI, REVIEW, adb, prefs, require_emulator

BASE = 'aaf5b02858541a8806730d6648dcf6e80ce68269'
ROOT = Path(__file__).resolve().parents[1]
XML = 'shared_prefs/FlutterSharedPreferences.xml'


def show_home(ui):
    ui.start(REVIEW)
    # On some cold CI boots the system launcher reports its own ANR over the
    # running review app. Only dismiss this specific, unrelated process dialog.
    if ui.nodes("Pixel Launcher isn't responding"):
        print("Dismissing the emulator's Pixel Launcher dialog.", flush=True)
        ui.click('Close app', top=False)
    ui.visible('Menti’s home')


def package_info():
    return adb('shell', 'dumpsys', 'package', REVIEW).decode()


def fixture():
    day = '2026-11-01'
    return {
        'mennyiment_locale_v1': 'en',
        'mennyiment_reduce_motion_v1': True,
        'mennyiment_universe_mute_v1': True,
        'mennyiment_star_run_record_v1': 5,
        'mennyiment_life_complete_room_v1': {
            'v': 1, 'done': [0, 1], 'decor': ['starLamp'], 'lastDay': day,
        },
        'mennyiment_life_profile_v1': {
            'v': 1, 'tone': 'calm', 'voice': False, 'volume': 0.5,
            'memory': True, 'favorite': 'rhythm', 'goal': 'Listen to music',
        },
        'mennyiment_savings_goals_v1': [{
            'id': 'fixture', 'title': 'Trip', 'savedFt': 8000,
            'targetFt': 80000, 'emoji': '🎯', 'future': {'keep': True},
        }],
        'mennyiment_access_v1': {'version': 1, 'audience': 'adult', 'complete': True},
        'mennyiment_complete_look_v1': {
            'version': 2, 'active': True, 'look': 'girl-base-v1',
            'acquired': ['future:kept'], 'announced': [],
        },
        'mennyiment_drinks_v1': [{
            'name': '4.1.1 upgrade fixture', 'ml': 250, 'percent': 0,
            'time': '2026-11-01T12:00:00', 'priceFt': 0, 'future': 'keep',
        }],
        'mennyiment_menti_xp_v2': {'xp': 10, 'days': [day], 'completed': []},
        'mennyiment_menti_journey_v1': {
            'version': 1, 'best': 3, 'days': [day], 'last': day,
        },
        'mennyiment_mai_menti_rhythm_v1': {
            'version': 1, 'best': 3, 'days': [day], 'last': day,
            'dailyScores': {day: 3},
        },
    }


def capture_performance(evidence, label):
    (evidence / f'{label}-memory.txt').write_bytes(
        adb('shell', 'dumpsys', 'meminfo', REVIEW),
    )
    (evidence / f'{label}-frames.txt').write_bytes(
        adb('shell', 'dumpsys', 'gfxinfo', REVIEW, 'framestats'),
    )


def seed_legacy():
    data = fixture()
    xml = ElementTree.Element('map')
    for key, value in data.items():
        name = 'flutter.' + key
        if isinstance(value, bool):
            ElementTree.SubElement(xml, 'boolean', name=name, value=str(value).lower())
        elif isinstance(value, int):
            ElementTree.SubElement(xml, 'int', name=name, value=str(value))
        else:
            entry = ElementTree.SubElement(xml, 'string', name=name)
            entry.text = value if isinstance(value, str) else json.dumps(value, separators=(',', ':'))
    adb('shell', 'run-as', REVIEW, 'mkdir', '-p', 'shared_prefs')
    subprocess.run(
        ['adb', 'shell', 'run-as', REVIEW, 'sh', '-c', f'"cat > {XML}"'],
        input=ElementTree.tostring(xml, encoding='utf-8', xml_declaration=True),
        check=True,
        timeout=30,
    )
    return {'flutter.' + key for key in data}


def digest(path):
    with path.open('rb') as file:
        return hashlib.file_digest(file, 'sha256').hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('candidate', type=Path)
    parser.add_argument('evidence', type=Path)
    args = parser.parse_args()
    require_emulator()
    ui = DeviceUI(args.evidence)
    subprocess.run(['git', 'fetch', '--depth=1', 'origin', BASE], cwd=ROOT, check=True)
    with tempfile.TemporaryDirectory(prefix='mennyiment-41-upgrade-') as temp:
        source = Path(temp) / 'source'
        output = Path(temp) / 'apk'
        subprocess.run(['git', 'worktree', 'add', '--detach', source, BASE], cwd=ROOT, check=True)
        try:
            subprocess.run([
                'python3', 'tool/build_menti_alive_preview.py', '--home', '--universe',
                '--platform', 'apk', '--output', output,
            ], cwd=source, check=True)
            baseline = output / 'app-debug.apk'
            baseline_hash = digest(baseline)
            adb('install', baseline)
            assert 'versionName=4.1.1' in package_info()
            protected = seed_legacy()
            show_home(ui)
            ui.screen('4.1.1-before')
            capture_performance(args.evidence, '4.1.1')
            ui.stop(REVIEW)
            before = prefs(REVIEW)
            adb('install', '-r', args.candidate.resolve())
            assert 'versionName=5.0.0' in package_info()
            show_home(ui)
            ui.screen('5.0.0-after')
            capture_performance(args.evidence, '5.0.0')
            ui.stop(REVIEW)
            after = prefs(REVIEW)
            assert all(after[key] == before[key] for key in protected), 'A legacy value changed'
            result = {
                'baselineCommit': BASE,
                'baselineSha256': baseline_hash,
                'candidateSha256': digest(args.candidate),
                'protectedPreferences': sorted(protected),
                'retainedAfterProcessRestart': True,
                'sameKeyReplacement': True,
                'physicalDevice': False,
            }
            (args.evidence / 'upgrade.json').write_text(json.dumps(result, indent=2) + '\n')
        finally:
            subprocess.run(['git', 'worktree', 'remove', '--force', source], cwd=ROOT, check=True)


if __name__ == '__main__':
    main()
