#!/usr/bin/env bash
set -euo pipefail

ROOT="${1:-third_party/android-airplay-server}"
GRADLE_FILE="$ROOT/app/build.gradle.kts"
STRINGS_FILE="$ROOT/app/src/main/res/values/strings.xml"
THEME_FILE="$ROOT/app/src/main/kotlin/io/github/jqssun/airplay/ui/theme/Theme.kt"
MAIN_SCREEN_FILE="$ROOT/app/src/main/kotlin/io/github/jqssun/airplay/ui/MainScreen.kt"

python3 - "$GRADLE_FILE" "$STRINGS_FILE" "$THEME_FILE" "$MAIN_SCREEN_FILE" <<'PY'
from pathlib import Path
import sys

gradle_path, strings_path, theme_path, main_screen_path = map(Path, sys.argv[1:5])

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
theme = theme.replace(old_import, old_import + "import androidx.compose.ui.graphics.Color\n", 1)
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

main_screen = main_screen_path.read_text()
old_import = "import androidx.compose.ui.unit.dp\n"
if old_import not in main_screen:
    raise SystemExit("MainScreen dp import anchor not found")
if "import androidx.compose.ui.unit.sp" not in main_screen:
    main_screen = main_screen.replace(old_import, old_import + "import androidx.compose.ui.unit.sp\n", 1)

old_idle = """                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        Icon(
                            imageVector = if (connections > 0) Icons.Default.CastConnected else Icons.Default.Cast,
                            contentDescription = null,
                            modifier = Modifier.size(64.dp),
                            tint = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.5f)
                        )
                        Spacer(Modifier.height(12.dp))
                        Text(
                            text = if (grant) stringResource(R.string.local_network_desc) else when (state) {
                                ServerState.STOPPED -> stringResource(R.string.server_stopped)
                                ServerState.RUNNING -> stringResource(R.string.waiting_for_connection)
                                ServerState.ERROR -> stringResource(R.string.error_starting_server)
                            },
                            style = MaterialTheme.typography.bodyLarge,
                            color = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.7f),
                            textAlign = TextAlign.Center,
                            modifier = Modifier.padding(horizontal = 24.dp)
                        )
                    }"""
new_idle = """                    Column(
                        modifier = Modifier.fillMaxWidth().padding(horizontal = 32.dp, vertical = 24.dp),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.Center
                    ) {
                        Box(
                            modifier = Modifier
                                .size(112.dp)
                                .clip(CircleShape)
                                .background(Color(0xFF60D812).copy(alpha = 0.12f)),
                            contentAlignment = Alignment.Center
                        ) {
                            Icon(
                                imageVector = Icons.Default.Cast,
                                contentDescription = null,
                                modifier = Modifier.size(64.dp),
                                tint = Color(0xFF60D812)
                            )
                        }
                        Spacer(Modifier.height(22.dp))
                        Text(
                            text = "GECKO CAST",
                            style = MaterialTheme.typography.headlineLarge,
                            fontWeight = FontWeight.ExtraBold,
                            color = MaterialTheme.colorScheme.onSurface,
                            letterSpacing = 2.sp
                        )
                        Spacer(Modifier.height(8.dp))
                        Text(
                            text = if (grant) stringResource(R.string.local_network_desc) else when (state) {
                                ServerState.STOPPED -> stringResource(R.string.server_stopped)
                                ServerState.RUNNING -> stringResource(R.string.waiting_for_connection)
                                ServerState.ERROR -> stringResource(R.string.error_starting_server)
                            },
                            style = MaterialTheme.typography.titleLarge,
                            color = MaterialTheme.colorScheme.onSurface,
                            textAlign = TextAlign.Center
                        )
                        Spacer(Modifier.height(18.dp))
                        Surface(
                            color = Color(0xFF60D812).copy(alpha = 0.12f),
                            shape = RoundedCornerShape(50)
                        ) {
                            Row(
                                modifier = Modifier.padding(horizontal = 18.dp, vertical = 10.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Box(
                                    Modifier.size(9.dp).clip(CircleShape)
                                        .background(if (state == ServerState.RUNNING && !grant) Color(0xFF60D812) else MaterialTheme.colorScheme.error)
                                )
                                Spacer(Modifier.width(10.dp))
                                Text(
                                    text = if (state == ServerState.RUNNING && !grant) "AIRPLAY ГОТОВ" else "ПРОВЕРЬТЕ СОСТОЯНИЕ ПРИЁМНИКА",
                                    style = MaterialTheme.typography.labelLarge,
                                    fontWeight = FontWeight.Bold,
                                    color = MaterialTheme.colorScheme.onSurface
                                )
                            }
                        }
                        Spacer(Modifier.height(28.dp))
                        Text(
                            text = "КАК ПОДКЛЮЧИТЬСЯ",
                            style = MaterialTheme.typography.labelLarge,
                            fontWeight = FontWeight.Bold,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            letterSpacing = 1.5.sp
                        )
                        Spacer(Modifier.height(12.dp))
                        Text(
                            text = "На iPhone или iPad откройте «Повтор экрана» и выберите эту панель.",
                            style = MaterialTheme.typography.bodyLarge,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            textAlign = TextAlign.Center,
                            modifier = Modifier.widthIn(max = 680.dp)
                        )
                        Spacer(Modifier.height(8.dp))
                        Text(
                            text = "Устройство: $serverName",
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.75f),
                            textAlign = TextAlign.Center
                        )
                    }"""
if old_idle not in main_screen:
    raise SystemExit("Idle screen source block did not match; refusing to patch")
main_screen = main_screen.replace(old_idle, new_idle, 1)
main_screen_path.write_text(main_screen)
PY

find "$ROOT/app/src/main/kotlin" -name '*.kt' -exec sed -i \
  -e 's/Build.VERSION_CODES.CINNAMON_BUN/37/g' \
  -e 's/Manifest.permission.ACCESS_LOCAL_NETWORK/"android.permission.ACCESS_LOCAL_NETWORK"/g' {} +

mkdir -p "$ROOT/app/src/main/res/drawable"
cat > "$ROOT/app/src/main/res/drawable/ic_gecko_cast.xml" <<'XML'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="512dp"
    android:height="512dp"
    android:viewportWidth="512"
    android:viewportHeight="512">
    <path android:fillColor="#032314" android:pathData="M0,0h512v512h-512z"/>
    <path android:fillColor="#60D812" android:pathData="M86,340c-40,-18 -57,-56 -39,-91c8,-16 24,-28 43,-31c-5,34 7,57 34,68c20,8 42,3 57,-12c16,-16 18,-39 8,-59c-8,-17 -23,-28 -42,-31c21,-38 62,-57 103,-49c49,10 80,54 76,103c-3,36 -23,66 -55,81c-25,12 -52,13 -78,3c-27,31 -68,39 -107,18z"/>
    <path android:fillColor="#032314" android:pathData="M139,221a30,30 0,1 0,60 0a30,30 0,1 0,-60 0"/>
    <path android:fillColor="#FFFFFF" android:pathData="M153,211a9,9 0,1 0,18 0a9,9 0,1 0,-18 0"/>
    <path android:fillColor="#032314" android:pathData="M222,221a30,30 0,1 0,60 0a30,30 0,1 0,-60 0"/>
    <path android:fillColor="#FFFFFF" android:pathData="M236,211a9,9 0,1 0,18 0a9,9 0,1 0,-18 0"/>
    <path android:fillColor="#F4A51C" android:pathData="M180,145c20,-16 53,-16 73,0c-17,7 -42,8 -73,0z"/>
    <path android:fillColor="#FFFFFF" android:pathData="M342,116h92v62h-16v-46h-60v46h-16z"/>
    <path android:fillColor="#FFFFFF" android:pathData="M348,201c18,-18 48,-18 66,0l-11,11c-12,-12 -32,-12 -44,0z"/>
    <path android:fillColor="#FFFFFF" android:pathData="M365,222c9,-9 23,-9 32,0l-11,11c-3,-3 -7,-3 -10,0z"/>
    <path android:fillColor="#60D812" android:pathData="M376,246a8,8 0,1 0,16 0a8,8 0,1 0,-16 0"/>
    <path android:fillColor="#60D812" android:pathData="M150,376c43,23 99,23 142,0l-12,31c-39,19 -82,19 -121,0z"/>
</vector>
XML
sed -i 's|android:icon="@mipmap/ic_launcher"|android:icon="@drawable/ic_gecko_cast"|' "$ROOT/app/src/main/AndroidManifest.xml"
sed -i 's|android:roundIcon="@mipmap/ic_launcher_round"|android:roundIcon="@drawable/ic_gecko_cast"|' "$ROOT/app/src/main/AndroidManifest.xml"

echo "Prepared Gecko Cast branded AirPlay receiver and waiting screen."
