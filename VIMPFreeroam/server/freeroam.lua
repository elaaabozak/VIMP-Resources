local Config = Config.Freeroam
if not Config.Enabled then return end


local cfg=Config.WeaponDrops
if not cfg or not cfg.Enabled then return end
-- This list is generated from the same weapon specs as the launcher catalog.
local specs={
    [0x5dd5e66d]='weaponspec_autorifle_assault_default',
    [0x1b42dd9]='weaponspec_autorifle_assault_short',
    [0xd20c3144]='weaponspec_autorifle_battle_default',
    [0x1cdd313e]='weaponspec_autorifle_bullpup_default',
    [0x298d4e30]='weaponspec_autorifle_carbine_default',
    [0xa13bcf8e]='weaponspec_autorifle_special_arcade_topdown',
    [0xb371b958]='weaponspec_autorifle_special_default',
    [0xd1882243]='weaponspec_heavy_combatmg_default',
    [0xf2fb85f4]='weaponspec_heavy_gpmg_default',
    [0x9a605b86]='weaponspec_launched_compactgl_default',
    [0x7115d13a]='weaponspec_launched_grenade_default',
    [0x1fef3cbd]='weaponspec_launched_rpg_default',
    [0x5ddf8e20]='weaponspec_launched_rpg_homing',
    [0x9c7767fe]='weaponspec_launched_speargun_default',
    [0x29e48687]='weaponspec_melee_bat_default',
    [0xa856495a]='weaponspec_melee_bat_metal',
    [0x304358ed]='weaponspec_melee_baton_default',
    [0xd39bacd9]='weaponspec_melee_crowbar_01a',
    [0x673fe88a]='weaponspec_melee_golfclub_default',
    [0xdfd9e0ba]='weaponspec_melee_hammer_default',
    [0x6b992eee]='weaponspec_melee_knife_default',
    [0xec26da4a]='weaponspec_melee_knife_diver',
    [0xbb98e9a9]='weaponspec_melee_knife_edc',
    [0x8d6185fc]='weaponspec_melee_knife_fixed',
    [0xe9578d10]='weaponspec_melee_knuckle_default',
    [0xed6e6008]='weaponspec_melee_machete_default',
    [0xe107d85a]='weaponspec_melee_pipewrench_default',
    [0x25dcbacc]='weaponspec_melee_poolcue_default',
    [0xfb1f3128]='weaponspec_melee_shovel_01a',
    [0x57df654f]='weaponspec_melee_shovel_02a',
    [0x27df103]='weaponspec_melee_sledgehammer_01a',
    [0x44b3e022]='weaponspec_melee_spade_01a',
    [0xcd41efd4]='weaponspec_melee_spade_02a',
    [0xf575ff13]='weaponspec_melee_switchblade_default',
    [0xa0f6d6a7]='weaponspec_pistol_civilian_default',
    [0x7f0243fe]='weaponspec_pistol_fiftycal_arcade_topdown',
    [0x29eb8ae0]='weaponspec_pistol_fiftycal_default',
    [0xb46f4efe]='weaponspec_pistol_military_burst',
    [0x362c337e]='weaponspec_pistol_military_default',
    [0x58a6daa2]='weaponspec_pistol_polymer_auto',
    [0x5875b5dc]='weaponspec_pistol_polymer_default',
    [0x63701876]='weaponspec_pistol_service_default',
    [0x9fcad864]='weaponspec_pistol_tactical_default',
    [0xb6bbbe49]='weaponspec_proximity_mine_default',
    [0xb0942fb7]='weaponspec_revolver_civilian_default',
    [0x40c2bfb8]='weaponspec_revolver_compact_default',
    [0xa96d4140]='weaponspec_revolver_heavy_default',
    [0x796a1f2a]='weaponspec_revolver_long_default',
    [0x63900e61]='weaponspec_revolver_magnum_default',
    [0xe33bf980]='weaponspec_shotgun_assault_arcade_topdown',
    [0x8a47693c]='weaponspec_shotgun_assault_default',
    [0x62315124]='weaponspec_shotgun_auto_default',
    [0xa4c51aae]='weaponspec_shotgun_combat_default',
    [0x6ee185ac]='weaponspec_shotgun_double_default',
    [0xdd26fa33]='weaponspec_shotgun_double_short',
    [0xf238661c]='weaponspec_shotgun_pumpaction_default',
    [0x73c0e6bd]='weaponspec_shotgun_pumpaction_short',
    [0x3a7f4de1]='weaponspec_shotgun_sbs_default',
    [0xf6a49c8c]='weaponspec_shotgun_sbs_short',
    [0x2e40179c]='weaponspec_shotgun_semiauto_default',
    [0x218cbd7d]='weaponspec_shotgun_semiauto_short',
    [0x78f78bad]='weaponspec_smg_assault_default',
    [0x42a2194a]='weaponspec_smg_combatpdw_default',
    [0x9b877501]='weaponspec_smg_compact_default',
    [0xedda1bf8]='weaponspec_smg_compact_short',
    [0x5ea6e528]='weaponspec_smg_heavy_default',
    [0x817f229b]='weaponspec_smg_machine_default',
    [0x241c85a2]='weaponspec_smg_micro_default',
    [0x3b209582]='weaponspec_smg_tactical_default',
    [0x13a8dc79]='weaponspec_sniper_country_default',
    [0xf6f083a9]='weaponspec_sniper_heavy_default',
    [0xc4e9d4ed]='weaponspec_sniper_hunter_adv',
    [0x3db03763]='weaponspec_sniper_hunter_default',
    [0x2f824957]='weaponspec_sniper_service_default',
    [0xcecd88ab]='weaponspec_special_flaregun_default',
    [0xf591e1d5]='weaponspec_special_stungun_default',
    [0x300aea9f]='weaponspec_sports_american_football_default',
    [0xb77a8708]='weaponspec_sports_american_football_egg',
    [0x9bfbea47]='weaponspec_sports_american_football_mini',
    [0x665a20b5]='weaponspec_sports_basketball_default',
    [0xccca787d]='weaponspec_sports_fishingrod_default',
    [0x48281305]='weaponspec_sports_flying_disc_default',
    [0x7b806ace]='weaponspec_sports_tennis_racket_default',
    [0xc35c9bf1]='weaponspec_sports_volleyball_default',
    [0xe685e32f]='weaponspec_tacrifle_carbine_default',
    [0x77080f3e]='weaponspec_tacrifle_hunting_default',
    [0xcf339c0d]='weaponspec_tacrifle_marksman_adv',
    [0xacbf3e81]='weaponspec_tacrifle_marksman_default',
    [0x5694b416]='weaponspec_tacrifle_sporting_default',
    [0x25eae03c]='weaponspec_thrown_bomb_default',
    [0x82ace2d4]='weaponspec_thrown_flashbang_default',
    [0xc24e18bf]='weaponspec_thrown_grenade_default',
    [0x7834603f]='weaponspec_thrown_item_default',
    [0x517ab3f0]='weaponspec_thrown_molotov_default',
    [0xa120af7b]='weaponspec_tool_binoculars_hightech',
    [0xeba4bbde]='weaponspec_tool_flashlight_default',
}
local drops,serial,views,requests={},0,{},{}
local function distance2(a,b)
    return (a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2
end
local function sync(src)
    local p=GetPlayerState(src)
    if not p then return end
    local nextView,add,remove={}, {}, {}
    local prev=views[src] or {}
    for _,d in ipairs(drops) do
        if d.bucket==p.bucket and distance2(d,p)<60^2 then
            nextView[d.id]=true
            if not prev[d.id] then add[#add+1]={d.id,d.spec,d.x,d.y,d.z} end
        end
    end
    for id in pairs(prev) do if not nextView[id] then remove[#remove+1]=id end end
    if #add+#remove>0 then TriggerClientEvent('fr:ground',src,add,remove) end
    views[src]=next(nextView) and nextView or nil
end
local function refresh()
    for _,src in ipairs(GetPlayers()) do sync(tonumber(src)) end
end
AddEventHandler('playerDropped',function()
    views[tonumber(source)]=nil
    requests[tonumber(source)]=nil
end)
AddEventHandler('VIMP:playerDied',function(previous)
    local p=GetPlayerState(source)
    if not p or not p.health or p.health>0 then return end
    local spec=specs[previous] or specs[p.weapon]
    if not spec then return end
    if #Config.Weapons>0 then
        local allowed=false
        for _,name in ipairs(Config.Weapons) do if name==spec then allowed=true break end end
        if not allowed then return end
    end
    serial=serial+1
    while #drops>=math.max(1,math.min(32,cfg.MaxDrops)) do table.remove(drops,1) end
    drops[#drops+1]={id=serial,spec=spec,bucket=p.bucket,x=p.x,y=p.y,z=p.z,
        untilMs=GetGameTimer()+cfg.Lifetime*1000}
    refresh()
end)
RegisterNetEvent('fr:takeGround',function()
    local src=tonumber(source)
    local now=GetGameTimer()
    if now<(requests[src] or 0) then return end
    requests[src]=now+300
    local p=GetPlayerState(src)
    if not p or (p.health or 0)<=0 then return end
    local index,best=nil,cfg.Radius^2
    for i,d in ipairs(drops) do
        if d.bucket==p.bucket and d.untilMs>now then
            local dist=distance2(d,p)
            if dist<=best then index,best=i,dist end
        end
    end
    if not index then return end
    local d=table.remove(drops,index)
    TriggerClientEvent('fr:takeWeapon',src,d.spec)
    refresh()
end)
CreateThread(function()
    while true do
        Wait(750)
        local now=GetGameTimer()
        for i=#drops,1,-1 do if drops[i].untilMs<=now then table.remove(drops,i) end end
        if #drops>0 or next(views) then refresh() end
    end
end)
print('free roam: players get the spawn menu (' .. Config.MenuKey .. ' opens it again)')
