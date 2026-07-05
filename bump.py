from pathlib import Path
path = Path(".version-build")
data = {}
for line in path.read_text(encoding="utf-8").splitlines():
    if "=" in line:
        key, value = line.split("=", 1)
        data[key.strip()] = value.strip()
build = int(data["BUILD"]) + 1
path.write_text(f'VERSION={data["VERSION"]}\nBUILD={build}\n', encoding="utf-8")
print(f'Bumped build to {build}')