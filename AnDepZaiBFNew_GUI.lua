-- AnDepZai Hub GUI (UI Only - Empty Functions / Callbacks)
-- Extracted cleanly from deobfuscated source

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()

local Window = Fluent:CreateWindow({
  Title = "AnDepZai Hub",
  SubTitle = "By TrongNguyen",
  TabWidth = 155,
  Size = UDim2.fromOffset(555, 320),
  Acrylic = false,
  Theme = "Dark",
  MinimizeKey = Enum.KeyCode.LeftControl
})

-- Sea Detection (for Select Island / Select Material / Select Boss dropdown lists)
local PlaceId = game.PlaceId
local World1 = (PlaceId == 2753915549)
local World2 = (PlaceId == 4442272183)
local World3 = (PlaceId == 7449423635)


-- ============================================================
-- Tab Shop
-- ============================================================
local Shop = Window:AddTab({ Title = "Tab Shop", Icon = "" })
Shop:AddButton({
  Title = "Redeem Code",
  Callback = function() end
})
Shop:AddButton({
  Title = "Teleport Old World",
  Callback = function() end
})
Shop:AddButton({
  Title = "Teleport New World",
  Callback = function() end
})
Shop:AddButton({
  Title = "Teleport Third Sea",
  Callback = function() end
})
Shop:AddParagraph({ Title = "Fighting Shop", Content = string.rep("-", 21) })
Shop:AddButton({
  Title = "Black Leg",
  Callback = function() end
})
Shop:AddButton({
  Title = "Fishman Karate",
  Callback = function() end
})
Shop:AddButton({
  Title = "Electro",
  Callback = function() end
})
Shop:AddButton({
  Title = "Dragon Breath",
  Callback = function() end
})
Shop:AddButton({
  Title = "SuperHuman",
  Callback = function() end
})
Shop:AddButton({
  Title = "Death Step",
  Callback = function() end
})
Shop:AddButton({
  Title = "Sharkman Karate",
  Callback = function() end
})
Shop:AddButton({
  Title = "Electric Claw",
  Callback = function() end
})
Shop:AddButton({
  Title = "Dragon Talon",
  Callback = function() end
})
Shop:AddButton({
  Title = "God Human",
  Callback = function() end
})
Shop:AddButton({
  Title = "Sanguine Art",
  Callback = function() end
})
Shop:AddParagraph({ Title = "Abilities Shop", Content = string.rep("-", 21) })
Shop:AddButton({
  Title = "Skyjump [ $10,000 Beli ]",
  Callback = function() end
})
Shop:AddButton({
  Title = "Buso Haki [ $25,000 Beli ]",
  Callback = function() end
})
Shop:AddButton({
  Title = "Observation haki [ $750,000 Beli ]",
  Callback = function() end
})
Shop:AddButton({
  Title = "Soru [ $100,000 Beli ]",
  Callback = function() end
})
Shop:AddParagraph({ Title = "Misc Shop", Content = string.rep("-", 21) })
Shop:AddButton({
  Title = "Buy Refund Stat (2500F)",
  Callback = function() end
})
Shop:AddButton({
  Title = "Buy Reroll Race (3000F)",
  Callback = function() end
})
Shop:AddButton({
  Title = "Buy Ghoul Race",
  Callback = function() end
})
Shop:AddButton({
  Title = "Buy Cyborg Race (2500F)",
  Callback = function() end
})

-- ============================================================
-- Tab Status And Server
-- ============================================================
local Server = Window:AddTab({ Title = "Tab Status And Server", Icon = "" })
Server:AddParagraph({ Title = "Time Zone", Content = "" })
Server:AddParagraph({ Title = "Time", Content = "" })
Server:AddParagraph({ Title = "Mirage Island", Content = "Status: " })
Server:AddParagraph({ Title = "Kitsune Island", Content = "Status: " })
Server:AddParagraph({ Title = "Prehistoric Island", Desc = "Status: " })
Server:AddParagraph({ Title = "Frozen Dimension", Content = "Status: " })
Server:AddParagraph({ Title = "Dimension Killed", Content = "" })
Server:AddParagraph({ Title = "Rip_Indra", Content = "Status: " })
Server:AddParagraph({ Title = "Dough King", Content = "Status: " })
Server:AddParagraph({ Title = "Elite Hunter", Content = "Status: " })
Server:AddParagraph({ Title = "Full Moon", Content = "" })
Server:AddParagraph({ Title = "Legendary Sword", Content = "Status: " })
Server:AddParagraph({ Title = "Bone", Content = "" })
Server:AddInput("Input", {
  Title = "Input Job Id",
  Default = "",
  Placeholder = "Paste Job Id",
  Numeric = false,
  Finished = false,
  Callback = function(Value) end
})
Server:AddToggle("Toggle", { Title = "Spam Join", Default = false }):OnChanged(function(Value) end)
Server:AddButton({
  Title = "Join Server",
  Callback = function() end
})
Server:AddButton({
  Title = "Copy JobId",
  Callback = function() end
})
Server:AddButton({
  Title = "Rejoin Server",
  Callback = function() end
})
Server:AddButton({ Title = "Hop Server", Callback = function() end })

-- ============================================================
-- Tab Local Player
-- ============================================================
local LGa = Window:AddTab({ Title = "Tab Local Player", Icon = "" })
LGa:AddButton({ Title = "Stop Tween", Callback = function() end })
LGa:AddButton({
  Title = "Show Item",
  Description = "I'm Still Fixing....",
  Callback = function() end
})
LGa:AddButton({
  Title = "Open Devil Fruit Shop [ Mirage ]",
  Description = "I'm Still Fixing....",
  Callback = function() end
})
LGa:AddButton({
  Title = "Open Devil Fruit Shop",
  Description = "I'm Still Fixing....",
  Callback = function() end
})
LGa:AddButton({
  Title = "Open Title",
  Callback = function() end
})
LGa:AddButton({
  Title = "Open Color",
  Callback = function() end
})
LGa:AddButton({ Title = "Boost FPS", Callback = function() end })
LGa:AddDropdown("Dropdown", {
  Title = "auto Stats",
  Values = { "Melee", "Defense", "Sword", "Gun", "Fruit" },
  Multi = false
}):OnChanged(function(Value) end)
LGa:AddSlider("Slider", {
  Title = "Point Stats",
  Description = "",
  Default = 1,
  Min = 1,
  Max = 1000,
  Rounding = 0,
  Callback = function(Value) end
})
LGa:AddToggle("Toggle", { Title = "Auto Stats", Default = false }):OnChanged(function(Value) end)
LGa:AddButton({
  Title = "Change Team To Pirates",
  Callback = function() end
})
LGa:AddButton({
  Title = "Change Team To Marines",
  Callback = function() end
})
LGa:AddToggle("Toggle", {
  Title = "Auto Summon Cake Prince",
  Description = "When you attack 500 monsters, you will automatically summon Cake Prince",
  Default = true
}):OnChanged(function(Value) end)
LGa:AddToggle("Toggle", { Title = "Black Screen", Default = false }):OnChanged(function(Value) end)
LGa:AddToggle("Toggle", { Title = "White Screen", Default = false }):OnChanged(function(Value) end)
LGa:AddToggle("Toggle", { Title = "Hide Mob", Default = false }):OnChanged(function(Value) end)
LGa:AddToggle("Toggle", { Title = "Remove Dame Text", Default = true }):OnChanged(function(Value) end)
LGa:AddToggle("Toggle", { Title = "Remove Notification", Default = false }):OnChanged(function(Value) end)
LGa:AddToggle("Toggle", { Title = "Auto Rejoin On Kick", Default = false }):OnChanged(function(Value) end)
LGa:AddButton({
  Title = "Rain Fruit",
  Callback = function() end
})
if World1 then
  LGa:AddDropdown("Dropdown", {
  Title = "Select Island",
  Values = {
  "WindMill",
  "Marine",
  "Middle Town",
  "Jungle",
  "Pirate Village",
  "Desert",
  "Snow Island",
  "MarineFord",
  "Colosseum",
  "Sky Island 1",
  "Sky Island 2",
  "Sky Island 3",
  "Prison",
  "Magma Village",
  "Under Water Island",
  "Fountain City",
  "Shank Room",
  "Mob Island"
},
  Multi = false,
  Default = false
}):OnChanged(function(Value) end)
elseif World2 then
  LGa:AddDropdown("Dropdown", {
  Title = "Select Island",
  Values = {
  "The Cafe",
  "Frist Spot",
  "Dark Area",
  "Flamingo Mansion",
  "Flamingo Room",
  "Green Zone",
  "Factory",
  "Colossuim",
  "Zombie Island",
  "Two Snow Mountain",
  "Punk Hazard",
  "Cursed Ship",
  "Ice Castle",
  "Forgotten Island",
  "Ussop Island",
  "Mini Sky Island"
},
  Multi = false,
  Default = false
}):OnChanged(function(Value) end)
else
  LGa:AddDropdown("Dropdown", {
  Title = "Select Island",
  Values = {
  "Mansion",
  "Port Town",
  "Great Tree",
  "Castle On The Sea",
  "MiniSky",
  "Hydra Island",
  "Floating Turtle",
  "Haunted Castle",
  "Ice Cream Island",
  "Peanut Island",
  "Cake Island",
  "Cocoa Island",
  "Candy Island",
  "Tiki Outpost"
},
  Multi = false,
  Default = false
}):OnChanged(function(Value) end)
end
LGa:AddToggle("Toggle", { Title = "Teleport Island", Default = false }):OnChanged(function(Value) end)

-- ============================================================
-- Setting Farm
-- ============================================================
local Settings = Window:AddTab({ Title = "Setting Farm", Icon = "" })
Settings:AddDropdown("DropdownFarm", {
  Title = "Select Weapon",
  Values = { "Melee", "Sword", "Blox Fruit" },
  Multi = false
}):OnChanged(function(Value) end)
Settings:AddToggle("Toggle", { Title = "Auto Turn On Buso", Default = true }):OnChanged(function(Value) end)
Settings:AddToggle("Toggle", { Title = "Auto Turn On Race V4", Default = false }):OnChanged(function(Value) end)
Settings:AddToggle("Toggle", { Title = "Auto Turn On Race V3", Default = false }):OnChanged(function(Value) end)
Settings:AddToggle("Toggle", { Title = "Auto Set Spawn Point", Default = false }):OnChanged(function(Value) end)
Settings:AddToggle("Toggle", { Title = "Anti AFK", Default = true }):OnChanged(function(Value) end)
Settings:AddToggle("Toggle", { Title = "Reset Teleport", Default = false }):OnChanged(function(Value) end)
Settings:AddToggle("Bypass TP", { Title = "Stop Reset Teleport When Have Legendary", Default = false }):OnChanged(function(Value) end)
Settings:AddToggle("Toggle", { Title = "Fast Attack", Default = true }):OnChanged(function(Value) end)
Settings:AddToggle("Toggle", { Title = "Bring Mob", Default = false }):OnChanged(function(Value) end)
Settings:AddToggle("Toggle", {
  Title = "Spin Position",
  Description = "Spin Position When Farm",
  Default = false
}):OnChanged(function(Value) end)
Settings:AddSlider("Slider", {
  Title = "Farm Distance",
  Default = 15,
  Min = 0,
  Max = 30,
  Rounding = 5,
  Callback = function(Value) end
})
Settings:AddToggle("Toggle", { Title = "Auto Reduce Lag Farm Safely", Default = true }):OnChanged(function(Value) end)
Settings:AddToggle("Toggle", {
  Title = "Anti Cheat Farming",
  Description = "This feature helps you Farm safely without being detected",
  Default = true
}):OnChanged(function(Value) end)

-- ============================================================
-- Tab Farming
-- ============================================================
local Main = Window:AddTab({ Title = "Tab Farming", Icon = "" })
Main:AddButton({
  Title = "TrongNguyen Hub Script Discord",
  Callback = function() end
})
Main:AddParagraph({ Title = "Main Farm", Content = string.rep("-", 21) })
Main:AddDropdown("DropdownFarm", {
  Title = "Select Method Farm",
  Values = { "Farm Level", "Farm Bone", "Farm Katakuri" },
  Multi = false
}):OnChanged(function(Value) end)
Main:AddToggle("Toggle", { Title = "Start Farm", Default = false }):OnChanged(function(Value) end)
Main:AddParagraph({ Title = "Farming Material", Content = string.rep("-", 21) })
local MaterialList = {}
if World1 then
  MaterialList = { "Leather + Scrap Metal", "Angel Wings", "Magma Ore", "Fish Tail" }
elseif World2 then
  MaterialList = {
  "Leather + Scrap Metal",
  "Radioactive Material",
  "Ectoplasm",
  "Mystic Droplet",
  "Magma Ore",
  "Vampire Fang"
}
elseif World3 then
  MaterialList = {
  "Leather + Scrap Metal",
  "Demonic Wisp",
  "Conjured Cocoa",
  "Dragon Scale",
  "Gunpowder",
  "Fish Tail",
  "Mini Tusk"
}
end
Main:AddDropdown("MaterialListMon", { Title = "Select Material", Values = MaterialList, Multi = false }):OnChanged(function(Value) end)
Main:AddToggle("Toggle", { Title = "Farm Material", Default = false }):OnChanged(function(Value) end)
Main:AddParagraph({ Title = "Mastery Farm", Content = string.rep("-", 21) })
Main:AddSlider("Slider", {
  Title = "Select Health [ % ]",
  Default = 30,
  Min = 0,
  Max = 100,
  Rounding = 5,
  Callback = function(Value) end
})
Main:AddDropdown("DropdownFarm", {
  Title = "Select Method Farm Mastery",
  Values = { "Blox Fruit", "Gun" },
  Multi = false
}):OnChanged(function(Value) end)
Main:AddToggle("Toggle", { Title = "Auto Farm Mastery", Default = false }):OnChanged(function(Value) end)
Main:AddToggle("Toggle", { Title = "Skill Z", Default = true }):OnChanged(function(Value) end)
Main:AddToggle("Toggle", { Title = "Skill X", Default = false }):OnChanged(function(Value) end)
Main:AddToggle("Toggle", { Title = "Skill C", Default = false }):OnChanged(function(Value) end)
Main:AddToggle("Toggle", { Title = "Skill V", Default = false }):OnChanged(function(Value) end)
Main:AddToggle("Toggle", { Title = "Skill F", Default = false }):OnChanged(function(Value) end)

-- ============================================================
-- Tab Stack Farm
-- ============================================================
local Stack = Window:AddTab({ Title = "Tab Stack Farm", Icon = "" })
Stack:AddDropdown("DropdownFarm", {
  Title = "Select Melee",
  Values = {
  "Superhuman",
  "DeathStep",
  "Sharkman Karate",
  "Electric Claw",
  "Dragon Talon",
  "GodHuman"
},
  Multi = false
}):OnChanged(function(Value) end)
Stack:AddToggle("Toggle", { Title = "Auto Get Melee", Default = false }):OnChanged(function(Value) end)
Stack:AddToggle("Toggle", { Title = "Teleport To Fruit", Default = false }):OnChanged(function(Value) end)
Stack:AddToggle("Toggle", { Title = "Teleport To Fruit [ Hop Server ]", Default = false }):OnChanged(function(Value) end)
Stack:AddToggle("Toggle", { Title = "Auto New World", Default = false }):OnChanged(function(Value) end)
Stack:AddToggle("Toggle", { Title = "Auto Third World", Default = false }):OnChanged(function(Value) end)
Stack:AddToggle("Toggle", { Title = "Auto Factory", Default = false }):OnChanged(function(Value) end)
Stack:AddToggle("Toggle", { Title = "Auto Pirate Raid", Default = false }):OnChanged(function(Value) end)
Stack:AddToggle("Toggle", { Title = "Auto Elite Hunter", Default = false }):OnChanged(function(Value) end)
Stack:AddToggle("Toggle", {
  Title = "Hop Server Elite Hunter",
  Description = "Find New Elite Hunter Server",
  Default = false
}):OnChanged(function(Value) end)
Stack:AddToggle("Toggle", { Title = "Auto Touch Pad Haki", Default = false }):OnChanged(function(Value) end)
Stack:AddToggle("Toggle", { Title = "Auto Rip Indra", Default = false }):OnChanged(function(Value) end)
Stack:AddToggle("Toggle", { Title = "Auto Soul Reaper", Default = false }):OnChanged(function(Value) end)
Stack:AddToggle("Toggle", { Title = "Auto Pray", Default = false }):OnChanged(function(Value) end)
Stack:AddToggle("Toggle", { Title = "Auto Try Luck", Default = false }):OnChanged(function(Value) end)
Stack:AddToggle("Toggle", { Title = "Auto Dough King", Default = false }):OnChanged(function(Value) end)
Stack:AddToggle("Toggle", { Title = "Auto Darkbeard", Default = false }):OnChanged(function(Value) end)

-- ============================================================
-- Tab Farming Other
-- ============================================================
local Other = Window:AddTab({ Title = "Tab Farming Other", Icon = "" })
Other:AddParagraph({ Title = "Quest Dragon", Content = "" })
Other:AddButton({
  Title = "Teleport To Dragon Dojo",
  Callback = function() end
})
Other:AddToggle("Toggle", { Title = "Auto Quest Dojo Trainer", Default = false }):OnChanged(function(Value) end)
Other:AddToggle("Toggle", { Title = "Auto Upgrade Dragon Talon", Default = false }):OnChanged(function(Value) end)
Other:AddToggle("Toggle", { Title = "Auto Attack Hydra Mob And Collect Ember", Default = false }):OnChanged(function(Value) end)
Other:AddToggle("Toggle", { Title = "Auto Collect FireFlower", Default = false }):OnChanged(function(Value) end)
Other:AddParagraph({ Title = "Farm Chest", Content = string.rep("-", 21) })
Other:AddToggle("ToggleChest", { Title = "Auto Chest", Default = false }):OnChanged(function(Value) end)
Other:AddToggle("Toggle", { Title = "Stop When Have God's Chalice& Fist Of Darkness", Default = false }):OnChanged(function(Value) end)
Other:AddParagraph({ Title = "Farm Observation", Content = string.rep("-", 21) })
Other:AddParagraph({ Title = "Observation Level", Content = "" })
Other:AddToggle("Toggle", { Title = "Auto UP Observation V2", Default = false }):OnChanged(function(Value) end)
Other:AddToggle("Toggle", { Title = "Farm Observation", Default = false }):OnChanged(function(Value) end)
Other:AddParagraph({ Title = "Auto Boss", Content = string.rep("-", 21) })
local tableBoss = {}
if World1 then
  tableBoss = {
  "The Gorilla King",
  "Bobby",
  "Yeti",
  "Mob Leader",
  "Vice Admiral",
  "Warden",
  "Chief Warden",
  "Swan",
  "Magma Admiral",
  "Fishman Lord",
  "Wysper",
  "Thunder God",
  "Cyborg",
  "Saber Expert"
}
elseif World2 then
  tableBoss = {
  "Diamond",
  "Jeremy",
  "Fajita",
  "Don Swan",
  "Smoke Admiral",
  "Cursed Captain",
  "Darkbeard",
  "Order",
  "Awakened Ice Admiral",
  "Tide Keeper"
}
elseif World3 then
  tableBoss = {
  "Stone",
  "Island Empress",
  "Kilo Admiral",
  "Captain Elephant",
  "Beautiful Pirate",
  "rip_indra True Form",
  "Longma",
  "Soul Reaper",
  "Cake Queen",
  "Cake Prince",
  "Dough King"
}
end
Other:AddDropdown("Dropdown", { Title = "Select Boss", Values = tableBoss, Multi = false }):OnChanged(function(Value) end)
Other:AddToggle("Toggle", { Title = "Auto Kill Boss", Default = false }):OnChanged(function(Value) end)
Other:AddToggle("Toggle", { Title = "Auto Kill All Boss", Default = false }):OnChanged(function(Value) end)

-- ============================================================
-- Tab Fruit And Raid
-- ============================================================
local Blog = Window:AddTab({ Title = "Tab Fruit And Raid", Icon = "" })
Blog:AddToggle("Toggle", { Title = "Random Devil Fruit", Default = false }):OnChanged(function(Value) end)
Blog:AddToggle("Toggle", { Title = "Auto Store Fruit", Default = false }):OnChanged(function(Value) end)
local FruitList = {
  "Rocket-Rocket",
  "Spin-Spin",
  "Blade-Blade",
  "Spring-Spring",
  "Bomb-Bomb",
  "Smoke-Smoke",
  "Spike-Spike",
  "Flame-Flame",
  "Falcon-Falcon",
  "Ice-Ice",
  "Sand-Sand",
  "Dark-Dark",
  "Diamond-Diamond",
  "Light-Light",
  "Rubber-Rubber",
  "Barrier-Barrier",
  "Ghost-Ghost",
  "Magma-Magma",
  "Quake-Quake",
  "Buddha-Buddha",
  "Love-Love",
  "Spider-Spider",
  "Sound-Sound",
  "Phoenix-Phoenix",
  "Portal-Portal",
  "Rumble-Rumble",
  "Pain-Pain",
  "Blizzard-Blizzard",
  "Gravity-Gravity",
  "T-Rex-T-Rex",
  "Mammoth-Mammoth",
  "Dough-Dough",
  "Shadow-Shadow",
  "Venom-Venom",
  "Gas-Gas",
  "Control-Control",
  "Spirit-Spirit",
  "Leopard-Leopard",
  "Yeti-Yeti",
  "Kitsune-Kitsune",
  "Dragon-Dragon"
}
Blog:AddDropdown("Dropdown", { Title = "Blox Fruit Sniper Shop", Values = FruitList, Multi = false }):OnChanged(function(Value) end)
Blog:AddToggle("Toggle", { Title = "Buy Blox Fruit Sniper Shop", Default = false }):OnChanged(function(Value) end)
Blog:AddParagraph({ Title = "Raids", Content = string.rep("-", 21) })
Blog:AddDropdown("Dropdown", {
  Title = "Select Raid",
  Values = {
  "Dark",
  "Sand",
  "Magma",
  "Rumble",
  "Flame",
  "Ice",
  "Light",
  "Quake",
  "Buddha",
  "Spider",
  "Phoenix",
  "Dough"
},
  Multi = false
}):OnChanged(function(Value) end)
Blog:AddToggle("Toggle", { Title = "Get Fruit In Inventory Low Beli", Default = false }):OnChanged(function(Value) end)
Blog:AddToggle("Toggle", { Title = "Auto Raid", Default = false }):OnChanged(function(Value) end)
Blog:AddToggle("Toggle", { Title = "Auto Awaken Fruit", Default = false }):OnChanged(function(Value) end)
Blog:AddButton({
  Title = "Teleport To Lab",
  Description = "",
  Callback = function() end
})
Blog:AddButton({
  Title = "Teleport To Lab",
  Description = "",
  Callback = function() end
})

-- ============================================================
-- Tab Sea Event
-- ============================================================
local Sea = Window:AddTab({ Title = "Tab Sea Event", Icon = "" })
Sea:AddSlider("SliderSpeedBoat", {
  Title = "Ship Speed",
  Default = 300,
  Min = 0,
  Max = 1000,
  Rounding = 1,
  Callback = function(Value) end
})
local ListSeaZone = { "Zone 1", "Zone 2", "Zone 3", "Zone 4", "Zone 5", "Zone 6" }
Sea:AddDropdown("zoneselect", {
  Title = "Select Zone",
  Values = ListSeaZone,
  Multi = false,
  Default = false
}):OnChanged(function(Value) end)
local ListSeaBoat = {
  "Guardian",
  "PirateGrandBrigade",
  "MarineGrandBrigade",
  "PirateBrigade",
  "MarineBrigade",
  "PirateSloop",
  "MarineSloop",
  "BeastHunter"
}
Sea:AddDropdown("selectthuyen", {
  Title = "Select Boat",
  Values = ListSeaBoat,
  Multi = false,
  Default = false
}):OnChanged(function(Value) end)
Sea:AddDropdown("boattween", {
  Title = "Speed Tween Boat",
  Values = { "180", "200", "250", "300", "325", "350" },
  Multi = false,
  Default = 300
}):OnChanged(function(Value) end)
Sea:AddToggle("Toggle", { Title = "Auto Penetrate Rocks When Boat Runs", Default = true }):OnChanged(function(Value) end)
Sea:AddToggle("Toggle", { Title = "Auto Sea Event", Default = false }):OnChanged(function(Value) end)
Sea:AddToggle("Toggle", { Title = "Auto Shark", Default = false }):OnChanged(function(Value) end)
Sea:AddToggle("Toggle", { Title = "Auto Piranha", Default = false }):OnChanged(function(Value) end)
Sea:AddToggle("Toggle", { Title = "Auto Fish Crew", Default = false }):OnChanged(function(Value) end)
Sea:AddToggle("Toggle", { Title = "Auto Ghost Ship", Default = false }):OnChanged(function(Value) end)
Sea:AddToggle("Toggle", { Title = "Auto Pirate Brigade", Default = false }):OnChanged(function(Value) end)
Sea:AddToggle("Toggle", { Title = "Auto Pirate Grand Brigade", Default = false }):OnChanged(function(Value) end)
Sea:AddToggle("Toggle", { Title = "Auto Terror Shark", Default = false }):OnChanged(function(Value) end)
Sea:AddToggle("Toggle", { Title = "Auto Sea Beast", Default = false }):OnChanged(function(Value) end)
Sea:AddParagraph({ Title = "Kitsune Event", Content = string.rep("-", 21) })
Sea:AddToggle("Toggle", { Title = "Teleport To Kitsune Island", Default = false }):OnChanged(function(Value) end)
Sea:AddToggle("Toggle", { Title = "Auto Summon Soul EmBer", Default = false }):OnChanged(function(Value) end)
Sea:AddToggle("Toggle", { Title = "Auto Collect Azure Wisp", Default = false }):OnChanged(function(Value) end)
Sea:AddSlider("Slider", {
  Title = "Set Azure Ember",
  Default = 20,
  Min = 0,
  Max = 25,
  Rounding = 5,
  Callback = function(Value) end
})
Sea:AddToggle("Toggle", {
  Title = "Auto Trade Azure Ember",
  Default = false,
  Callback = function(Value) end
})
Sea:AddButton({
  Title = "Trade Azure Wisp",
  Callback = function() end
})
Sea:AddParagraph({ Title = "Leviathan Event", Content = string.rep("-", 21) })
Sea:AddButton({
  Title = "Buy Spy",
  Callback = function() end
})
Sea:AddToggle("Toggle", { Title = "Teleport To Frozen Dimension", Default = false }):OnChanged(function(Value) end)
Sea:AddToggle("Toggle", { Title = "Auto Attack Leviathan", Default = false }):OnChanged(function(Value) end)

-- ============================================================
-- Tab Setting Select Skill
-- ============================================================
local ChooseSkill = Window:AddTab({ Title = "Tab Setting Select Skill", Icon = "" })
ChooseSkill:AddParagraph({ Title = "Setting Sea Event", Content = string.rep("-", 21) })
ChooseSkill:AddParagraph({ Title = "Activating Skill Event,\nAnd Skill Leviathan Flawless Fusion" })
ChooseSkill:AddToggle("Toggle", { Title = "Select Use Fruit", Default = true }):OnChanged(function(Value) end)
ChooseSkill:AddToggle("Toggle", { Title = "Select Use Melee", Default = true }):OnChanged(function(Value) end)
ChooseSkill:AddToggle("Toggle", { Title = "Select Use Sword", Default = true }):OnChanged(function(Value) end)
ChooseSkill:AddToggle("Toggle", { Title = "Select Use Gun", Default = true }):OnChanged(function(Value) end)
ChooseSkill:AddParagraph({ Title = "Activate Weapon Farm Event,\nClick to Activate" })
ChooseSkill:AddParagraph({ Title = "Setting Skill Fruit", Content = string.rep("-", 21) })
ChooseSkill:AddToggle("Toggle", { Title = "Skill Fruit Z", Default = true }):OnChanged(function(Value) end)
ChooseSkill:AddToggle("Toggle", { Title = "Skill Fruit X", Default = true }):OnChanged(function(Value) end)
ChooseSkill:AddToggle("Toggle", { Title = "Skill Fruit C", Default = true }):OnChanged(function(Value) end)
ChooseSkill:AddToggle("Toggle", { Title = "Skill Fruit V", Default = false }):OnChanged(function(Value) end)
ChooseSkill:AddToggle("Toggle", { Title = "Skill Fruit F", Default = false }):OnChanged(function(Value) end)
ChooseSkill:AddParagraph({ Title = "Use To Enable Skill Fruit,\nPlease Select Correct" })
ChooseSkill:AddParagraph({ Title = "Setting Skill Melee", Content = string.rep("-", 21) })
ChooseSkill:AddToggle("Toggle", { Title = "Skill Melee Z", Default = true }):OnChanged(function(Value) end)
ChooseSkill:AddToggle("Toggle", { Title = "Skill Melee X", Default = true }):OnChanged(function(Value) end)
ChooseSkill:AddToggle("Toggle", { Title = "Skill Melee C", Default = true }):OnChanged(function(Value) end)
ChooseSkill:AddParagraph({ Title = "Use To Enable Skill Melee,\nPlease Select Correct" })
ChooseSkill:AddParagraph({ Title = "Setting Skill Sword And Gun", Content = string.rep("-", 21) })
ChooseSkill:AddToggle("Toggle", { Title = "Sword And Gun Skill Z", Default = true }):OnChanged(function(Value) end)
ChooseSkill:AddToggle("Toggle", { Title = "Sword And Gun Skill X", Default = true }):OnChanged(function(Value) end)
ChooseSkill:AddParagraph({ Title = "Use To Enable Skill Sword and Gun,\nPlease Select Correct" })

-- ============================================================
-- Tab Volcanic Event
-- ============================================================
local Volcanic = Window:AddTab({ Title = "Tab Volcanic Event", Icon = "" })
Volcanic:AddButton({
  Title = "Destroy Lava In Prehistoric Island",
  Callback = function() end
})
Volcanic:AddButton({
  Title = "Crafting Volcanic Magnet",
  Callback = function() end
})
Volcanic:AddToggle("MyToggle", { Title = "Teleport Prehistoric Island", Default = false }):OnChanged(function(Value) end)
Volcanic:AddToggle("Toggle", { Title = "Auto Event Volcano Island Defense", Default = false }):OnChanged(function(Value) end)
Volcanic:AddToggle("Toggle", { Title = "Auto Kill Aura Golems", Default = false }):OnChanged(function(Value) end)
Volcanic:AddToggle("Toggle", { Title = "Auto Collect Bone", Default = false }):OnChanged(function(Value) end)
Volcanic:AddToggle("Toggle", { Title = "Auto Collect Egg", Default = false }):OnChanged(function(Value) end)
Volcanic:AddParagraph({ Title = "Setting Skill Volcano Island", Content = string.rep("-", 21) })
Volcanic:AddToggle("Toggle", { Title = "Auto Use Skill Melee", Default = false }):OnChanged(function(Value) end)
Volcanic:AddToggle("Toggle", { Title = "Auto Use Skill Sword", Default = false }):OnChanged(function(Value) end)
Volcanic:AddToggle("Toggle", { Title = "Auto Use Skill Gun", Default = false }):OnChanged(function(Value) end)

-- ============================================================
-- Tab Upgrade Race
-- ============================================================
local Race = Window:AddTab({ Title = "Tab Upgrade Race", Icon = "" })
Race:AddParagraph({ Title = "Race Draco", Content = string.rep("-", 21) })
Race:AddToggle("Toggle", { Title = "Teleport To The Draco Clan Trial Door", Default = false }):OnChanged(function(Value) end)
Race:AddParagraph({ Title = "Race Normal", Content = string.rep("-", 21) })
Race:AddToggle("Toggle", { Title = "Auto Upgrade Race V2", Default = false }):OnChanged(function(Value) end)
Race:AddToggle("Toggle", {
  Title = "Auto Get Cyborg",
  Description = "Buy Chip And Kill Order",
  Default = false
}):OnChanged(function(Value) end)
Race:AddToggle("Toggle", { Title = "Auto Get Ghoul", Default = false }):OnChanged(function(Value) end)
Race:AddParagraph({ Title = "Race V4", Content = string.rep("-", 21) })
Race:AddToggle("Toggle", { Title = "No Frog", Default = false }):OnChanged(function(Value) end)
Race:AddToggle("Toggle", { Title = "Teleport Ancient Clock", Default = false }):OnChanged(function(Value) end)
Race:AddToggle("Toggle", { Title = "Auto Buy Gear", Default = false }):OnChanged(function(Value) end)
Race:AddToggle("Toggle", { Title = "Auto Finish Train Quest", Default = false }):OnChanged(function(Value) end)
Race:AddParagraph({ Title = "Pull Lever Done", Content = "Status: " })
Race:AddToggle("Toggle", { Title = "Teleport To Migare Island", Default = false }):OnChanged(function(Value) end)
Race:AddToggle("Toggle", { Title = "Teleport To Highest Point", Default = false }):OnChanged(function(Value) end)
Race:AddToggle("Toggle", { Title = "Teleport To Advanced Fruit Dealer", Default = false }):OnChanged(function(Value) end)
Race:AddToggle("Toggle", { Title = "Lock Moon And On Race V3", Default = false }):OnChanged(function(Value) end)
Race:AddToggle("Toggle", { Title = "Teleport To Blue Gear", Default = false }):OnChanged(function(Value) end)
Race:AddButton({
  Title = "Teleport To Trial Door",
  Callback = function() end
})
Race:AddToggle("Toggle", { Title = "Auto Trial Race", Default = false }):OnChanged(function(Value) end)
Race:AddToggle("Toggle", { Title = "Auto Kill Player After Trial V4", Default = false }):OnChanged(function(Value) end)

-- ============================================================
-- Tab Get Items And Buy
-- ============================================================
local Get = Window:AddTab({ Title = "Tab Get Items And Buy", Icon = "" })
Get:AddToggle("Toggle", { Title = "Auto Trade Bone", Default = false }):OnChanged(function(Value) end)
Get:AddToggle("Toggle", { Title = "Auto Buy Legendary Sword", Default = false }):OnChanged(function(Value) end)
Get:AddToggle("Toggle", { Title = "Auto Buy Haki Color", Default = false }):OnChanged(function(Value) end)
Get:AddToggle("Toggle", { Title = "Hop Server [ Haki color or Legendary Sword]", Default = false }):OnChanged(function(Value) end)
Get:AddToggle("Toggle", { Title = "Auto Get Rainbow Haki", Default = false }):OnChanged(function(Value) end)
Get:AddToggle("Toggle", { Title = "Auto Skull Guitar", Default = false }):OnChanged(function(Value) end)
Get:AddToggle("Toggle", {
  Title = "Auto Get CDK",
  Description = "Teleport To Claim CDK",
  Default = false
}):OnChanged(function(Value) end)
Get:AddToggle("Toggle", { Title = "Auto Yama", Default = false }):OnChanged(function(Value) end)
Get:AddToggle("Toggle", { Title = "Auto Tushita", Default = false }):OnChanged(function(Value) end)
Get:AddToggle("Toggle", { Title = "Auto Saber", Default = false }):OnChanged(function(Value) end)

-- ============================================================
-- Tab ESP
-- ============================================================
local ESP = Window:AddTab({ Title = "Tab ESP", Icon = "" })
ESP:AddToggle("Toggle", { Title = "ESP Island", Default = false }):OnChanged(function(Value) end)
ESP:AddToggle("Toggle", { Title = "ESP Fruit", Default = false }):OnChanged(function(Value) end)
ESP:AddToggle("Toggle", { Title = "ESP Player", Default = false }):OnChanged(function(Value) end)

-- ============================================================
-- Tab PVP
-- ============================================================
local PVP = Window:AddTab({ Title = "Tab PVP", Icon = "" })
local PlayerList = {}
for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
  table.insert(PlayerList, plr.Name)
end
PVP:AddDropdown("Dropdown", { Title = "Select Player PVP", Values = PlayerList, Multi = false, Default = false }):OnChanged(function(Value) end)
PVP:AddToggle("MyToggle", { Title = "Teleport Player", Default = false }):OnChanged(function(Value) end)
PVP:AddToggle("Toggle", { Title = "Auto Aimbot", Default = false }):OnChanged(function(Value) end)
PVP:AddToggle("Toggle", { Title = "Auto Aimbot Gun", Default = false }):OnChanged(function(Value) end)
PVP:AddToggle("Toggle", { Title = "Safe Modes", Default = false }):OnChanged(function(Value) end)
PVP:AddSlider("Slider", {
  Title = "Safe Mode At",
  Default = 30,
  Min = 0,
  Max = 100,
  Rounding = 5,
  Callback = function(Value) end
})
PVP:AddToggle("Toggle", { Title = "Walk On Water", Default = true }):OnChanged(function(Value) end)
PVP:AddToggle("Toggle", { Title = "No Clip", Default = false }):OnChanged(function(Value) end)
PVP:AddToggle("Toggle", { Title = "Change WalkSpeed", Default = false }):OnChanged(function(Value) end)
PVP:AddInput("Input", {
  Title = "Input WalkSpeed",
  Default = 100,
  Placeholder = "Input",
  Numeric = true,
  Finished = true,
  Callback = function(Value) end
})

-- ============================================================
-- Floating Toggle GUI Button (AnDepZai Icon)
-- ============================================================
local ScreenGui = Instance.new("ScreenGui")
local Frame = Instance.new("Frame")
local ImageLabel = Instance.new("ImageLabel")
local UICorner = Instance.new("UICorner")
local TextButton = Instance.new("TextButton")

ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

Frame.Name = "ToggleGuiFrame"
Frame.Parent = ScreenGui
Frame.AnchorPoint = Vector2.new(0.1, 0.1)
Frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Frame.BackgroundTransparency = 0
Frame.BorderColor3 = Color3.fromRGB(27, 42, 53)
Frame.BorderSizePixel = 1
Frame.Position = UDim2.new(0, 20, 0.1, -6)
Frame.Size = UDim2.new(0, 50, 0, 50)

UICorner.CornerRadius = UDim.new(1, 0)
UICorner.Parent = Frame

ImageLabel.Name = "Icon"
ImageLabel.Parent = Frame
ImageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
ImageLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
ImageLabel.Size = UDim2.new(0, 40, 0, 40)
ImageLabel.BackgroundColor3 = Color3.fromRGB(163, 162, 165)
ImageLabel.BackgroundTransparency = 1
ImageLabel.BorderSizePixel = 1
ImageLabel.BorderColor3 = Color3.fromRGB(27, 42, 53)
ImageLabel.ImageColor3 = Color3.fromRGB(255, 255, 255)
ImageLabel.Image = "http://www.roblox.com/asset/?id=98660486972471"

TextButton.Name = "TextButton"
TextButton.Parent = Frame
TextButton.AnchorPoint = Vector2.new(0, 0)
TextButton.Position = UDim2.new(0, 0, 0, 0)
TextButton.Size = UDim2.new(1, 0, 1, 0)
TextButton.BackgroundColor3 = Color3.fromRGB(163, 162, 165)
TextButton.BackgroundTransparency = 1
TextButton.BorderSizePixel = 1
TextButton.BorderColor3 = Color3.fromRGB(27, 42, 53)
TextButton.TextColor3 = Color3.fromRGB(27, 42, 53)
TextButton.Text = ""
TextButton.Font = Enum.Font.SourceSans
TextButton.TextSize = 8
TextButton.TextTransparency = 0

local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local isMinimized = false
local fadeOut = TweenService:Create(Frame, tweenInfo, { BackgroundTransparency = 0.25 })
local fadeIn = TweenService:Create(Frame, tweenInfo, { BackgroundTransparency = 0 })

TextButton.MouseButton1Down:Connect(function()
  if isMinimized then
    TweenService:Create(ImageLabel, tweenInfo, { Size = UDim2.new(0, 40, 0, 40) }):Play()
    fadeIn:Play()
  else
    TweenService:Create(ImageLabel, tweenInfo, { Size = UDim2.new(0, 30, 0, 30) }):Play()
    fadeOut:Play()
  end
  isMinimized = not isMinimized
  VirtualInputManager:SendKeyEvent(true, "LeftControl", false, game)
end)
