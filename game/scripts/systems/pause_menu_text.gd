## Text of the first row of the game menu and of Back buttons (GDD 12.1): "Back to <screen name>".
class_name PauseMenuText
extends RefCounted


## "Back to <screen name>" for a screen script name ("node_tree_screen", "summary", "main_menu", ...); an unknown
## screen falls back to the Realm's name.
static func back(screen_name: String) -> String:
	var key := "ui.screen." + screen_name
	var shown := str(TranslationServer.translate(key))
	if shown == key:
		shown = str(TranslationServer.translate("ui.screen.realm"))
	return str(TranslationServer.translate("ui.menu.back_to")).format({"screen": shown})
