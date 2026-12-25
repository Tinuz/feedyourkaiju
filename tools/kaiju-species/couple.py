#!/usr/bin/env python3
"""Puts the redesigned Kaiju that wait in ServerStorage.KaijuNew into the game (Edit): their folders go to ReplicatedStorage.

  STUDIO_ID=... python3 tools/kaiju-species/couple.py

The first time, the older Voltide is kept in ServerStorage.VoltideFormsOld. Every model gets its species as an attribute,
also those of Mantyx. Can be run again; saves nothing. install.py does the same from the uploaded files.
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "studio"))
import studio

LUA = r'''
local replicated, server = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local out = {}
-- Studio remembers what a module gave the first time. A copy gives the table as it is now.
local registry = replicated.FeedYourKaijuShared.Kaiju.SpeciesRegistry
local fresh = registry:Clone()
fresh.Parent = registry.Parent
local ok, Species = pcall(require, fresh)
fresh:Destroy()
assert(ok, Species)
local waiting = server:FindFirstChild("KaijuNew")
if waiting then
    local names = {}
    for _, one in Species.List do names[one.Models] = true end
    for _, folder in waiting:GetChildren() do assert(names[folder.Name], folder.Name .. " has no row in SpeciesRegistry: is the code of the new Kaiju in this place?") end
    for _, folder in waiting:GetChildren() do
        local old = replicated:FindFirstChild(folder.Name)
        if old and folder.Name == "VoltideForms" and not server:FindFirstChild("VoltideFormsOld") then
            old.Name, old.Parent = "VoltideFormsOld", server
        elseif old then
            old:Destroy()
        end
        folder.Parent = replicated
        table.insert(out, "placed " .. folder.Name)
    end
    waiting:Destroy()
end
for _, one in Species.List do
    local folder = replicated:FindFirstChild(one.Models)
    local missing = Species.missing(one, replicated)
    if folder then
        for _, model in folder:GetChildren() do model:SetAttribute("Species", one.Id) end
    end
    table.insert(out, ("%s  weight %d  %s"):format(one.Id, one.Weight, if #missing == 0 then "complete" else "MISSING " .. table.concat(missing, ", ")))
end
return table.concat(out, "\n")'''

if __name__ == "__main__":
    s = studio.Studio()
    try:
        print(s.lua(LUA))
    finally:
        s.p.terminate()
