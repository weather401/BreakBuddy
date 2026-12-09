extends VBoxContainer

signal pack_selected(pack: IdleRoomWallPack)
signal pack_enabled_changed(enabled: bool)

var pack: IdleRoomWallPack
var enabled := false
var _toggle := CheckButton.new()
var _name := Label.new()
var _status := Label.new()


func _ready() -> void:
	add_theme_constant_override("separation", 12)
	_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_name)
	_toggle.text = "使用墙面素材"
	_toggle.toggled.connect(pack_enabled_changed.emit)
	add_child(_toggle)
	var import_button := Button.new()
	import_button.text = "导入墙面素材…"
	import_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	add_child(import_button)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_status)
	var dialog := FileDialog.new()
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	dialog.use_native_dialog = true
	add_child(dialog)
	dialog.file_selected.connect(_import_pack)
	import_button.pressed.connect(func():
		dialog.title = tr("选择墙面素材的 JSON 清单")
		dialog.filters = PackedStringArray(["*.json ; " + tr("牛马的一天 素材清单")])
		dialog.popup_centered_ratio())
	refresh()


func refresh() -> void:
	_name.text = pack.title if pack != null else "尚未导入素材"
	_toggle.disabled = pack == null
	_toggle.set_pressed_no_signal(pack != null and enabled)


func _import_pack(path: String) -> void:
	var candidate := IdleRoomWallPack.import_manifest(path)
	if candidate == null:
		_status.text = "导入失败。请核对清单、PNG 和墙面坐标。"
		return
	if candidate.save() != OK:
		_status.text = "无法保存这套素材。"
		return
	_status.text = "已导入完整小屋墙面。"
	pack_selected.emit(candidate)
