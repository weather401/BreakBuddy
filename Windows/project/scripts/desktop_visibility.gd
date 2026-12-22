extends RefCounted

const SESSION_UNAVAILABLE := 1
const FULLSCREEN := 2


static func should_show(user_visible: bool, hide_in_fullscreen: bool, system_state: int) -> bool:
	var fullscreen := (system_state & FULLSCREEN) != 0
	return user_visible and session_available(system_state) and (not hide_in_fullscreen or not fullscreen)


## Screen sleep and a locked or switched-away session stop the clock; hiding the pet does not.
static func session_available(system_state: int) -> bool:
	return (system_state & SESSION_UNAVAILABLE) == 0
