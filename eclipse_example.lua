local Eclipse = loadstring(readfile("eclipse_UI.txt"))()
local win = Eclipse.new({ Name = "Eclipse", Theme = "Red" })

local page = win:Page({ Name = "Controls", Icon = "sliders-vertical", About = "Every control you can use" })
local toggles = page:Card({ Name = "Toggles", Column = "Left" })
toggles:Switch({ Label = "With a keybind", Keybind = "F", Changed = function(on) print(on) end })
toggles:Action({ Label = "Action", Style = "Primary", Run = function() win:Toast({ Name = "Done" }) end })

local sliders = page:Card({ Name = "Sliders", Column = "Right" })
sliders:Range({ Label = "Range", Min = 0, Max = 1000, Value = 420, Changed = print })

local fields = page:Card({ Name = "Fields", Column = "Right" })
fields:Select({ Label = "Mode", Options = { "Automatic", "Manual" }, Value = "Automatic", Changed = print })
fields:Field({ Label = "Name", Hint = "Type here", Changed = print })
