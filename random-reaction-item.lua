--@ module = true
-- Random reaction item generation and matching for Adventure Mode reactions.
local function decode(t, i)
    if not t or t < 0 or (t == 0 and i == -1) then return nil end
    local ok, info = pcall(dfhack.matinfo.decode, t, i)
    if ok and info and info.material then return info end
end

local function item_name(t, s)
    if s >= 0 then
        local ok, def = pcall(dfhack.items.getSubtypeDef, t, s)
        if ok and def and def.name and def.name ~= '' then return def.name end
        return nil -- don't silently turn a specific subtype into a generic quest
    end
    local attrs = df.item_type.attrs[t]
    return attrs and attrs.caption or tostring(df.item_type[t])
end

local function material_requirement(reaction, product)
    if product.flags.GET_MATERIAL_PRODUCT then return -1, -1, '', '' end
    local t, i = product.mat_type, product.mat_index
    local wood = false
    if product.flags.GET_MATERIAL_SAME then
        t, i = -1, -1
        for _, reagent in ipairs(reaction.reagents) do
            if reagent.code == product.get_material.reagent_code
                and reagent._type == df.reaction_reagent_itemst then
                t, i = reagent.mat_type, reagent.mat_index
                wood = reagent.item_type == df.item_type.WOOD
                break
            end
        end
    end
    local info = decode(t, i)
    if info then
        local name = info.material.state_name.Solid
        return t, i, name or '', ''
    end
    if wood then return -1, -1, 'wooden', 'wood' end
    return -1, -1, '', ''
end

function get_items(options)
    options = options or {}
    local gifts, seen = {}, {}
    for _, reaction in ipairs(df.global.world.raws.reactions.reactions) do
        if reaction.flags.ADVENTURE_MODE_ENABLED
            and (not options.skill or reaction.skill == options.skill) then
            for _, product in ipairs(reaction.products) do
                if product._type == df.reaction_product_itemst
                    and product.item_type >= 0 and product.probability > 0
                    and product.count > 0
                    and (not options.item_type or product.item_type == options.item_type)
                    and (not options.require_subtype or product.item_subtype >= 0)
                    and (not options.fixed_material or (not product.flags.GET_MATERIAL_SAME and not product.flags.GET_MATERIAL_PRODUCT)) then
                    local t, s = product.item_type, product.item_subtype
                    local name = item_name(t, s)
                    if name then
                        local mt, mi, mn, category = material_requirement(reaction, product)
                        local key = table.concat({t,s,mt,mi,category}, ':')
                        if (not options.fixed_material or mt >= 0) and not seen[key] then
                            seen[key] = true
                            table.insert(gifts, {item_type=t, item_subtype=s,
                                item_name=name, mat_type=mt, mat_index=mi,
                                material_name=mn, material_category=category,
                                reaction_code=reaction.code, reaction_name=reaction.name})
                        end
                    end
                end
            end
        end
    end
    return gifts
end

local function pick_group(groups)
    local keys = {}
    for key in pairs(groups) do table.insert(keys, key) end
    if #keys == 0 then return nil end
    return groups[keys[math.random(#keys)]]
end

function get_random_item(options)
    local groups = {}
    for _, gift in ipairs(get_items(options)) do
        local t, s = gift.item_type, gift.item_subtype
        groups[t] = groups[t] or {}
        groups[t][s] = groups[t][s] or {}
        table.insert(groups[t][s], gift)
    end
    local subtypes = pick_group(groups)
    if not subtypes then return nil end
    local variants = pick_group(subtypes)
    return variants[math.random(#variants)]
end

function get_display_name(gift)
    local name = gift.item_name or 'unknown item'
    local material = gift.material_name or ''
    if material ~= '' then return material .. ' ' .. name end
    return name
end

function item_matches_quest(item, quest)
    if not item or not quest or item:getType() ~= tonumber(quest.item_type) then return false end
    local subtype = tonumber(quest.item_subtype) or -1
    if subtype >= 0 and item:getSubtype() ~= subtype then return false end
    local mt = tonumber(quest.mat_type) or -1
    local mi = tonumber(quest.mat_index) or -1
    if mt >= 0 then
        return item:getMaterial() == mt and item:getMaterialIndex() == mi
    end
    if quest.material_category == 'wood' then
        local info = decode(item:getMaterial(), item:getMaterialIndex())
        return info ~= nil and info.material.flags.WOOD == true
    end
    return true
end

if not dfhack_flags.module then
    qerror('Import random-reaction-item.lua with dfhack.reqscript("random-reaction-item").')
end
