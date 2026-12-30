"""Build in a temporary directory, then check every embedded script against source."""
from pathlib import Path
from tempfile import TemporaryDirectory
import hashlib, subprocess, sys
import xml.etree.ElementTree as ET

project = Path(__file__).resolve().parent
with TemporaryDirectory() as temp:
    root = Path(temp)
    for path in [project / "build.py", *project.glob("*.luau")]:
        (root / path.name).write_bytes(path.read_bytes())
    subprocess.run([sys.executable, "build.py"], cwd=root, check=True)
    places = list(root.glob("*.rbxlx"))
    assert len(places) == 1, places
    place = places[0]
    tree = ET.parse(place)
    expected = sorted(f.read_text(encoding="utf-8-sig") for f in project.glob("*.luau"))
    actual = sorted(node.text or "" for node in tree.findall(".//ProtectedString[@name='Source']"))
    assert expected == actual and all(actual), "Missing, duplicated or changed Luau source"
    ids = [node.get("referent") for node in tree.iter("Item")]
    assert len(set(ids)) == len(ids), "Duplicate instance ID"
    print(place.name, len(actual), "scripts verified", hashlib.sha256(place.read_bytes()).hexdigest())
