#!/usr/bin/env bash
# CC0 model ve sesleri GitHub depolarindan indirir (depoda tutulmaz). Repo kokunden calistir.
set -e
M=godot/assets/models
A=godot/assets/audio
mkdir -p "$M" "$A"
T=$(mktemp -d)
clone() { git clone -q --depth 1 "https://github.com/$1.git" "$T/$2"; }
get() { # get <ad> <hedef> <dizin...>
  name="$1"; dest="$2"; shift 2
  f=$(find "$@" \( -name "$name.glb" -o -name "$name.gltf.glb" -o -name "$name.ogg" \) | head -1)
  test -n "$f" || { echo "EKSIK: $name"; exit 1; }
  cp "$f" "$dest"
}
clone KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0 kk
get Knight "$M/knight.glb" "$T/kk"
clone Vuena/free-low-poly-characters-cc0 vu
get blocky_09_zombie "$M/zombie.glb" "$T/vu"
clone Ariescar/gobkit-free-assets gk
for n in TreeHigh001 TreeHigh002 TreeHigh003 TreeMed001 TreeMed002 TreeMed003 TreeLow001 TreeLow002 TreeLow003 TreeLow004 Bush001 Bush002 Rock001 Rock002 Rock003 Grass001 Grass002 Grass003 Reed001 Reed002 Cliff001 Cliff002 Cliff003 Mountain001 Mountain002 Mountain003 MountainFar001 MountainFar002 MountainFar003 minion-c01 minion-d01 Bat; do
  get "$n" "$M/$(echo "$n" | tr A-Z a-z).glb" "$T/gk"
done
clone KayKit-Game-Assets/KayKit-Dungeon-Remastered-1.0 kd
for n in chest crates_stacked box_large box_small barrel_large barrier barrier_half pillar table_medium torch_lit; do
  get "$n" "$M/$n.glb" "$T/kd"
done
clone Boyquotes/kenney-impact-sounds-for-godot ki
clone Boyquotes/kenney-rpg-audio-for-godot kr
for n in impact_wood_medium_000 impact_wood_heavy_000 impact_wood_heavy_004 impact_plank_medium_000 impact_mining_000 drop_leather impact_punch_medium_002 impact_punch_heavy_002 impact_soft_heavy_001 footstep_grass_000 footstep_grass_001 impact_bell_heavy_000 chop knife_slice handle_coins metal_latch creak_1 book_flip_1 metal_pot_1 door_open_1; do
  get "$n" "$A/$n.ogg" "$T/ki" "$T/kr"
done
clone ereborstudios/kenney-ui-pack kui
cp "$T/kui/sounds/click1.ogg" "$T/kui/sounds/click2.ogg" "$A/"

# .gltf + .bin + doku (KayKit): getg <ad> <hedef_dizin> <kaynak_dizin>
getg() {
  f=$(find "$3" -path "*Assets/gltf/$1.gltf" | head -1)
  test -n "$f" || { echo "EKSIK: $1"; exit 1; }
  mkdir -p "$2"
  cp "$f" "${f%.gltf}.bin" "$2/"
  cp "$(dirname "$f")"/*.png "$2/"
}
clone KayKit-Game-Assets/KayKit-City-Builder-Bits-1.0 kc
for n in building_A building_B building_C building_D building_E building_F building_G building_H car_hatchback car_police car_sedan car_stationwagon car_taxi dumpster firehydrant streetlight trash_A trash_B watertower bench box_A box_B; do
  getg "$n" "$M/city" "$T/kc"
done
clone KayKit-Game-Assets/KayKit-Halloween-Bits-1.0 kh
for n in tree_dead_large tree_dead_medium tree_dead_small fence fence_broken gravestone lantern_standing; do
  getg "$n" "$M/hw" "$T/kh"
done
for n in axe_1handed crossbow_1handed arrow; do
  getg "$n" "$M/wp" "$T/kk"
done
# arayuz simgeleri (game-icons.net, CC BY 3.0) ve yazi tipi (OFL)
mkdir -p godot/assets/icons godot/assets/fonts
for p in delapouite/sharp-axe delapouite/canned-fish delapouite/water-flask lorc/bandage-roll delapouite/barricade lorc/campfire delapouite/wood-pile delapouite/stone-pile lorc/metal-bar sbed/health-normal delapouite/steak lorc/sprint delapouite/shambling-zombie lorc/compass delapouite/backpack delapouite/bow-arrow carl-olsen/crossbow delapouite/plain-arrow sbed/water-drop lorc/hammer-nails delapouite/revolver; do
  curl -sSL --fail -o "godot/assets/icons/$(echo "$p" | tr '/' '_').svg" "https://raw.githubusercontent.com/game-icons/icons/master/$p.svg" || { echo "EKSIK SIMGE: $p"; exit 1; }
done
sed -i 's|<path d="M0 0h512v512H0z"/>||' godot/assets/icons/*.svg
curl -sSL --fail -o godot/assets/fonts/BebasNeue-Regular.ttf "https://raw.githubusercontent.com/google/fonts/main/ofl/bebasneue/BebasNeue-Regular.ttf"
# Quaternius Ultimate Stylized Nature (CC0): agac, cali, kaya. Dokular 4096 px oldugu icin kucultulur. Inmezse oyun Gobkit ile calisir.
Q=godot/ultimate-stylized-nature
if git clone -q --depth 1 --filter=blob:none --sparse https://github.com/walterpalladino/godot-quaternius-ultimate-stylized-nature.git "$T/qn" && git -C "$T/qn" sparse-checkout set ultimate-stylized-nature; then
  QS="$T/qn/ultimate-stylized-nature"
  rm -rf "$Q"; mkdir -p "$Q/sources/Textures"
  cp -r "$QS/materials" "$QS/prefabs" "$Q/"
  cp -r "$QS/sources/FBX" "$Q/sources/"
  for f in "$QS"/sources/Textures/*.png; do
    convert "$f" -resize '512x512>' "$Q/sources/Textures/$(basename "$f")" || cp "$f" "$Q/sources/Textures/"
  done
  find "$Q" -name "*.import" -delete
  echo "Quaternius doga paketi hazir"
else echo "Quaternius doga paketi indirilemedi, atlandi"; fi
# Kullanici paketleri (Quaternius, CC0): depodaki paketler/ klasorunden acilir. Yoksa oyun eski zombi ve silahlarla calisir.
mkdir -p "$M/sv"
if [ -f paketler/universal_animation_library_2standard.zip ]; then
  unzip -joq paketler/universal_animation_library_2standard.zip "*Unreal-Godot/UAL2_Standard.glb" -d "$M" && mv -f "$M/UAL2_Standard.glb" "$M/ual2.glb"
else echo "paketler/universal_animation_library_2standard.zip yok, atlandi"; fi
if [ -f paketler/survival_pack_-_sept_2020.zip ]; then
  unzip -joq paketler/survival_pack_-_sept_2020.zip "*FBX/Pistol_1.fbx" "*FBX/BearTrap_Closed.fbx" "*FBX/BearTrap_Open.fbx" -d "$M/sv"
else echo "paketler/survival_pack_-_sept_2020.zip yok, atlandi"; fi
# Poly Haven (CC0) zemin dokusu: sadece derleme sunucusunda erisilebilir. Indirilemezse oyun dokusuz calisir.
mkdir -p godot/assets/textures
python3 - <<'PYEOF' || echo "Poly Haven dokusu indirilemedi, atlandi"
import json, urllib.request
d = json.load(urllib.request.urlopen("https://api.polyhaven.com/files/aerial_grass_rock", timeout=30))
for key, name in (("Diffuse", "albedo"), ("nor_gl", "normal")):
    urllib.request.urlretrieve(d[key]["1k"]["jpg"]["url"], "godot/assets/textures/ground_%s.jpg" % name)
print("Poly Haven zemin dokusu indirildi")
PYEOF
echo "Modeller: $(ls $M | wc -l), sesler: $(ls $A | wc -l)"
