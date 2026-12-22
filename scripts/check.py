from pathlib import Path
import re, sys
root = Path("OpenDente")
required = {
    "Views/SettingsView.swift": ["登录时启动", "启用巡航模式", "过热保护"],
    "Views/PopoverView.swift": ["放电至上限", "退出"],
    "Models/BatteryState.swift": ["剩余时间", "已充满"],
    "Services/NotificationService.swift": ["已达到充电上限", "放电完成"],
}
errors = []
for path, words in required.items():
    for word in words:
        if word not in (root / path).read_text():
            errors.append(f"{path} 缺少 {word}")
for f in root.rglob("*.swift"):
    for n, line in enumerate(f.read_text().splitlines(), 1):
        if line.strip().startswith("//") or "Logger(" in line:
            continue
        if "Views" in f.parts or "content.title =" in line or "content.body =" in line or (f.name == "BatteryState.swift" and "return " in line):
            line = line.split("//", 1)[0]
            for s in re.findall(r'"([^"]*)"', line):
                if s.startswith(("CFBundle", "Tahoe (", "USB-PD", "OpenDente 测试")):
                    continue
                if re.match(r"[A-Z][a-z]+(?: |$)", s) and not re.search("[一-鿿]", s):
                    errors.append(f"{f}:{n} 请检查英文文案 {s}")
if errors:
    sys.exit("\n".join(errors))
