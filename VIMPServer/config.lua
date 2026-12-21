Config = {}
Config.CreatorAdminsOnly = false
Config.Creator = {
    MaxObjects = 10000,       -- persistent server-wide quota
    MaxPerZone = 1000,        -- each square of ZoneSize metres
    ZoneSize = 250,
    StreamRadius = 120,       -- metres, at most one zone width
    MaxVisible = 64,          -- nearest objects per client (1..128)
    ReplaceOldest = true,     -- at capacity, replace only the builder's oldest item in that zone
    PlacementDelay = 750,     -- milliseconds between edits per player
}

-- Shown to each player who joins ({name} is their name). Empty: no message.
Config.Welcome = 'Welcome {name}! Type /help for the commands.'

-- Words that are not sent in the chat (the player is told why).
Config.BlockedWords = { }

-- A notice sent to everyone every few minutes (0: none).
Config.AnnounceEveryMinutes = 0
Config.Announce = 'Join our Discord: discord.gg/RwxdJ8BHn7'

-- Stamina: the game's own (VIMPHealth shows it). false: unlimited sprint.
Config.Stamina = true
