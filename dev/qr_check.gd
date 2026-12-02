extends SceneTree
## Dev tool: writes the UN link QR code to dev/qr.png for scanning tests.
func _init() -> void:
	var qr: GDScript = load("res://scripts/ui/qr.gd")
	qr.texture("https://www.un.org/sustainabledevelopment/hunger/", 8).get_image().save_png("res://dev/qr.png")
	quit()
