-- The server owns the catalog and the saved scene. Only transforms and model keys travel.
local catalog, known = {}, {}
local data = assert(LoadResourceFile('VIMPServer','server/objects.txt'), 'Missing object catalog')
for name,hash in data:gmatch('([^|\r\n]+)|(%x+)') do
    catalog[#catalog+1] = {name,hash}
    known[hash] = true
end
local key = 'creator.scene.v1'
local saved = GetResourceKvpString(key)
local scene = saved and assert(json.decode(saved), 'Invalid saved scene') or {serial=0, items={}}
local limits = {}
local function permit(src, action, delay)
    local now = GetGameTimer()
    limits[src] = limits[src] or {}
    if now < (limits[src][action] or 0) then return false end
    limits[src][action] = now + delay
    return true
end
AddEventHandler('playerDropped',function() limits[source]=nil end)
local function admin(src) return tonumber(IsPlayerStaff(src)) == 2 end
local function allowed(src) return not Config.CreatorAdminsOnly or admin(src) end
local function message(src,text) TriggerClientEvent('Creator:message',src,text) end
local cfg=Config.Creator
local zoneSize=math.max(1,cfg.ZoneSize)
local radius=math.min(zoneSize,math.max(1,cfg.StreamRadius))
local visible=math.max(1,math.min(128,cfg.MaxVisible))
local function zone(x,y)
    return math.floor(x/zoneSize)..':'..math.floor(y/zoneSize)
end
local buckets, views, revision = {},{},0
local function index(p)
    local k=zone(p.x,p.y)
    buckets[k]=buckets[k] or {}
    table.insert(buckets[k],p)
end
for _,p in ipairs(scene.items) do index(p) end
local function stream(src,reset)
    local x,y,z=GetPlayerPosition(src)
    if not x then return end
    local prev=not reset and views[src]
    local k=zone(x,y)
    if prev and prev.rev==revision and prev.zone==k and
        (x-prev.x)^2+(y-prev.y)^2+(z-prev.z)^2<4 then return end
    local candidates={}
    for i=-1,1 do
        for j=-1,1 do
            for _,p in ipairs(buckets[zone(x+i*zoneSize,y+j*zoneSize)] or {}) do
                local d=(p.x-x)^2+(p.y-y)^2+(p.z-z)^2
                if d<=radius^2 then candidates[#candidates+1]={p,d} end
            end
        end
    end
    table.sort(candidates,function(a,b)
        if a[2]==b[2] then return a[1].id<b[1].id end
        return a[2]<b[2]
    end)
    local seen,add,drop={},{},{}
    for i=1,math.min(visible,#candidates) do
        local p=candidates[i][1]
        seen[p.id]=p
        if not prev or prev.ids[p.id]~=p then
            add[#add+1]={p.id,p.hash,p.x,p.y,p.z,p.pitch,p.roll,p.yaw}
        end
    end
    if prev then
        for id in pairs(prev.ids) do if not seen[id] then drop[#drop+1]=id end end
    end
    if not prev or #add+#drop>0 or prev.rev~=revision or prev.zone~=k then
        TriggerClientEvent('Creator:update',src,not prev,drop,add,#scene.items,#(buckets[k] or {}))
    end
    views[src]={ids=seen,zone=k,rev=revision,x=x,y=y,z=z}
end
RegisterNetEvent('Creator:sync',function(reset)
    local src=source
    if not permit(src,'sync',350) then return end
    stream(src,reset==true and permit(src,'reset',10000))
end)
AddEventHandler('playerDropped',function() views[source]=nil end)
RegisterNetEvent('Creator:browse',function(query,page)
    local src=source
    if not permit(src,'browse',100) then return end
    if not allowed(src) then return message(src,'Only administrators can build here.') end
    if type(query)~='string' or #query>60 then return end
    query=query:lower():match('^%s*(.-)%s*$'):gsub('^0x','')
    page=math.max(1,math.min(4000,math.tointeger(page) or 1))
    if query=='' then
        local first=(page-1)*8+1
        TriggerClientEvent('Creator:list',src,query,page,#catalog,{table.unpack(catalog,first,math.min(first+7,#catalog))})
        return
    end
    local entries, count={},0
    for _,item in ipairs(catalog) do
        if item[1]:lower():gsub('_',' '):find(query:gsub('_',' '),1,true) or item[2]:lower():find(query,1,true) then
            count=count+1
            if count>(page-1)*8 and #entries<8 then entries[#entries+1]=item end
        end
    end
    TriggerClientEvent('Creator:list',src,query,page,count,entries)
end)
local function persist(src,nextScene)
    if not SetResourceKvp(key,json.encode(nextScene)) then
        SetResourceKvp(key,json.encode(scene))
        message(src,'Save failed. Scene unchanged.')
        return false
    end
    scene=nextScene
    return true
end
local function owner(src)
    return GetPlayerIdentifierByType(src,'discord') or GetPlayerIdentifier(src,0)
end
RegisterNetEvent('Creator:nearest',function()
    local src=source
    if not allowed(src) or not permit(src,'nearest',250) then return end
    local x,y,z=GetPlayerPosition(src)
    if not x then return end
    local who,staff=owner(src),admin(src)
    local closest,best=nil,30^2
    for _,p in pairs(views[src] and views[src].ids or {}) do
        local d=(p.x-x)^2+(p.y-y)^2+(p.z-z)^2
        if d<=best and (staff or (who and who~='' and p.owner==who)) then closest,best=p,d end
    end
    if not closest then return message(src,'No editable object within 30 m.') end
    local p=closest
    TriggerClientEvent('Creator:edit',src,p.id,{p.hash,p.x,p.y,p.z,p.pitch,p.roll,p.yaw})
end)
RegisterNetEvent('Creator:place',function(hash,x,y,z,pitch,roll,yaw,editId)
    local src=source
    if not permit(src,'edit',cfg.PlacementDelay) or not allowed(src) or not known[hash] then return end
    local who=owner(src)
    if not who or who=='' then return message(src,'Player identity unavailable.') end
    local a,b,c=GetPlayerPosition(src)
    if not a then return message(src,'Spawn before building.') end
    for i=1,6 do
        local n=select(i,x,y,z,pitch,roll,yaw)
        if type(n)~='number' or n~=n or math.abs(n)>(i>3 and 360 or 100000) then return end
    end
    if (a-x)^2+(b-y)^2+(c-z)^2>30^2 then return message(src,'Stay within 30 m of the object.') end
    local k=zone(x,y)
    local bucket=buckets[k] or {}
    local items=table.move(scene.items,1,#scene.items,1,{})
    if editId~=nil then
        for i,old in ipairs(items) do
            if old.id==editId and old.hash==hash and (old.owner==who or admin(src)) then
                if (a-old.x)^2+(b-old.y)^2+(c-old.z)^2>30^2 then break end
                local previous=zone(old.x,old.y)
                if previous~=k and #bucket>=cfg.MaxPerZone then return message(src,'Zone is full.') end
                local p={id=old.id,owner=old.owner,hash=hash,x=x,y=y,z=z,pitch=pitch,roll=roll,yaw=yaw}
                items[i]=p
                if persist(src,{serial=scene.serial,items=items}) then
                    for j,item in ipairs(buckets[previous]) do
                        if item==old then table.remove(buckets[previous],j) break end
                    end
                    index(p)
                    revision=revision+1
                    stream(src,false)
                    TriggerClientEvent('Creator:saved',src,p.id,false)
                end
                return
            end
        end
        return message(src,'This object is no longer available for editing.')
    end
    local replace
    if #items>=cfg.MaxObjects or #bucket>=cfg.MaxPerZone then
        if cfg.ReplaceOldest then
            for i,old in ipairs(bucket) do
                if old.owner==who then replace=i break end
            end
        end
        if not replace then return message(src,'Limit reached. Remove an object first.') end
        for i,old in ipairs(items) do
            if old==bucket[replace] then table.remove(items,i) break end
        end
    end
    local p={id=scene.serial+1,owner=who,hash=hash,x=x,y=y,z=z,pitch=pitch,roll=roll,yaw=yaw}
    items[#items+1]=p
    if persist(src,{serial=p.id,items=items}) then
        if replace then table.remove(bucket,replace) end
        index(p)
        revision=revision+1
        stream(src,false)
        TriggerClientEvent('Creator:saved',src,p.id,replace~=nil)
    end
end)
RegisterNetEvent('Creator:undo',function()
    local src=source
    if not permit(src,'edit',cfg.PlacementDelay) or not allowed(src) then return end
    local who=owner(src)
    if not who or who=='' then return end
    local items=table.move(scene.items,1,#scene.items,1,{})
    for i=#items,1,-1 do
        if items[i].owner==who then
            local p=table.remove(items,i)
            if persist(src,{serial=scene.serial,items=items}) then
                local bucket=buckets[zone(p.x,p.y)]
                for n,item in ipairs(bucket) do if item==p then table.remove(bucket,n) break end end
                revision=revision+1
                stream(src,false)
                message(src,'Last placement removed.')
            end
            return
        end
    end
    message(src,'No placements to undo.')
end)
