templates="${GODOT_TEMPLATES:-$HOME/Library/Application Support/Godot/export_templates/4.7.2.stable}"
export HOME="$PWD/tools/host" CFFIXED_USER_HOME="$PWD/tools/host" IDLEROOM_OFFLINE_VALIDATION=1
data="$HOME/Library/Application Support"
mkdir -p "$data/BreakBuddy$PWD/project" "$data/Godot/export_templates"
if [ ! -e "$data/Godot/export_templates/4.7.2.stable" ]; then
    ln -sfn "$templates" "$data/Godot/export_templates/4.7.2.stable"
fi
