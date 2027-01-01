"""Static project checks only. This cannot substitute for Xcode or a security audit."""
import pathlib, plistlib, re
root = pathlib.Path(__file__).resolve().parents[1]
apple = root / "apple"
project = (apple/"RemoteLab.xcodeproj/project.pbxproj").read_text()
objects = re.findall(r"^\s*([A-F0-9]{24}) = ", project, re.M)
assert len(set(objects)) == len(objects)
assert set(objects) == set(re.findall(r"\b[A-F0-9]{24}\b", project))
assert project.count("isa = PBXNativeTarget;") == 2
for target in ("PhoneLab","MacLab"):
    with (apple/f"{target}.plist").open("rb") as fp:
        info = plistlib.load(fp)
    assert info["NSBonjourServices"] == ["_mactoslab._tcp"]
    assert info["NSLocalNetworkUsageDescription"]
    assert ("NSCameraUsageDescription" in info) == (target == "PhoneLab")
    assert f"INFOPLIST_FILE = {target}.plist;" in project
sources = sorted((apple/"Sources").glob("*.swift"))
assert {f.name for f in sources} == set(re.findall(r"path = (\w+.swift);",project))
text = "\n".join(f.read_text() for f in sources)
for token in ["CGEvent(", "Process()", "URLSession.", "NSPasteboard", "UIPasteboard", "print("]:
    assert token not in text,token
for token in ["acceptLocalOnly = true", "requiredInterfaceType = .wifi",
              "TLS_PSK_WITH_AES_128_GCM_SHA256", "desktopIndependentWindow: target",
              "case .frame: return 2_097_152", "SecRandomCopyBytes"]:
    assert token in text,token
print(f"Static checks passed: {len(objects)} project objects, {len(sources)} Swift files, two plists")
