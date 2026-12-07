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
for n in impact_wood_medium_000 impact_wood_heavy_000 impact_wood_heavy_004 impact_plank_medium_000 impact_mining_000 impact_punch_medium_002 impact_punch_heavy_002 impact_soft_heavy_001 footstep_grass_000 footstep_grass_001 impact_bell_heavy_000 chop knife_slice handle_coins metal_latch creak_1 book_flip_1 metal_pot_1 door_open_1; do
  get "$n" "$A/$n.ogg" "$T/ki" "$T/kr"
done
echo "Modeller: $(ls $M | wc -l), sesler: $(ls $A | wc -l)"
