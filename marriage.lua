--@ module = true
-- marriage.lua: reusable marriage and surname helpers.

local function clamp_relationship_strength(value)
    return math.max(0, math.min(100, tonumber(value) or 0))
end

local function get_hf(unit)
    if not unit then return nil end
    if not unit.hist_figure_id or unit.hist_figure_id < 0 then return nil end
    return df.historical_figure.find(unit.hist_figure_id)
end


local function get_hf_link(unit1, unit2, link_type)
    if not unit1 or not unit2 or not link_type then return nil end

    local hf1 = get_hf(unit1)
    if not hf1 then return nil end

    for _, link in ipairs(hf1.histfig_links) do
        if link._type == link_type
            and link.target_hf == unit2.hist_figure_id
        then
            return link
        end
    end

    return nil
end


local function remove_hf_link(unit1, unit2, link_type)
    if not unit1 or not unit2 or not link_type then return false end

    local hf1 = get_hf(unit1)
    if not hf1 then return false end

    for i = #hf1.histfig_links - 1, 0, -1 do
        local link = hf1.histfig_links[i]

        if link._type == link_type
            and link.target_hf == unit2.hist_figure_id
        then
            hf1.histfig_links:erase(i)
            link:delete()
            print(
                'Removed historical figure link: ' ..
                tostring(unit1.hist_figure_id) ..
                ' -> ' ..
                tostring(unit2.hist_figure_id)
            )
            return true
        end
    end

    return false
end

local function add_hf_link(unit1, unit2, link_type, strength)
    if not unit1 or not unit2 or not link_type then return nil end

    local existing = get_hf_link(unit1, unit2, link_type)
    if existing then
        return existing
    end

    local hf1 = get_hf(unit1)
    if not hf1 then
        print('Could not find historical figure for link source.')
        return nil
    end

    local ok, link = pcall(function()
        return link_type:new()
    end)

    if not ok or not link then
        print('Could not create historical figure link.')
        return nil
    end

    link.target_hf = unit2.hist_figure_id
    link.link_strength = clamp_relationship_strength(strength or 0)

    hf1.histfig_links:insert('#', link)

    print(
        'Added historical figure link: ' ..
        tostring(unit1.hist_figure_id) ..
        ' -> ' ..
        tostring(unit2.hist_figure_id) ..
        ' strength=' ..
        tostring(link.link_strength)
    )

    return link
end

local conventions = {maternal=true, paternal=true, random=true,
    unit1=true, unit2=true, unchanged=true}

function get_surname(unit)
    if not unit then return '' end
    return dfhack.translation.translateName(unit.name, true, true)
end

local function name_records(unit)
    local records = {unit.name}
    if unit.status and unit.status.current_soul then
        table.insert(records, unit.status.current_soul.name)
    end
    local hf = get_hf(unit)
    if hf then table.insert(records, hf.name) end
    return records
end

function copy_surname(source, target)
    if not source or not target then return false, 'Invalid units.' end
    local ok, err = pcall(function()
        local words, parts = {}, {}
        for i = 0, 1 do
            words[i] = source.name.words[i]
            parts[i] = source.name.parts_of_speech[i]
        end
        if words[0] < 0 and words[1] < 0 then
            error('Source has no compound surname.')
        end
        local records = name_records(target)
        local previous = {}
        for j, name in ipairs(records) do
            previous[j] = {words={}, parts={}}
            for i = 0, 1 do
                previous[j].words[i] = name.words[i]
                previous[j].parts[i] = name.parts_of_speech[i]
            end
        end
        local written, why = pcall(function()
            for _, name in ipairs(records) do
                for i = 0, 1 do
                    name.words[i] = words[i]
                    name.parts_of_speech[i] = parts[i]
                end
            end
        end)
        if not written then
            for j, name in ipairs(records) do
                for i = 0, 1 do
                    name.words[i] = previous[j].words[i]
                    name.parts_of_speech[i] = previous[j].parts[i]
                end
            end
            error(why)
        end
    end)
    if not ok then return false, tostring(err) end
    return true, 'Surname updated.'
end

function set_marital_name(unit1, unit2, convention)
    convention = convention or 'maternal'
    if not unit1 or not unit2 then return false, 'Invalid units.' end
    if not conventions[convention] then return false, 'Invalid surname convention.' end
    if convention == 'unchanged' then return true, 'Original surnames retained.' end
    if convention == 'maternal' or convention == 'paternal' then
        local test = convention == 'maternal' and dfhack.units.isFemale or dfhack.units.isMale
        local a, b = test(unit1), test(unit2)
        if a ~= b then convention = a and 'unit1' or 'unit2'
        else convention = 'random' end
    end
    if convention == 'random' then
        convention = math.random(2) == 1 and 'unit1' or 'unit2'
    end
    if convention == 'unit1' then return copy_surname(unit1, unit2) end
    return copy_surname(unit2, unit1)
end

-- Establish marriage after the caller has handled courtship/consent.
function marry(unit1, unit2, options)
    options = options or {}
    local convention = options.surname or 'maternal'
    if not conventions[convention] then return false, 'Invalid surname convention.' end
    if not unit1 or not unit2 or unit1.id == unit2.id or not get_hf(unit1) or not get_hf(unit2) then
        return false, 'Marriage requires two distinct historical figures.'
    end
    local kind = df.histfig_hf_link_spousest
    local old1 = get_hf_link(unit1, unit2, kind)
    local old2 = get_hf_link(unit2, unit1, kind)
    local link1 = add_hf_link(unit1, unit2, kind, options.strength)
    local link2 = add_hf_link(unit2, unit1, kind, options.strength)
    if not link1 or not link2 then
        if link1 and not old1 then remove_hf_link(unit1, unit2, kind) end
        if link2 and not old2 then remove_hf_link(unit2, unit1, kind) end
        return false, 'Could not create reciprocal spouse links.'
    end
    remove_hf_link(unit1, unit2, df.histfig_hf_link_loverst)
    remove_hf_link(unit2, unit1, df.histfig_hf_link_loverst)
    if unit1.relationship_ids then unit1.relationship_ids.Spouse = unit2.id end
    if unit2.relationship_ids then unit2.relationship_ids.Spouse = unit1.id end
    local ok, message = set_marital_name(unit1, unit2, convention)
    if not ok then return true, 'Marriage accepted; surname failed: ' .. message end
    return true, 'Marriage accepted. ' .. message
end

if not dfhack_flags.module then
    qerror('Import marriage.lua with dfhack.reqscript("marriage").')
end