-- Freeroam construction. Only slot zero is local and never collides.
local items, draft, entries = {}, nil, {}
local page, total, row, query = 1, 0, 1, ''
local steps, turn, step = {0.01,0.1,0.5,1,5}, {1,5,15,45,90}, 3
local axes = {'X','Y','Z','Pitch','Roll','Yaw'}
local render, waiting, ready, editing
local function message(s) ShowNotification('Creator',s) end
RegisterNetEvent('Creator:message',message)
local function apply(id,p)
    return SetSceneProp(id,table.unpack(p))
end
local used,near=0,0
RegisterNetEvent('Creator:update',function(reset,drop,add,count,zoneCount)
    if reset then
        for id in pairs(items) do SetSceneProp(id) end
        items={}
    end
    for _,id in ipairs(drop) do items[id]=nil SetSceneProp(id) end
    for _,p in ipairs(add) do
        items[p[1]]=p
        if p[1]~=editing then SetSceneProp(table.unpack(p)) end
    end
    used,near=count,zoneCount
    if CreatorOpen then render() end
end)
local function cancel()
    draft,ready=nil,false
    SetSceneProp(0)
    if editing and items[editing] then SetSceneProp(table.unpack(items[editing])) end
    editing=nil
end
local function close()
    waiting=false
    if not CreatorOpen then return end
    cancel()
    UI.flush()
    CreatorOpen=false
    SetKeyboardCapture(false)
end
local function browse(q,n)
    waiting=true
    TriggerServerEvent('Creator:browse',q,n)
end
RegisterNetEvent('Creator:list',function(q,n,count,list)
    if not waiting then return end
    waiting=false
    if not CreatorOpen and (IsTextInputOpen() or IsPauseMenuOpen() or not SetKeyboardCapture(true)) then return end
    CreatorOpen=true
    query,page,total,entries,row=q,n,count,list or {},1
    render()
end)
RegisterNetEvent('Creator:saved',function(id,replaced)
    if draft then cancel() row=1 render() end
    message('Saved object #'..id..(replaced and ' (oldest replaced)' or ''))
end)
local function preview()
    ready=apply(0,draft)
    if not ready then message('Preview queue busy. Adjust to retry.') end
end
RegisterNetEvent('Creator:edit',function(id,pose)
    if not CreatorOpen or draft or not items[id] then return end
    editing,draft,row=id,pose,1
    SetSceneProp(id)
    preview()
    render()
end)
local function pick(item)
    local ped=PlayerPedId()
    local at,yaw=GetEntityCoords(ped),GetEntityHeading(ped)
    if not at or not yaw then return message('Wait for your position, then retry.') end
    draft={item[2],at.x-3*math.sin(yaw),at.y+3*math.cos(yaw),at.z-0.8,0,0,math.deg(yaw)%360}
    row=1
    preview()
end
local function pages(d)
    if draft then step=(step-1+d)%#steps+1 return end
    browse(query,(page-1+d)%math.max(1,math.ceil(total/8))+1)
end
local function change(d)
    if not draft or row==7 then return pages(d) end
    if row>6 then return end
    local v=draft[row+1]+d*(row<=3 and steps[step] or turn[step])
    draft[row+1]=row<=3 and v or (v+180)%360-180
    preview()
end
local function back()
    if not draft then return close() end
    cancel()
    row=1
end
local function choose()
    if draft then
        if row==8 then
            if not ready then preview() end
            if not ready or not IsScenePreviewReady or not IsScenePreviewReady(draft[1]) then
                return message('Model not ready. Retry or select another object.')
            end
            if editing then
                TriggerServerEvent('Creator:place',draft[1],draft[2],draft[3],draft[4],draft[5],draft[6],draft[7],editing)
            else TriggerServerEvent('Creator:place',table.unpack(draft)) end
        elseif row==9 then back()
        else change(1) end
    elseif row==1 then
        OpenTextInput({prompt='Filter objects by text or hash  ',maxLength=60},function(s)
            if s and CreatorOpen then browse(s,1) end
        end)
    elseif row==2 then pages(1)
    elseif row==3 then TriggerServerEvent('Creator:nearest')
    elseif entries[row-3] then pick(entries[row-3])
    else TriggerServerEvent('Creator:undo') end
end
local function count() return draft and 9 or #entries+4 end
render=function()
    if not CreatorOpen then return end
    local w,h=330,126+count()*30
    UI.begin(22,48)
    UI.card(w,h)
    if draft then
        UI.rect('move',w+8,-48,math.max(1,UI.wide()-w-30),UI.T,{c=UI.DARK,a=0,click='move'})
        UI.text('hint','Drag in the world to move  /  Drag Z or angles to adjust',w+26,6,365,26,{size=12,c=UI.WHITE})
    end
    UI.rect('edge',0,0,w,h,{c=UI.CYAN,c2=UI.PINK,line=1.3,r=8})
    UI.text('title',draft and 'TRANSFORM' or 'CREATE',16,9,175,34,{font='title',size=25,c=UI.WHITE})
    UI.badge('mode',draft and 'PREVIEW' or total..' OBJECTS',w-14,15)
    local cfg=Config.Creator
    for i,stat in ipairs({{'Server',used,cfg.MaxObjects},{'Zone',near,cfg.MaxPerZone}}) do
        local x=15+(i-1)*154
        local ratio=stat[2]/math.max(1,stat[3])
        UI.text('limit'..i,('%s %.1f%%  %d/%d'):format(stat[1],100*ratio,stat[2],stat[3]),x,43,146,17,{size=10})
        UI.rect('track'..i,x,64,143,3,{c=UI.DIM,a=80,r=1})
        if ratio>0 then UI.rect('fill'..i,x,64,143*math.min(1,ratio),3,{c=UI.CYAN,c2=UI.PINK,r=1,layer=2}) end
    end
    for i=1,count() do
        local y,id=80+(i-1)*30,'build'..i
        local label,value,adjust
        if draft then
            label=axes[i] or ({[7]='Grid',[8]=editing and ('Save object #'..editing) or 'Place and save',[9]='Cancel preview'})[i]
            adjust=i<=7
            value=i<=6 and ('%.2f'):format(draft[i+1]) or i==7 and (steps[step]..' m / '..turn[step]..' deg')
        elseif i==1 then label=query=='' and 'Filter by text or hash' or 'Filter  '..query:sub(1,30)
        elseif i==2 then label,value,adjust='Page',page..' / '..math.max(1,math.ceil(total/8)),true
        elseif i==3 then label='Edit nearest object'
        else label=entries[i-3] and entries[i-3][1] or 'Undo my last placement' end
        if i==row then UI.focus(id,10,y,w-20,28,id)
        else UI.rect(id,10,y,w-20,28,{c=UI.DARK,a=70,r=5,click=id}) end
        UI.text(id..'name',label,19,y,adjust and 120 or w-38,28,{size=12,click=id,c=i==row and UI.WHITE or UI.TEXT})
        if adjust then
            UI.text(id..'val',value,162,y,118,28,{size=12,align='center',click=id})
            for _,dir in ipairs({-1,1}) do
                local x,button=dir<0 and 133 or 281,(dir<0 and 'minus' or 'plus')..i
                UI.rect(button,x,y+2,29,24,{c=UI.CYAN,a=35,r=4,layer=3,click=button})
                UI.text(button..'t',dir<0 and '-' or '+',x,y,29,28,{align='center',size=17,c=UI.CYAN,click=button})
            end
        end
    end
    local k=UI.keys()
    UI.key('apply',k.ok,'SELECT',15,h-30,false,'apply')
    UI.key('grid',k.change,draft and 'ADJUST' or 'PAGE',126,h-30,false,'grid')
    UI.key('exit',k.back,'BACK',247,h-30,true,'exit')
    UI.flush()
end
RegisterCommand('vimpcreate',function()
    if CreatorOpen then return close() end
    if not SetSceneProp then return message('Update the VIMP client.') end
    if not IsTextInputOpen() and not IsPauseMenuOpen() then browse(query,page) end
end)
RegisterKeyMapping('vimpcreate','Object editor','keyboard','F4')
AddEventHandler('onKeyDown',function(k)
    if not CreatorOpen or IsTextInputOpen() then return end
    if k=='LOST' or k=='F4' then return close()
    elseif k=='ESCAPE' or k=='BACK' then back()
    elseif k=='UP' or k=='WHEELUP' then row=(row-2)%count()+1
    elseif k=='DOWN' or k=='WHEELDOWN' then row=row%count()+1
    elseif k=='LEFT' or k=='RIGHT' then change(k=='LEFT' and -1 or 1)
    elseif k=='Q' or k=='E' then pages(k=='Q' and -1 or 1)
    elseif k=='RETURN' then choose() end
    render()
end)
AddEventHandler('onOverlayDrag',function(id,dx,dy)
    if not CreatorOpen or not draft or IsTextInputOpen() then return end
    if id=='move' then
        local h=GetEntityHeading(PlayerPedId())
        if not h then return end
        local right,forward=dx*UI.wide()/100,-dy*UI.T/100
        draft[2]=draft[2]+right*math.cos(h)-forward*math.sin(h)
        draft[3]=draft[3]+right*math.sin(h)+forward*math.cos(h)
    else
        local axis=tonumber(id:match('^build([1-6])$'))
        if not axis then return end
        local v=draft[axis+1]+(dx*UI.wide()-dy*UI.T)*(axis<=3 and 0.01 or 0.5)
        draft[axis+1]=axis<=3 and v or (v+180)%360-180
    end
    preview()
    render()
end)
AddEventHandler('onOverlayClick',function(id)
    if not CreatorOpen then return end
    local action,n=id:match('^(%a+)(%d+)$')
    if id=='exit' then back()
    elseif id=='apply' then choose()
    elseif id=='grid' then pages(1)
    elseif n and tonumber(n)<=count() then
        row=tonumber(n)
        if action=='build' then
            if not draft or row>6 then choose() end
        else change(action=='minus' and -1 or 1) end
    end
    render()
end)
CreateThread(function()
    if not SetSceneProp then return end
    WaitForPlayerSpawn()
    TriggerServerEvent('Creator:sync',true)
    local w,h
    while true do
        Wait(750)
        TriggerServerEvent("Creator:sync",false)
        if CreatorOpen then
            local x,y=GetActiveScreenResolution()
            if x~=w or y~=h then w,h=x,y render() end
        end
    end
end)
