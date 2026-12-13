-- PERMANENT FRUIT LOGIC (inside noSkillCD; not an unlocker)
-- Extracted exactly from the uploaded script; original source lines 32035-32067.

                                    if not OWNED_FRUIT_DATA then
                                        OWNED_FRUIT_DATA = {}
                                        fruitScratch = ReplicatedStorage.Remotes.CommF_:InvokeServer("GetFruits", false)
                                        for _, fruit in pairs(fruitScratch) do
                                            if not fruit.HasPermanent then
                                                continue
                                            end
                                            local ownedFruitData = OWNED_FRUIT_DATA
                                            local storageName = fruit.Name
                                            local onButton = { [1] = true }
                                            onButton[2] = function()
                                                ReplicatedStorage.Remotes.CommF_:InvokeServer("SwitchFruit", fruit.Name)
                                            end
                                            ownedFruitData[storageName] = onButton
                                        end
                                        if not OWNED_FRUIT_DATA["Dragon-Dragon"] then
                                            if OwnedItem("Dragon Token (East)") then
                                                local ownedFruitData = OWNED_FRUIT_DATA
                                                fruitScratch = { [1] = true }
                                                fruitScratch[2] = function()
                                                    ReplicatedStorage.Remotes.CommF_:InvokeServer("ClassicDragonConvert", "Activate")
                                                end
                                                ownedFruitData["Dragon-Dragon"] = fruitScratch
                                            elseif OwnedItem("Dragon Token (West)") then
                                                local ownedFruitData = OWNED_FRUIT_DATA
                                                fruitScratch = { [1] = true }
                                                fruitScratch[2] = function()
                                                    ReplicatedStorage.Remotes.CommF_:InvokeServer("ClassicDragonConvert", "Activate")
                                                end
                                                ownedFruitData["Dragon-Dragon"] = fruitScratch
                                            end
                                        end
                                    end
