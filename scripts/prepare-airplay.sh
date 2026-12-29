#!/usr/bin/env bash
set -euo pipefail

ROOT="${1:-third_party/android-airplay-server}"
GRADLE_FILE="$ROOT/app/build.gradle.kts"
STRINGS_FILE="$ROOT/app/src/main/res/values/strings.xml"
THEME_FILE="$ROOT/app/src/main/kotlin/io/github/jqssun/airplay/ui/theme/Theme.kt"

python3 - "$GRADLE_FILE" "$STRINGS_FILE" "$THEME_FILE" <<'PY'
from pathlib import Path
import sys

gradle_path, strings_path, theme_path = map(Path, sys.argv[1:4])

gradle = gradle_path.read_text()
gradle = gradle.replace("compileSdk = 37", "compileSdk = 36")
gradle = gradle.replace("targetSdk = 37", "targetSdk = 36")
gradle = gradle.replace(
    'applicationId = "io.github.jqssun.airplay"',
    'applicationId = "com.geckotouch.cast"',
)
if 'applicationId = "com.geckotouch.cast"' not in gradle:
    raise SystemExit("Failed to set Gecko Cast application ID")
gradle_path.write_text(gradle)

strings = strings_path.read_text()
replacements = {
    '<string name="app_name">AirPlay Server</string>':
        '<string name="app_name">Gecko Cast</string>',
    '<string name="notification_channel">AirPlay Service</string>':
        '<string name="notification_channel">Gecko Cast</string>',
    '<string name="notification_title">AirPlay Server Running</string>':
        '<string name="notification_title">Gecko Cast is running</string>',
    '<string name="notification_text">Accepting AirPlay connections</string>':
        '<string name="notification_text">Ready for wireless screen sharing</string>',
}
for old, new in replacements.items():
    if old not in strings:
        raise SystemExit(f"Expected branding string not found: {old}")
    strings = strings.replace(old, new)
strings_path.write_text(strings)

theme = theme_path.read_text()
old_import = "import androidx.compose.material3.MaterialTheme\n"
if old_import not in theme:
    raise SystemExit("Theme import anchor not found")
theme = theme.replace(
    old_import,
    old_import + "import androidx.compose.material3.darkColorScheme\nimport androidx.compose.ui.graphics.Color\n",
    1,
)
start = theme.index("@Composable\nfun AirPlayTheme(")
theme = theme[:start] + """private val GeckoCastDarkColors = darkColorScheme(
    primary = Color(0xFF60D812),
    onPrimary = Color(0xFF17200F),
    secondary = Color(0xFF067D06),
    onSecondary = Color.White,
    background = Color(0xFF171A17),
    onBackground = Color(0xFFF4F7F1),
    surface = Color(0xFF222722),
    onSurface = Color(0xFFF4F7F1),
)

@Composable
fun AirPlayTheme(
    darkTheme: Boolean = true,
    content: @Composable () -> Unit
) {
    MaterialTheme(colorScheme = GeckoCastDarkColors, content = content)
}
"""
theme_path.write_text(theme)
PY

find "$ROOT/app/src/main/kotlin" -name '*.kt' -exec sed -i \
  -e 's/Build.VERSION_CODES.CINNAMON_BUN/37/g' \
  -e 's/Manifest.permission.ACCESS_LOCAL_NETWORK/"android.permission.ACCESS_LOCAL_NETWORK"/g' {} +

echo "Prepared Gecko Cast branded AirPlay receiver."
