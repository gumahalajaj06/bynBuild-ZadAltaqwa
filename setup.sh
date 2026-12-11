#!/usr/bin/env bash
set -e
flutter create --org com.gumah --project-name zad_altaqwa --platforms android,ios .
python3 tools/patch_platforms.py

# ---- ملفات الأذان (اختيارية) ----
HAS=false; HASF=false
mkdir -p android/app/src/main/res/raw
if [ -f assets/adhan/adhan.mp3 ]; then
  cp assets/adhan/adhan.mp3 android/app/src/main/res/raw/adhan.mp3; HAS=true
fi
if [ -f assets/adhan/adhan_fajr.mp3 ]; then
  cp assets/adhan/adhan_fajr.mp3 android/app/src/main/res/raw/adhan_fajr.mp3; HASF=true
fi
cat > lib/config.dart <<CFG
// مولَّد تلقائياً بواسطة setup.sh
const bool hasAdhan = $HAS;
const bool hasFajrAdhan = $HASF;
CFG
echo "adhan=$HAS fajr=$HASF"

flutter pub get
dart run flutter_launcher_icons
echo "تم. شغّل: flutter run"
