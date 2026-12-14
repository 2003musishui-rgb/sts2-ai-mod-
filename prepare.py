"""校验上游包，在独立目录重建本地模组源码和编译依赖。"""
import hashlib
import io
import subprocess
import urllib.request
import zipfile
from pathlib import Path

root = Path(__file__).resolve().parent
work = root / "work"


def unpack(name, url, sha):
    archive = root / (name + ".zip")
    data = archive.read_bytes() if archive.exists() else urllib.request.urlopen(url, timeout=90).read()
    if hashlib.sha256(data).hexdigest() != sha.lower():
        raise ValueError(name + " 校验失败，请核对归档版本")
    with zipfile.ZipFile(io.BytesIO(data)) as z:
        for item in z.namelist():
            if name == "src":
                rel = item.split("/", 1)[-1]
                if rel.startswith(("AiTeammateCode/Live/", "AiTeammateCode/Voice/")):
                    continue
            z.extract(item, work / name)


if work.exists():
    raise SystemExit("work 目录已存在，请先保留改动并更名，再重新生成")
unpack("src", "https://codeload.github.com/YuWan886/STS2-AiTeammate/zip/refs/tags/v2.5.1",
       "935271598CAA09A32CB98AAD1198EF7C81C7F8B21CBD8DAF8F96456B318BF142")
for package, version, sha in [
    ("mono.cecil", "0.11.6", "D2A23832AAA948BA9A01ACC42B5726E34C5F995958F1B30D45C0E7C70B3A72D5"),
    ("godot.sourcegenerators", "4.5.1", "E147582628401C818EAD11BCABB58329D4E62B69A1ACFD1C3C1A247949C3E954"),
]:
    name = package + "." + version
    unpack(name, f"https://api.nuget.org/v3-flatcontainer/{package}/{version}/{name}.nupkg", sha)
source = work / "src/STS2-AiTeammate-2.5.1"
subprocess.run(["git", "apply", "--no-index", "--directory=" + source.relative_to(root).as_posix(), "--whitespace=nowarn", str(root / "changes.patch")],
               cwd=root, check=True)
if "GeminiCombatTokens" not in (source / "AiTeammateCode/Settings/AiSettings.cs").read_text(encoding="utf8"):
    raise RuntimeError("源码补丁未生效")
print("源码及依赖已就绪")

