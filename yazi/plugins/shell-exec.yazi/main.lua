-- Run the hovered shell script detached (like AppImages).
-- Non-shell files fall back to the default `open` action.

local function entry()
	local h = cx.active.current.hovered
	local path = h and tostring(h.path)

	if not path or not path:match("%.sh$") then
		ya.emit("open", {})
		return
	end

	local _, err = Command("sh")
		:arg({ "-c", 'chmod +x "$1" && exec "$1"', "sh", path })
		:cwd(tostring(h.path:parent()))
		:stdin(Command.NULL)
		:stdout(Command.NULL)
		:stderr(Command.NULL)
		:spawn()

	if err then
		ya.notify({ title = "shell-exec", content = "Failed to run: " .. err, level = "error", timeout = 5 })
	end
end

return { entry = entry }
