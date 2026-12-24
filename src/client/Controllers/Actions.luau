--!strict
-- Everything a player can ask for. The server checks each request again, so nothing here is trusted.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Net = require(ReplicatedStorage:WaitForChild("Shared").Net)
local State = require(script.Parent.State)

local Actions = {}
local remotes: { [string]: RemoteEvent } = {}

local function ask(name: string, ...: any)
	local remote = remotes[name]
	if not remote then
		local folder = ReplicatedStorage:FindFirstChild(Net.Folder)
		remote = folder and folder:FindFirstChild(name) :: any
		if not remote then
			return
		end
		remotes[name] = remote
	end
	remote:FireServer(...)
end

function Actions.chooseElement(id: string)
	ask("ChooseElement", id)
end
function Actions.chooseClan(id: string)
	ask("ChooseClan", id)
end
function Actions.enterArea(id: string)
	ask("EnterArea", id)
end
function Actions.leave()
	ask("Leave")
end
-- slot: basic skill1 skill2 special ultimate. enemy: id of a tapped enemy, or nothing for automatic aim
function Actions.cast(slot: string, enemy: number?)
	ask("Cast", slot, enemy)
end
function Actions.dodge()
	ask("Dodge")
end
function Actions.setAuto(on: boolean)
	ask("SetAuto", on)
end
function Actions.equipBook(id: string)
	ask("EquipBook", id)
end
function Actions.equipBeast(id: string)
	ask("EquipBeast", id)
end
function Actions.equipAlly(slot: number, id: string?)
	ask("EquipAlly", slot, id)
end
function Actions.upgradeBook()
	ask("UpgradeBook")
end
function Actions.rollBook(times: number)
	ask("RollBook", times)
end
function Actions.openVessel()
	ask("OpenVessel")
end
function Actions.rebirth()
	ask("Rebirth")
end
function Actions.claimOffline()
	ask("ClaimOffline")
end
function Actions.redeem(text: string)
	ask("RedeemCode", text)
end
-- opens Roblox's payment window. In Studio an item without a number is simply given
function Actions.buy(id: string)
	ask("Buy", id)
end
function Actions.setting(name: string, value: string)
	local view = State.view
	if view then
		local settings = table.clone(view.settings)
		settings[name] = value
		State.guess("settings", settings)
	end
	ask("SetSetting", name, value)
end
-- The skip button of the tutorial. Guide puts in what happens.
Actions.onSkip = nil :: (() -> ())?
function Actions.skipGuide()
	if Actions.onSkip then
		Actions.onSkip()
	end
end

-- Studio only, see Systems/Cheats
function Actions.cheat(name: string, value: string?)
	ask("Cheat", name, value)
end

return Actions
