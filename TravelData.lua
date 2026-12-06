local _, CD = ...

CD.Travel = {}
local Travel = CD.Travel
local Core = CD.Core

-- =========================================================================
-- 1. CLASSIC VANILLA TRANSIT HUBS (Flight Masters, Cities, Docks, Tram)
-- =========================================================================
-- faction: "A" = Alliance, "H" = Horde, "N" = Neutral / Shared
Travel.HUBS = {
    -- Eastern Kingdoms (Alliance & Neutral)
    STORMWIND       = { name = "Stormwind",       zone = "Stormwind City",      cont = "EK", fac = "A" },
    IRONFORGE       = { name = "Ironforge",       zone = "Ironforge",           cont = "EK", fac = "A" },
    THELSAMAR       = { name = "Thelsamar",       zone = "Loch Modan",          cont = "EK", fac = "A" },
    MENETHIL        = { name = "Menethil Harbor", zone = "Wetlands",            cont = "EK", fac = "A" },
    REFUGE_POINTE   = { name = "Refuge Pointe",   zone = "Arathi Highlands",    cont = "EK", fac = "A" },
    SOUTHSHORE      = { name = "Southshore",      zone = "Hillsbrad Foothills", cont = "EK", fac = "A" },
    AERIE_PEAK      = { name = "Aerie Peak",      zone = "The Hinterlands",     cont = "EK", fac = "A" },
    CHILLWIND       = { name = "Chillwind Camp",  zone = "Western Plaguelands", cont = "EK", fac = "A" },
    LIGHTS_HOPE     = { name = "Light's Hope",    zone = "Eastern Plaguelands", cont = "EK", fac = "N" },
    SENTINEL_HILL   = { name = "Sentinel Hill",   zone = "Westfall",            cont = "EK", fac = "A" },
    LAKESHIRE       = { name = "Lakeshire",       zone = "Redridge Mountains",  cont = "EK", fac = "A" },
    DARKSHIRE       = { name = "Darkshire",       zone = "Duskwood",            cont = "EK", fac = "A" },
    BOOTY_BAY       = { name = "Booty Bay",       zone = "Stranglethorn Vale",  cont = "EK", fac = "N" },
    NETHERGARDE     = { name = "Nethergarde Keep",zone = "Blasted Lands",       cont = "EK", fac = "A" },
    THORIUM_POINT   = { name = "Thorium Point",   zone = "Searing Gorge",       cont = "EK", fac = "N" },
    MORGANS_VIGIL   = { name = "Morgan's Vigil",  zone = "Burning Steppes",     cont = "EK", fac = "A" },
    -- Eastern Kingdoms (Horde)
    UNDERCITY       = { name = "Undercity",       zone = "Undercity",           cont = "EK", fac = "H" },
    SEPULCHER       = { name = "The Sepulcher",   zone = "Silverpine Forest",   cont = "EK", fac = "H" },
    TARREN_MILL     = { name = "Tarren Mill",     zone = "Hillsbrad Foothills", cont = "EK", fac = "H" },
    HAMMERFALL      = { name = "Hammerfall",      zone = "Arathi Highlands",    cont = "EK", fac = "H" },
    REVANTUSK       = { name = "Revantusk",       zone = "The Hinterlands",     cont = "EK", fac = "H" },
    KARGATH         = { name = "Kargath",         zone = "Badlands",            cont = "EK", fac = "H" },
    FLAME_CREST     = { name = "Flame Crest",     zone = "Burning Steppes",     cont = "EK", fac = "H" },
    STONARD         = { name = "Stonard",         zone = "Swamp of Sorrows",    cont = "EK", fac = "H" },
    GROMGOL         = { name = "Grom'gol",        zone = "Stranglethorn Vale",  cont = "EK", fac = "H" },
    -- Kalimdor (Alliance & Neutral)
    RUTHERAN        = { name = "Rut'theran",      zone = "Teldrassil",          cont = "KAL", fac = "A" },
    AUBERDINE       = { name = "Auberdine",       zone = "Darkshore",           cont = "KAL", fac = "A" },
    ASTRANAAR       = { name = "Astranaar",       zone = "Ashenvale",           cont = "KAL", fac = "A" },
    TALONBRANCH     = { name = "Talonbranch",     zone = "Felwood",             cont = "KAL", fac = "A" },
    EVERLOOK        = { name = "Everlook",        zone = "Winterspring",        cont = "KAL", fac = "N" },
    STONETALON_A    = { name = "Stonetalon Peak", zone = "Stonetalon Mountains",cont = "KAL", fac = "A" },
    NIJEL_POINT     = { name = "Nijel's Point",   zone = "Desolace",            cont = "KAL", fac = "A" },
    THERAMORE       = { name = "Theramore",       zone = "Dustwallow Marsh",    cont = "KAL", fac = "A" },
    RATCHET         = { name = "Ratchet",         zone = "The Barrens",         cont = "KAL", fac = "N" },
    FEATHERMOON     = { name = "Feathermoon",     zone = "Feralas",             cont = "KAL", fac = "A" },
    THALANAAR       = { name = "Thalanaar",       zone = "Feralas",             cont = "KAL", fac = "A" },
    GADGETZAN       = { name = "Gadgetzan",       zone = "Tanaris",             cont = "KAL", fac = "N" },
    MARSHALS_REFUGE = { name = "Marshal's Refuge",zone = "Un'Goro Crater",      cont = "KAL", fac = "N" },
    CENARION_HOLD   = { name = "Cenarion Hold",   zone = "Silithus",            cont = "KAL", fac = "N" },
    AZSHARA_A       = { name = "Talrendis Point", zone = "Azshara",             cont = "KAL", fac = "A" },
    -- Kalimdor (Horde)
    ORGRIMMAR       = { name = "Orgrimmar",       zone = "Orgrimmar",           cont = "KAL", fac = "H" },
    CROSSROADS      = { name = "Crossroads",      zone = "The Barrens",         cont = "KAL", fac = "H" },
    THUNDER_BLUFF   = { name = "Thunder Bluff",   zone = "Thunder Bluff",       cont = "KAL", fac = "H" },
    CAMP_TAURAJO    = { name = "Camp Taurajo",    zone = "The Barrens",         cont = "KAL", fac = "H" },
    FREEWIND        = { name = "Freewind Post",   zone = "Thousand Needles",    cont = "KAL", fac = "H" },
    SPLINTERTREE    = { name = "Splintertree",    zone = "Ashenvale",           cont = "KAL", fac = "H" },
    SUN_ROCK        = { name = "Sun Rock Retreat",zone = "Stonetalon Mountains",cont = "KAL", fac = "H" },
    SHADOWPREY      = { name = "Shadowprey",      zone = "Desolace",            cont = "KAL", fac = "H" },
    BRACKENWALL     = { name = "Brackenwall",     zone = "Dustwallow Marsh",    cont = "KAL", fac = "H" },
    CAMP_MOJACHE    = { name = "Camp Mojache",    zone = "Feralas",             cont = "KAL", fac = "H" },
    BLOODVENOM      = { name = "Bloodvenom Post", zone = "Felwood",             cont = "KAL", fac = "H" },
    VALORMOK        = { name = "Valormok",        zone = "Azshara",             cont = "KAL", fac = "H" },
}

-- =========================================================================
-- 2. TRANSIT EDGES (Bidirectional; overridden automatically by learned ChronometryDB.flightTimes!)
-- kind: "FLIGHT", "TRAM", "BOAT", "ZEP", "RIDE" (RIDE scales by mount speed)
-- =========================================================================
Travel.EDGES = {
    -- Alliance EK Flights (Classic baseline seconds)
    { "STORMWIND",     "SENTINEL_HILL", 78,  "FLIGHT", "A" },
    { "STORMWIND",     "LAKESHIRE",     112, "FLIGHT", "A" },
    { "STORMWIND",     "DARKSHIRE",     116, "FLIGHT", "A" },
    { "STORMWIND",     "BOOTY_BAY",     244, "FLIGHT", "A" },
    { "STORMWIND",     "IRONFORGE",     210, "FLIGHT", "A" },
    { "STORMWIND",     "MORGANS_VIGIL", 155, "FLIGHT", "A" },
    { "STORMWIND",     "NETHERGARDE",   176, "FLIGHT", "A" },
    { "SENTINEL_HILL", "DARKSHIRE",     92,  "FLIGHT", "A" },
    { "SENTINEL_HILL", "LAKESHIRE",     128, "FLIGHT", "A" },
    { "SENTINEL_HILL", "BOOTY_BAY",     185, "FLIGHT", "A" },
    { "DARKSHIRE",     "LAKESHIRE",     65,  "FLIGHT", "A" },
    { "DARKSHIRE",     "BOOTY_BAY",     170, "FLIGHT", "A" },
    { "DARKSHIRE",     "NETHERGARDE",   98,  "FLIGHT", "A" },
    { "LAKESHIRE",     "MORGANS_VIGIL", 64,  "FLIGHT", "A" },
    { "IRONFORGE",     "THELSAMAR",     102, "FLIGHT", "A" },
    { "IRONFORGE",     "MENETHIL",      126, "FLIGHT", "A" },
    { "IRONFORGE",     "REFUGE_POINTE", 248, "FLIGHT", "A" },
    { "IRONFORGE",     "SOUTHSHORE",    256, "FLIGHT", "A" },
    { "IRONFORGE",     "THORIUM_POINT", 92,  "FLIGHT", "A" },
    { "IRONFORGE",     "AERIE_PEAK",    296, "FLIGHT", "A" },
    { "IRONFORGE",     "CHILLWIND",     290, "FLIGHT", "A" },
    { "THELSAMAR",     "MENETHIL",      134, "FLIGHT", "A" },
    { "THELSAMAR",     "REFUGE_POINTE", 168, "FLIGHT", "A" },
    { "THELSAMAR",     "THORIUM_POINT", 118, "FLIGHT", "A" },
    { "MENETHIL",      "REFUGE_POINTE", 112, "FLIGHT", "A" },
    { "MENETHIL",      "SOUTHSHORE",    108, "FLIGHT", "A" },
    { "MENETHIL",      "THELSAMAR",     134, "FLIGHT", "A" },
    { "REFUGE_POINTE", "SOUTHSHORE",    88,  "FLIGHT", "A" },
    { "REFUGE_POINTE", "AERIE_PEAK",    74,  "FLIGHT", "A" },
    { "SOUTHSHORE",    "AERIE_PEAK",    72,  "FLIGHT", "A" },
    { "SOUTHSHORE",    "CHILLWIND",     82,  "FLIGHT", "A" },
    { "AERIE_PEAK",    "CHILLWIND",     62,  "FLIGHT", "A" },
    { "AERIE_PEAK",    "LIGHTS_HOPE",   142, "FLIGHT", "A" },
    { "CHILLWIND",     "LIGHTS_HOPE",   148, "FLIGHT", "A" },
    { "THORIUM_POINT", "MORGANS_VIGIL", 104, "FLIGHT", "A" },
    { "MORGANS_VIGIL", "NETHERGARDE",   165, "FLIGHT", "A" },

    -- Deeprun Tram (Stormwind <-> Ironforge: avg wait + ride = ~75s, way faster than flying 210s!)
    { "STORMWIND",     "IRONFORGE",     75,  "TRAM",   "A" },

    -- Boats (wait + crossing avg)
    { "MENETHIL",      "THERAMORE",     185, "BOAT",   "N" },
    { "MENETHIL",      "AUBERDINE",     195, "BOAT",   "A" },
    { "BOOTY_BAY",     "RATCHET",       195, "BOAT",   "N" },
    { "AUBERDINE",     "RUTHERAN",      85,  "BOAT",   "A" },

    -- Alliance Kalimdor Flights
    { "AUBERDINE",     "ASTRANAAR",     168, "FLIGHT", "A" },
    { "AUBERDINE",     "STONETALON_A",  182, "FLIGHT", "A" },
    { "AUBERDINE",     "NIJEL_POINT",   285, "FLIGHT", "A" },
    { "AUBERDINE",     "TALONBRANCH",   190, "FLIGHT", "A" },
    { "AUBERDINE",     "THERAMORE",     540, "FLIGHT", "A" },
    { "AUBERDINE",     "FEATHERMOON",   460, "FLIGHT", "A" },
    { "ASTRANAAR",     "STONETALON_A",  145, "FLIGHT", "A" },
    { "ASTRANAAR",     "AZSHARA_A",     148, "FLIGHT", "A" },
    { "ASTRANAAR",     "TALONBRANCH",   215, "FLIGHT", "A" },
    { "ASTRANAAR",     "THERAMORE",     375, "FLIGHT", "A" },
    { "TALONBRANCH",   "EVERLOOK",      120, "FLIGHT", "A" },
    { "AZSHARA_A",     "EVERLOOK",      175, "FLIGHT", "A" },
    { "AZSHARA_A",     "THERAMORE",     320, "FLIGHT", "A" },
    { "NIJEL_POINT",   "FEATHERMOON",   220, "FLIGHT", "A" },
    { "NIJEL_POINT",   "THERAMORE",     295, "FLIGHT", "A" },
    { "THERAMORE",     "RATCHET",       115, "FLIGHT", "A" },
    { "THERAMORE",     "THALANAAR",     162, "FLIGHT", "A" },
    { "THERAMORE",     "GADGETZAN",     158, "FLIGHT", "A" },
    { "THERAMORE",     "FEATHERMOON",   315, "FLIGHT", "A" },
    { "THALANAAR",     "FEATHERMOON",   182, "FLIGHT", "A" },
    { "THALANAAR",     "GADGETZAN",     174, "FLIGHT", "A" },
    { "GADGETZAN",     "MARSHALS_REFUGE",105,"FLIGHT", "N" },
    { "GADGETZAN",     "CENARION_HOLD", 232, "FLIGHT", "N" },
    { "MARSHALS_REFUGE","CENARION_HOLD",138, "FLIGHT", "N" },
    { "FEATHERMOON",   "CENARION_HOLD", 190, "FLIGHT", "A" },

    -- Horde EK Flights & Zeppelins
    { "UNDERCITY",     "SEPULCHER",     108, "FLIGHT", "H" },
    { "UNDERCITY",     "TARREN_MILL",   138, "FLIGHT", "H" },
    { "UNDERCITY",     "HAMMERFALL",    275, "FLIGHT", "H" },
    { "UNDERCITY",     "REVANTUSK",     265, "FLIGHT", "H" },
    { "UNDERCITY",     "LIGHTS_HOPE",   255, "FLIGHT", "H" },
    { "UNDERCITY",     "KARGATH",       475, "FLIGHT", "H" },
    { "TARREN_MILL",   "HAMMERFALL",    118, "FLIGHT", "H" },
    { "TARREN_MILL",   "REVANTUSK",     122, "FLIGHT", "H" },
    { "HAMMERFALL",    "KARGATH",       240, "FLIGHT", "H" },
    { "KARGATH",       "THORIUM_POINT", 62,  "FLIGHT", "H" },
    { "KARGATH",       "FLAME_CREST",   88,  "FLIGHT", "H" },
    { "KARGATH",       "STONARD",       245, "FLIGHT", "H" },
    { "KARGATH",       "BOOTY_BAY",     365, "FLIGHT", "H" },
    { "KARGATH",       "GROMGOL",       315, "FLIGHT", "H" },
    { "GROMGOL",       "BOOTY_BAY",     82,  "FLIGHT", "H" },
    { "GROMGOL",       "STONARD",       172, "FLIGHT", "H" },
    { "ORGRIMMAR",     "UNDERCITY",     190, "ZEP",    "H" },
    { "ORGRIMMAR",     "GROMGOL",       195, "ZEP",    "H" },
    { "UNDERCITY",     "GROMGOL",       200, "ZEP",    "H" },

    -- Horde Kalimdor Flights
    { "ORGRIMMAR",     "CROSSROADS",    112, "FLIGHT", "H" },
    { "ORGRIMMAR",     "THUNDER_BLUFF", 215, "FLIGHT", "H" },
    { "ORGRIMMAR",     "SPLINTERTREE",  105, "FLIGHT", "H" },
    { "ORGRIMMAR",     "VALORMOK",      95,  "FLIGHT", "H" },
    { "ORGRIMMAR",     "EVERLOOK",      285, "FLIGHT", "H" },
    { "ORGRIMMAR",     "GADGETZAN",     395, "FLIGHT", "H" },
    { "CROSSROADS",    "RATCHET",       58,  "FLIGHT", "H" },
    { "CROSSROADS",    "CAMP_TAURAJO",  82,  "FLIGHT", "H" },
    { "CROSSROADS",    "THUNDER_BLUFF", 162, "FLIGHT", "H" },
    { "CROSSROADS",    "SUN_ROCK",      148, "FLIGHT", "H" },
    { "CROSSROADS",    "BRACKENWALL",   162, "FLIGHT", "H" },
    { "CROSSROADS",    "FREEWIND",      185, "FLIGHT", "H" },
    { "CROSSROADS",    "GADGETZAN",     302, "FLIGHT", "H" },
    { "CROSSROADS",    "BLOODVENOM",    250, "FLIGHT", "H" },
    { "SUN_ROCK",      "SHADOWPREY",    195, "FLIGHT", "H" },
    { "SHADOWPREY",    "CAMP_MOJACHE",  195, "FLIGHT", "H" },
    { "CAMP_MOJACHE",  "FREEWIND",      110, "FLIGHT", "H" },
    { "CAMP_MOJACHE",  "GADGETZAN",     195, "FLIGHT", "H" },
    { "FREEWIND",      "GADGETZAN",     94,  "FLIGHT", "H" },

    -- Key Overland Ride Shortcuts (base seconds on 60% mount; auto-adjusted if foot or 100%)
    { "IRONFORGE",     "THELSAMAR",     240, "RIDE",   "N" },
    { "THELSAMAR",     "KARGATH",       195, "RIDE",   "N" }, -- Loch Modan -> Badlands pass!
    { "MENETHIL",      "REFUGE_POINTE", 230, "RIDE",   "N" }, -- Wetlands -> Thandol Span -> Arathi
    { "REFUGE_POINTE", "SOUTHSHORE",    210, "RIDE",   "N" },
    { "SOUTHSHORE",    "TARREN_MILL",   75,  "RIDE",   "N" },
    { "DARKSHIRE",     "STONARD",       175, "RIDE",   "N" }, -- Duskwood -> Deadwind Pass -> Swamp of Sorrows
    { "STORMWIND",     "DARKSHIRE",     185, "RIDE",   "N" },
    { "STORMWIND",     "SENTINEL_HILL", 155, "RIDE",   "N" },
    { "RATCHET",       "CROSSROADS",    115, "RIDE",   "N" },
    { "THALANAAR",     "FREEWIND",      120, "RIDE",   "N" },
}

-- =========================================================================
-- 3. CLASSIC VANILLA ZONES (Level Bands Calibrated for L1-60)
-- At L37: Hillsbrad=GREY, Thousand Needles=GREEN, Arathi=YELLOW, Alterac/Badlands=ORANGE, Hinterlands=RED
-- =========================================================================
Travel.ZONES = {
    { name = "Elwynn Forest",        minLvl = 1,  maxLvl = 10, cont = "EK",  hubA = "STORMWIND",       hubH = "GROMGOL",       rideA = 60,  rideH = 420 },
    { name = "Dun Morogh",           minLvl = 1,  maxLvl = 10, cont = "EK",  hubA = "IRONFORGE",       hubH = "KARGATH",       rideA = 60,  rideH = 380 },
    { name = "Westfall",             minLvl = 10, maxLvl = 20, cont = "EK",  hubA = "SENTINEL_HILL",   hubH = "GROMGOL",       rideA = 35,  rideH = 340 },
    { name = "Loch Modan",           minLvl = 10, maxLvl = 20, cont = "EK",  hubA = "THELSAMAR",       hubH = "KARGATH",       rideA = 35,  rideH = 210 },
    { name = "Darkshore",            minLvl = 10, maxLvl = 20, cont = "KAL", hubA = "AUBERDINE",       hubH = "SPLINTERTREE",  rideA = 40,  rideH = 260 },
    { name = "The Barrens",          minLvl = 10, maxLvl = 25, cont = "KAL", hubA = "RATCHET",         hubH = "CROSSROADS",    rideA = 60,  rideH = 35  },
    { name = "Redridge Mountains",   minLvl = 15, maxLvl = 25, cont = "EK",  hubA = "LAKESHIRE",       hubH = "FLAME_CREST",   rideA = 35,  rideH = 180 },
    { name = "Stonetalon Mountains", minLvl = 15, maxLvl = 27, cont = "KAL", hubA = "STONETALON_A",    hubH = "SUN_ROCK",      rideA = 50,  rideH = 35  },
    { name = "Ashenvale",            minLvl = 18, maxLvl = 30, cont = "KAL", hubA = "ASTRANAAR",       hubH = "SPLINTERTREE",  rideA = 40,  rideH = 40  },
    { name = "Duskwood",             minLvl = 18, maxLvl = 30, cont = "EK",  hubA = "DARKSHIRE",       hubH = "GROMGOL",       rideA = 35,  rideH = 210 },
    { name = "Wetlands",             minLvl = 20, maxLvl = 30, cont = "EK",  hubA = "MENETHIL",        hubH = "HAMMERFALL",    rideA = 45,  rideH = 260 },
    { name = "Hillsbrad Foothills",  minLvl = 20, maxLvl = 30, cont = "EK",  hubA = "SOUTHSHORE",      hubH = "TARREN_MILL",   rideA = 40,  rideH = 35  },
    { name = "Thousand Needles",     minLvl = 25, maxLvl = 35, cont = "KAL", hubA = "THALANAAR",       hubH = "FREEWIND",      rideA = 90,  rideH = 40  },
    { name = "Desolace",             minLvl = 30, maxLvl = 40, cont = "KAL", hubA = "NIJEL_POINT",     hubH = "SHADOWPREY",    rideA = 60,  rideH = 55  },
    { name = "Arathi Highlands",     minLvl = 30, maxLvl = 40, cont = "EK",  hubA = "REFUGE_POINTE",   hubH = "HAMMERFALL",    rideA = 40,  rideH = 40  },
    { name = "Stranglethorn Vale",   minLvl = 30, maxLvl = 45, cont = "EK",  hubA = "BOOTY_BAY",       hubH = "GROMGOL",       rideA = 85,  rideH = 45  },
    { name = "Dustwallow Marsh",     minLvl = 35, maxLvl = 43, cont = "KAL", hubA = "THERAMORE",       hubH = "BRACKENWALL",   rideA = 55,  rideH = 45  },
    { name = "Alterac Mountains",    minLvl = 36, maxLvl = 42, cont = "EK",  hubA = "SOUTHSHORE",      hubH = "TARREN_MILL",   rideA = 115, rideH = 65  },
    { name = "Badlands",             minLvl = 36, maxLvl = 44, cont = "EK",  hubA = "THELSAMAR",       hubH = "KARGATH",       rideA = 165, rideH = 35  },
    { name = "Swamp of Sorrows",     minLvl = 36, maxLvl = 43, cont = "EK",  hubA = "DARKSHIRE",       hubH = "STONARD",       rideA = 175, rideH = 35  },
    { name = "Feralas",              minLvl = 40, maxLvl = 50, cont = "KAL", hubA = "FEATHERMOON",     hubH = "CAMP_MOJACHE",  rideA = 75,  rideH = 45  },
    { name = "The Hinterlands",      minLvl = 40, maxLvl = 50, cont = "EK",  hubA = "AERIE_PEAK",      hubH = "REVANTUSK",     rideA = 55,  rideH = 45  },
    { name = "Tanaris",              minLvl = 40, maxLvl = 50, cont = "KAL", hubA = "GADGETZAN",       hubH = "GADGETZAN",     rideA = 45,  rideH = 45  },
    { name = "Searing Gorge",        minLvl = 43, maxLvl = 50, cont = "EK",  hubA = "THORIUM_POINT",   hubH = "THORIUM_POINT", rideA = 35,  rideH = 35  },
    { name = "Azshara",              minLvl = 45, maxLvl = 55, cont = "KAL", hubA = "AZSHARA_A",       hubH = "VALORMOK",      rideA = 65,  rideH = 65  },
    { name = "Blasted Lands",        minLvl = 45, maxLvl = 55, cont = "EK",  hubA = "NETHERGARDE",     hubH = "STONARD",       rideA = 45,  rideH = 125 },
    { name = "Felwood",              minLvl = 48, maxLvl = 55, cont = "KAL", hubA = "TALONBRANCH",     hubH = "BLOODVENOM",    rideA = 60,  rideH = 55  },
    { name = "Un'Goro Crater",       minLvl = 48, maxLvl = 55, cont = "KAL", hubA = "MARSHALS_REFUGE", hubH = "MARSHALS_REFUGE",rideA = 45, rideH = 45  },
    { name = "Burning Steppes",      minLvl = 50, maxLvl = 58, cont = "EK",  hubA = "MORGANS_VIGIL",   hubH = "FLAME_CREST",   rideA = 45,  rideH = 45  },
    { name = "Western Plaguelands",  minLvl = 51, maxLvl = 58, cont = "EK",  hubA = "CHILLWIND",       hubH = "UNDERCITY",     rideA = 45,  rideH = 140 },
    { name = "Eastern Plaguelands",  minLvl = 53, maxLvl = 60, cont = "EK",  hubA = "LIGHTS_HOPE",     hubH = "LIGHTS_HOPE",   rideA = 50,  rideH = 50  },
    { name = "Winterspring",         minLvl = 53, maxLvl = 60, cont = "KAL", hubA = "EVERLOOK",        hubH = "EVERLOOK",      rideA = 45,  rideH = 45  },
    { name = "Silithus",             minLvl = 55, maxLvl = 60, cont = "KAL", hubA = "CENARION_HOLD",   hubH = "CENARION_HOLD", rideA = 45,  rideH = 45  },
}

-- =========================================================================
-- 4. CLASSIC VANILLA DUNGEONS
-- =========================================================================
Travel.DUNGEONS = {
    { name = "The Deadmines",        zone = "Westfall",            minLvl = 17, maxLvl = 24, cont = "EK",  hubA = "SENTINEL_HILL",   hubH = "GROMGOL",       rideA = 75,  rideH = 360, isDungeon = true },
    { name = "Wailing Caverns",      zone = "The Barrens",         minLvl = 17, maxLvl = 24, cont = "KAL", hubA = "RATCHET",         hubH = "CROSSROADS",    rideA = 145, rideH = 80,  isDungeon = true },
    { name = "Shadowfang Keep",      zone = "Silverpine Forest",   minLvl = 22, maxLvl = 29, cont = "EK",  hubA = "SOUTHSHORE",      hubH = "SEPULCHER",     rideA = 210, rideH = 65,  isDungeon = true },
    { name = "Blackfathom Deeps",    zone = "Ashenvale",           minLvl = 24, maxLvl = 31, cont = "KAL", hubA = "AUBERDINE",       hubH = "SPLINTERTREE",  rideA = 190, rideH = 210, isDungeon = true },
    { name = "The Stockade",         zone = "Stormwind City",      minLvl = 24, maxLvl = 32, cont = "EK",  hubA = "STORMWIND",       hubH = "GROMGOL",       rideA = 35,  rideH = 460, isDungeon = true },
    { name = "Gnomeregan",           zone = "Dun Morogh",          minLvl = 29, maxLvl = 36, cont = "EK",  hubA = "IRONFORGE",       hubH = "BOOTY_BAY",     rideA = 140, rideH = 35,  isDungeon = true },
    { name = "Razorfen Kraul",       zone = "The Barrens",         minLvl = 29, maxLvl = 36, cont = "KAL", hubA = "THERAMORE",       hubH = "CAMP_TAURAJO",  rideA = 210, rideH = 115, isDungeon = true },
    { name = "SM: Library / Armory", zone = "Tirisfal Glades",     minLvl = 33, maxLvl = 40, cont = "EK",  hubA = "SOUTHSHORE",      hubH = "UNDERCITY",     rideA = 295, rideH = 120, isDungeon = true },
    { name = "SM: Cathedral",        zone = "Tirisfal Glades",     minLvl = 36, maxLvl = 42, cont = "EK",  hubA = "SOUTHSHORE",      hubH = "UNDERCITY",     rideA = 295, rideH = 120, isDungeon = true },
    { name = "Razorfen Downs",       zone = "The Barrens",         minLvl = 37, maxLvl = 44, cont = "KAL", hubA = "THERAMORE",       hubH = "CAMP_TAURAJO",  rideA = 225, rideH = 135, isDungeon = true },
    { name = "Uldaman",              zone = "Badlands",            minLvl = 41, maxLvl = 48, cont = "EK",  hubA = "THELSAMAR",       hubH = "KARGATH",       rideA = 185, rideH = 95,  isDungeon = true },
    { name = "Zul'Farrak",           zone = "Tanaris",             minLvl = 44, maxLvl = 50, cont = "KAL", hubA = "GADGETZAN",       hubH = "GADGETZAN",     rideA = 85,  rideH = 85,  isDungeon = true },
    { name = "Maraudon",             zone = "Desolace",            minLvl = 46, maxLvl = 53, cont = "KAL", hubA = "NIJEL_POINT",     hubH = "SHADOWPREY",    rideA = 185, rideH = 120, isDungeon = true },
    { name = "Sunken Temple",        zone = "Swamp of Sorrows",    minLvl = 50, maxLvl = 56, cont = "EK",  hubA = "DARKSHIRE",       hubH = "STONARD",       rideA = 220, rideH = 75,  isDungeon = true },
    { name = "Blackrock Depths",     zone = "Searing Gorge",       minLvl = 52, maxLvl = 60, cont = "EK",  hubA = "THORIUM_POINT",   hubH = "THORIUM_POINT", rideA = 105, rideH = 105, isDungeon = true },
    { name = "Blackrock Spire",      zone = "Burning Steppes",     minLvl = 55, maxLvl = 60, cont = "EK",  hubA = "MORGANS_VIGIL",   hubH = "FLAME_CREST",   rideA = 120, rideH = 90,  isDungeon = true },
    { name = "Stratholme",           zone = "Eastern Plaguelands", minLvl = 58, maxLvl = 60, cont = "EK",  hubA = "LIGHTS_HOPE",     hubH = "LIGHTS_HOPE",   rideA = 155, rideH = 155, isDungeon = true },
    { name = "Scholomance",          zone = "Western Plaguelands", minLvl = 58, maxLvl = 60, cont = "EK",  hubA = "CHILLWIND",       hubH = "UNDERCITY",     rideA = 135, rideH = 220, isDungeon = true },
}

-- =========================================================================
-- 5. CLASSIC BOATS, TRAM & ZEPPELINS (Self-Calibrating Cycle Definitions)
-- =========================================================================
Travel.BOAT_ROUTES = {
    { id = "MENETHIL_THERAMORE", name = "Menethil <-> Theramore",  kind = "BOAT", fac = "N", defaultCycle = 240, dockZones = { "Wetlands", "Dustwallow Marsh" },         dockSubs = { "Menethil Harbor", "Theramore Isle" } },
    { id = "MENETHIL_AUBERDINE", name = "Menethil <-> Auberdine",  kind = "BOAT", fac = "A", defaultCycle = 240, dockZones = { "Wetlands", "Darkshore" },                dockSubs = { "Menethil Harbor", "Auberdine" } },
    { id = "BOOTYBAY_RATCHET",   name = "Booty Bay <-> Ratchet",   kind = "BOAT", fac = "N", defaultCycle = 245, dockZones = { "Stranglethorn Vale", "The Barrens" },    dockSubs = { "Booty Bay", "Ratchet" } },
    { id = "AUBERDINE_RUTHERAN", name = "Auberdine <-> Rut'theran",kind = "BOAT", fac = "A", defaultCycle = 135, dockZones = { "Darkshore", "Teldrassil" },              dockSubs = { "Auberdine", "Rut'theran Village" } },
    { id = "SW_IF_TRAM",         name = "Stormwind <-> Ironforge", kind = "TRAM", fac = "A", defaultCycle = 110, dockZones = { "Deeprun Tram", "Stormwind City", "Ironforge" }, dockSubs = { "Deeprun Tram" } },
    { id = "ORG_UC_ZEP",         name = "Orgrimmar <-> Undercity", kind = "ZEP",  fac = "H", defaultCycle = 240, dockZones = { "Durotar", "Tirisfal Glades" },           dockSubs = { "Brill", "Orgrimmar" } },
    { id = "ORG_GG_ZEP",         name = "Orgrimmar <-> Grom'gol",  kind = "ZEP",  fac = "H", defaultCycle = 245, dockZones = { "Durotar", "Stranglethorn Vale" },        dockSubs = { "Grom'gol Base Camp", "Orgrimmar" } },
    { id = "UC_GG_ZEP",          name = "Undercity <-> Grom'gol",  kind = "ZEP",  fac = "H", defaultCycle = 245, dockZones = { "Tirisfal Glades", "Stranglethorn Vale" },dockSubs = { "Grom'gol Base Camp", "Brill" } },
}

-- =========================================================================
-- 6. LOCATION -> HUB RESOLVER (Handles Zones, Subzones & Hearth Bind Names)
-- =========================================================================
local ALIAS_TO_HUB = {
    ["stormwind"] = "STORMWIND", ["stormwind city"] = "STORMWIND", ["elwynn forest"] = "STORMWIND", ["goldshire"] = "STORMWIND", ["deeprun tram"] = "STORMWIND",
    ["the gilded rose"] = "STORMWIND", ["gilded rose"] = "STORMWIND", ["lion s pride inn"] = "STORMWIND", ["lions pride inn"] = "STORMWIND", ["pig and whistle"] = "STORMWIND", ["blue recluse"] = "STORMWIND", ["slaughtered lamb"] = "STORMWIND", ["trade district"] = "STORMWIND",
    ["ironforge"] = "IRONFORGE", ["dun morogh"] = "IRONFORGE", ["kharanos"] = "IRONFORGE",
    ["stonefire tavern"] = "IRONFORGE", ["thunderbrew distillery"] = "IRONFORGE", ["the commons"] = "IRONFORGE",
    ["thelsamar"] = "THELSAMAR", ["loch modan"] = "THELSAMAR", ["stoutlager inn"] = "THELSAMAR",
    ["menethil harbor"] = "MENETHIL", ["menethil"] = "MENETHIL", ["wetlands"] = "MENETHIL", ["deepwater tavern"] = "MENETHIL",
    ["refuge pointe"] = "REFUGE_POINTE", ["arathi highlands"] = "REFUGE_POINTE",
    ["southshore"] = "SOUTHSHORE", ["hillsbrad foothills"] = "SOUTHSHORE", ["alterac mountains"] = "SOUTHSHORE",
    ["aerie peak"] = "AERIE_PEAK", ["the hinterlands"] = "AERIE_PEAK", ["hinterlands"] = "AERIE_PEAK",
    ["chillwind camp"] = "CHILLWIND", ["western plaguelands"] = "CHILLWIND",
    ["light s hope chapel"] = "LIGHTS_HOPE", ["lights hope"] = "LIGHTS_HOPE", ["eastern plaguelands"] = "LIGHTS_HOPE",
    ["sentinel hill"] = "SENTINEL_HILL", ["westfall"] = "SENTINEL_HILL", ["sentinel hill inn"] = "SENTINEL_HILL",
    ["lakeshire"] = "LAKESHIRE", ["redridge mountains"] = "LAKESHIRE", ["lakeshire inn"] = "LAKESHIRE",
    ["darkshire"] = "DARKSHIRE", ["duskwood"] = "DARKSHIRE", ["deadwind pass"] = "DARKSHIRE", ["scarlet raven tavern"] = "DARKSHIRE", ["scarlet raven"] = "DARKSHIRE",
    ["booty bay"] = "BOOTY_BAY", ["stranglethorn vale"] = "BOOTY_BAY", ["salty sailor tavern"] = "BOOTY_BAY", ["salty sailor"] = "BOOTY_BAY",
    ["nethergarde keep"] = "NETHERGARDE", ["blasted lands"] = "NETHERGARDE",
    ["thorium point"] = "THORIUM_POINT", ["searing gorge"] = "THORIUM_POINT",
    ["morgan s vigil"] = "MORGANS_VIGIL", ["burning steppes"] = "MORGANS_VIGIL",
    ["badlands"] = "THELSAMAR",
    ["swamp of sorrows"] = "DARKSHIRE",
    ["undercity"] = "UNDERCITY", ["tirisfal glades"] = "UNDERCITY", ["brill"] = "UNDERCITY", ["gallows end tavern"] = "UNDERCITY", ["trade quarter"] = "UNDERCITY",
    ["the sepulcher"] = "SEPULCHER", ["silverpine forest"] = "SEPULCHER",
    ["tarren mill"] = "TARREN_MILL",
    ["hammerfall"] = "HAMMERFALL",
    ["revantusk village"] = "REVANTUSK",
    ["kargath"] = "KARGATH",
    ["flame crest"] = "FLAME_CREST",
    ["stonard"] = "STONARD",
    ["grom gol base camp"] = "GROMGOL", ["grom gol"] = "GROMGOL",
    ["darnassus"] = "RUTHERAN", ["teldrassil"] = "RUTHERAN", ["rut theran village"] = "RUTHERAN", ["dolanaar"] = "RUTHERAN", ["craftsmen s terrace"] = "RUTHERAN",
    ["auberdine"] = "AUBERDINE", ["darkshore"] = "AUBERDINE",
    ["astranaar"] = "ASTRANAAR", ["ashenvale"] = "ASTRANAAR",
    ["talonbranch glade"] = "TALONBRANCH", ["felwood"] = "TALONBRANCH",
    ["everlook"] = "EVERLOOK", ["winterspring"] = "EVERLOOK",
    ["stonetalon peak"] = "STONETALON_A", ["stonetalon mountains"] = "STONETALON_A",
    ["nijel s point"] = "NIJEL_POINT", ["desolace"] = "NIJEL_POINT",
    ["theramore isle"] = "THERAMORE", ["theramore"] = "THERAMORE", ["dustwallow marsh"] = "THERAMORE", ["foothold citadel"] = "THERAMORE",
    ["ratchet"] = "RATCHET", ["the barrens"] = "RATCHET", ["broken keel tavern"] = "RATCHET",
    ["feathermoon stronghold"] = "FEATHERMOON", ["feathermoon"] = "FEATHERMOON", ["feralas"] = "FEATHERMOON",
    ["thalanaar"] = "THALANAAR", ["thousand needles"] = "THALANAAR",
    ["gadgetzan"] = "GADGETZAN", ["tanaris"] = "GADGETZAN",
    ["marshal s refuge"] = "MARSHALS_REFUGE", ["un goro crater"] = "MARSHALS_REFUGE",
    ["cenarion hold"] = "CENARION_HOLD", ["silithus"] = "CENARION_HOLD",
    ["talrendis point"] = "AZSHARA_A", ["azshara"] = "AZSHARA_A",
    ["orgrimmar"] = "ORGRIMMAR", ["durotar"] = "ORGRIMMAR", ["razor hill"] = "ORGRIMMAR", ["valley of strength"] = "ORGRIMMAR", ["broken tusk"] = "ORGRIMMAR",
    ["the crossroads"] = "CROSSROADS", ["crossroads"] = "CROSSROADS",
    ["thunder bluff"] = "THUNDER_BLUFF", ["mulgore"] = "THUNDER_BLUFF", ["bloodhoof village"] = "THUNDER_BLUFF", ["lower rise"] = "THUNDER_BLUFF",
    ["camp taurajo"] = "CAMP_TAURAJO",
    ["freewind post"] = "FREEWIND",
    ["splintertree post"] = "SPLINTERTREE",
    ["sun rock retreat"] = "SUN_ROCK",
    ["shadowprey village"] = "SHADOWPREY",
    ["brackenwall village"] = "BRACKENWALL",
    ["camp mojache"] = "CAMP_MOJACHE",
    ["bloodvenom post"] = "BLOODVENOM",
    ["valormok"] = "VALORMOK",
}

local HORDE_ZONE_OVERRIDES = {
    ["hillsbrad foothills"] = "TARREN_MILL",
    ["alterac mountains"] = "TARREN_MILL",
    ["arathi highlands"] = "HAMMERFALL",
    ["the hinterlands"] = "REVANTUSK",
    ["badlands"] = "KARGATH",
    ["swamp of sorrows"] = "STONARD",
    ["stranglethorn vale"] = "GROMGOL",
    ["burning steppes"] = "FLAME_CREST",
    ["the barrens"] = "CROSSROADS",
    ["thousand needles"] = "FREEWIND",
    ["ashenvale"] = "SPLINTERTREE",
    ["stonetalon mountains"] = "SUN_ROCK",
    ["desolace"] = "SHADOWPREY",
    ["dustwallow marsh"] = "BRACKENWALL",
    ["feralas"] = "CAMP_MOJACHE",
    ["felwood"] = "BLOODVENOM",
    ["azshara"] = "VALORMOK",
    ["blasted lands"] = "STONARD",
}

function Travel.ResolveHub(locationText, faction)
    if type(locationText) ~= "string" or locationText == "" then return nil end
    local nk = Core.NormKey(locationText)
    if faction == "Horde" and HORDE_ZONE_OVERRIDES[nk] then
        return HORDE_ZONE_OVERRIDES[nk]
    end
    if ALIAS_TO_HUB[nk] then return ALIAS_TO_HUB[nk] end
    for alias, hub in pairs(ALIAS_TO_HUB) do
        if nk:find(alias, 1, true) then
            return hub
        end
    end
    return nil
end

function Travel.GetLearnedFlightSeconds(hubA, hubB)
    if not CD.db or type(CD.db.flightTimes) ~= "table" then return nil end
    local aName = Travel.HUBS[hubA] and Travel.HUBS[hubA].name or hubA
    local bName = Travel.HUBS[hubB] and Travel.HUBS[hubB].name or hubB
    local k1 = Core.NormKey(aName) .. ">" .. Core.NormKey(bName)
    local r1 = CD.db.flightTimes[k1]
    if type(r1) == "table" and (r1.sec or 0) > 5 then return math.floor(r1.sec + 0.5), true end
    local k2 = Core.NormKey(bName) .. ">" .. Core.NormKey(aName)
    local r2 = CD.db.flightTimes[k2]
    if type(r2) == "table" and (r2.sec or 0) > 5 then return math.floor(r2.sec + 0.5), true end
    return nil, false
end

-- Mount speed multiplier relative to 60% mount baseline (foot ~1.6x slower, 100% epic ~0.8x faster)
function Travel.GetRideMultiplier()
    local lvl = Core.GetPlayerLevel()
    if lvl >= 60 then return 0.85
    elseif lvl >= 40 then return 1.00
    else return 1.45 end
end

-- Real travel speed in yards/sec (base foot = 7.0 yd/s, 60% mount = 11.2 yd/s, 100% epic = 14.0 yd/s)
function Travel.GetTravelSpeedYardsPerSec()
    if GetUnitSpeed then
        local cur = Core.SafeCall(GetUnitSpeed, "player")
        if type(cur) == "number" and cur >= 6.8 then
            return cur
        end
    end
    if IsMounted and Core.SafeCall(IsMounted) then
        return (Core.GetPlayerLevel() >= 60) and 14.0 or 11.2
    end
    local lvl = Core.GetPlayerLevel()
    if lvl >= 60 then return 14.0
    elseif lvl >= 40 then return 11.2
    else return 7.0 end
end

-- =========================================================================
-- 6B. PER-CHARACTER DISCOVERED FLIGHT MASTER HELPERS
-- =========================================================================
function Travel.GetDiscoveredFPMap()
    if not CD.db or type(CD.db.discoveredFPs) ~= "table" or not CD.charKey then return nil, 0 end
    local rec = CD.db.discoveredFPs[CD.charKey]
    if type(rec) ~= "table" then return nil, 0 end
    local cnt = 0
    for _ in pairs(rec) do cnt = cnt + 1 end
    return rec, cnt
end

function Travel.HasDiscoveredFP(hubID)
    if not hubID then return true end
    local rec, cnt = Travel.GetDiscoveredFPMap()
    if cnt <= 0 then return true end -- not yet scanned on this character; don't falsely warn
    return rec[hubID] == true
end

function Travel.GetDiscoveredFPSummary()
    local fac = Core.GetPlayerFaction()
    local facCode = (fac == "Horde") and "H" or "A"
    local rec, cnt = Travel.GetDiscoveredFPMap()
    local totalAvail = 0
    local missing = {}
    local unlocked = {}
    for hubID, h in pairs(Travel.HUBS) do
        if h.fac == "N" or h.fac == facCode then
            totalAvail = totalAvail + 1
            if rec and rec[hubID] then
                table.insert(unlocked, h.name .. " (" .. h.zone .. ")")
            else
                table.insert(missing, { id = hubID, name = h.name, zone = h.zone, cont = h.cont })
            end
        end
    end
    table.sort(unlocked)
    table.sort(missing, function(a, b) return a.name < b.name end)
    return {
        scanned = (cnt > 0),
        unlockedCount = cnt,
        totalCount = totalAvail,
        unlocked = unlocked,
        missing = missing,
    }
end

function Travel.GetAllCharFPMatrix()
    local fac = Core.GetPlayerFaction()
    local facCode = (fac == "Horde") and "H" or "A"
    local hubs = {}
    for hubID, h in pairs(Travel.HUBS) do
        if h.fac == "N" or h.fac == facCode then
            table.insert(hubs, { id = hubID, name = h.name, zone = h.zone, cont = h.cont or "", fac = h.fac })
        end
    end
    table.sort(hubs, function(a, b)
        if a.cont ~= b.cont then return a.cont < b.cont end
        return a.name < b.name
    end)

    local chars = {}
    local curKey = CD.charKey or Core.GetPlayerKey()
    local facTbl = (CD.db and type(CD.db.charFaction) == "table") and CD.db.charFaction or {}
    if CD.db and type(CD.db.discoveredFPs) == "table" then
        for ck, fmap in pairs(CD.db.discoveredFPs) do
            if type(fmap) == "table" then
                local isCur = (ck == curKey)
                -- Score each alt against its OWN faction's hubs (legacy records w/o charFaction -> current faction)
                local altFac = isCur and fac or facTbl[ck]
                if altFac ~= "Horde" and altFac ~= "Alliance" then altFac = fac end
                local altCode = (altFac == "Horde") and "H" or "A"
                local cnt, tot = 0, 0
                for hubID, h in pairs(Travel.HUBS) do
                    if h.fac == "N" or h.fac == altCode then
                        tot = tot + 1
                        if fmap[hubID] then cnt = cnt + 1 end
                    end
                end
                local short = tostring(ck):gsub("%s*%-[^%-]*$", ""):match("^%s*(.-)%s*$")
                if not short or short == "" then short = tostring(ck) end
                table.insert(chars, {
                    key = ck,
                    name = short,
                    isCurrent = isCur,
                    faction = altFac,
                    count = cnt,
                    total = tot,
                    map = fmap,
                })
            end
        end
    end
    table.sort(chars, function(a, b)
        if a.isCurrent ~= b.isCurrent then return a.isCurrent end
        if a.count ~= b.count then return a.count > b.count end
        return a.name < b.name
    end)

    return {
        chars = chars,
        hubs = hubs,
        totalAvail = #hubs,
    }
end

function Travel.PrintDiscoveredFPs(mode)
    if type(mode) == "string" and mode:lower():match("^%s*all%s*$") then
        local mx = Travel.GetAllCharFPMatrix()
        if #mx.chars == 0 then
            print("|cff34d399[Chronometry]|r No Flight Masters recorded on any character yet. Open any Flight Master once.")
            return
        end
        local parts = {}
        for _, c in ipairs(mx.chars) do
            table.insert(parts, string.format("%s: %d/%d", c.name, c.count, c.total or mx.totalAvail))
        end
        print("|cff34d399[Chronometry All-Alts FPs]|r " .. table.concat(parts, " · "))
        return
    end

    local sm = Travel.GetDiscoveredFPSummary()
    local _, charName = Core.GetPlayerKey()
    if not sm.scanned then
        print("|cff34d399[Chronometry]|r Open any Flight Master on " .. charName .. " once to record your unlocked Flight Paths (or /chron fps all).")
        return
    end
    print(string.format("|cff34d399[Chronometry Flight Masters — %s]|r %d / %d unlocked", charName, sm.unlockedCount, sm.totalCount))
    if #sm.missing > 0 then
        local names = {}
        for i = 1, math.min(10, #sm.missing) do
            table.insert(names, sm.missing[i].name .. " (" .. sm.missing[i].zone .. ")")
        end
        local extra = (#sm.missing > 10) and (" +" .. (#sm.missing - 10) .. " more") or ""
        print("  |cfff59e0bMissing:|r " .. table.concat(names, ", ") .. extra)
    else
        print("  |cff34d399All faction Flight Masters unlocked!|r")
    end
end

-- Map boat/tram/zeppelin edge pairs -> BOAT_ROUTES id + crossing seconds
local EDGE_TO_BOAT = {
    ["MENETHIL|THERAMORE"]   = { id = "MENETHIL_THERAMORE", crossSec = 75 },
    ["THERAMORE|MENETHIL"]   = { id = "MENETHIL_THERAMORE", crossSec = 75 },
    ["MENETHIL|AUBERDINE"]   = { id = "MENETHIL_AUBERDINE", crossSec = 80 },
    ["AUBERDINE|MENETHIL"]   = { id = "MENETHIL_AUBERDINE", crossSec = 80 },
    ["BOOTY_BAY|RATCHET"]    = { id = "BOOTYBAY_RATCHET",   crossSec = 80 },
    ["RATCHET|BOOTY_BAY"]    = { id = "BOOTYBAY_RATCHET",   crossSec = 80 },
    ["AUBERDINE|RUTHERAN"]   = { id = "AUBERDINE_RUTHERAN", crossSec = 45 },
    ["RUTHERAN|AUBERDINE"]   = { id = "AUBERDINE_RUTHERAN", crossSec = 45 },
    ["STORMWIND|IRONFORGE"]  = { id = "SW_IF_TRAM",         crossSec = 45 },
    ["IRONFORGE|STORMWIND"]  = { id = "SW_IF_TRAM",         crossSec = 45 },
    ["ORGRIMMAR|UNDERCITY"]  = { id = "ORG_UC_ZEP",         crossSec = 75 },
    ["UNDERCITY|ORGRIMMAR"]  = { id = "ORG_UC_ZEP",         crossSec = 75 },
    ["ORGRIMMAR|GROMGOL"]    = { id = "ORG_GG_ZEP",         crossSec = 80 },
    ["GROMGOL|ORGRIMMAR"]    = { id = "ORG_GG_ZEP",         crossSec = 80 },
    ["UNDERCITY|GROMGOL"]    = { id = "UC_GG_ZEP",          crossSec = 80 },
    ["GROMGOL|UNDERCITY"]    = { id = "UC_GG_ZEP",          crossSec = 80 },
}

-- =========================================================================
-- 7. DIJKSTRA SHORTEST-PATH ROUTER (FP-Aware + Live Boat Wait + Learned Flights)
-- =========================================================================
local function runDijkstra(startHub, endHub, facCode, rideMult, discoveredMap)
    local adj = {}
    local function addEdge(u, v, baseSec, kind)
        if kind == "FLIGHT" and discoveredMap then
            if (not discoveredMap[u]) or (not discoveredMap[v]) then
                return
            end
        end
        local sec = baseSec
        local cal = false
        local boatInfo = nil
        if kind == "FLIGHT" then
            local learned, isCal = Travel.GetLearnedFlightSeconds(u, v)
            if learned then
                sec = learned
                cal = isCal
            end
        elseif kind == "RIDE" then
            sec = math.floor(baseSec * rideMult + 0.5)
        elseif kind == "BOAT" or kind == "ZEP" or kind == "TRAM" then
            local bMeta = EDGE_TO_BOAT[u .. "|" .. v]
            if bMeta and CD.Tracker and CD.Tracker.GetBoatCountdown then
                local cd = CD.Tracker.GetBoatCountdown(bMeta.id)
                if cd and cd.calibrated and cd.etaSec ~= nil then
                    local wait = cd.atDock and 10 or cd.etaSec
                    sec = math.floor(wait + bMeta.crossSec + 0.5)
                    cal = true
                    boatInfo = { id = bMeta.id, etaSec = cd.etaSec, atDock = cd.atDock }
                end
            end
        end
        if not adj[u] then adj[u] = {} end
        table.insert(adj[u], { to = v, sec = sec, kind = kind, cal = cal, boatInfo = boatInfo })
    end

    for _, e in ipairs(Travel.EDGES) do
        local u, v, sec, kind, ef = e[1], e[2], e[3], e[4], e[5]
        if ef == "N" or ef == facCode then
            addEdge(u, v, sec, kind)
            addEdge(v, u, sec, kind)
        end
    end

    local dist = { [startHub] = 0 }
    local prev = {}
    local visited = {}

    while true do
        local bestU, bestD = nil, math.huge
        for u, d in pairs(dist) do
            if (not visited[u]) and d < bestD then
                bestU, bestD = u, d
            end
        end
        if not bestU or bestU == endHub then break end
        visited[bestU] = true

        local nbrs = adj[bestU]
        if nbrs then
            for _, edge in ipairs(nbrs) do
                local v = edge.to
                if not visited[v] then
                    local nd = bestD + edge.sec
                    if nd < (dist[v] or math.huge) then
                        dist[v] = nd
                        prev[v] = { from = bestU, sec = edge.sec, kind = edge.kind, cal = edge.cal, boatInfo = edge.boatInfo }
                    end
                end
            end
        end
    end

    if not dist[endHub] then return nil end

    local rev = {}
    local cur = endHub
    local anyCal = false
    while cur and cur ~= startHub do
        local p = prev[cur]
        if not p then break end
        if p.cal then anyCal = true end
        table.insert(rev, {
            from = p.from,
            to = cur,
            fromName = Travel.HUBS[p.from] and Travel.HUBS[p.from].name or p.from,
            toName = Travel.HUBS[cur] and Travel.HUBS[cur].name or cur,
            fromZone = Travel.HUBS[p.from] and Travel.HUBS[p.from].zone or nil,
            toZone = Travel.HUBS[cur] and Travel.HUBS[cur].zone or nil,
            sec = p.sec,
            kind = p.kind,
            cal = p.cal,
            boatInfo = p.boatInfo,
        })
        cur = p.from
    end

    local steps = {}
    for i = #rev, 1, -1 do
        table.insert(steps, rev[i])
    end

    return {
        totalSec = math.floor(dist[endHub] + 0.5),
        steps = steps,
        calibrated = anyCal,
    }
end

function Travel.ComputeShortestPath(startHub, endHub, faction)
    if not startHub or not endHub then return nil end
    if startHub == endHub then
        return { totalSec = 0, steps = {}, calibrated = true, missingFPs = {} }
    end
    faction = faction or Core.GetPlayerFaction()
    local facCode = (faction == "Horde") and "H" or "A"
    local rideMult = Travel.GetRideMultiplier()

    local discMap, discCnt = Travel.GetDiscoveredFPMap()
    local res = nil
    local usedFallback = false
    if discCnt > 0 then
        res = runDijkstra(startHub, endHub, facCode, rideMult, discMap)
    end
    if not res then
        res = runDijkstra(startHub, endHub, facCode, rideMult, nil)
        usedFallback = (discCnt > 0)
    end
    if not res then return nil end

    local missingFPs = {}
    if discCnt > 0 and usedFallback then
        local seenM = {}
        for _, st in ipairs(res.steps) do
            if st.kind == "FLIGHT" then
                if st.to and (not discMap[st.to]) and (not seenM[st.to]) then
                    seenM[st.to] = true
                    table.insert(missingFPs, st.toName or st.to)
                end
                if st.from and (not discMap[st.from]) and (not seenM[st.from]) then
                    seenM[st.from] = true
                    table.insert(missingFPs, st.fromName or st.from)
                end
            end
        end
    end
    res.missingFPs = missingFPs
    return res
end

-- =========================================================================
-- 7B. VIGILANCE -> CHRONOMETRY PATH DANGER SYNERGY (Zero Hard Dependency)
-- =========================================================================
function Travel.EvaluatePathDanger(steps, destZone)
    local zonesToCheck = {}
    local seenZ = {}
    local function addZ(zn, isGround)
        if type(zn) ~= "string" or zn == "" then return end
        local k = Core.NormKey(zn)
        if k == "" then return end
        if not seenZ[k] then
            seenZ[k] = { name = zn, ground = isGround and true or false }
            table.insert(zonesToCheck, seenZ[k])
        elseif isGround then
            seenZ[k].ground = true
        end
    end

    for _, st in ipairs(steps or {}) do
        local isGround = (st.kind == "RIDE" or st.kind == "BOAT" or st.kind == "ZEP")
        if isGround then
            addZ(st.fromZone, true)
            addZ(st.toZone, true)
        end
    end
    addZ(destZone, true)

    local maxRate = 0
    local totalRivals = 0
    local hotZones = {}
    local anyData = false

    for _, z in ipairs(zonesToCheck) do
        local tr = Core.GetVigilanceZoneTraffic(z.name)
        local riv = Core.GetVigilanceZoneRivals and Core.GetVigilanceZoneRivals(z.name) or 0
        totalRivals = totalRivals + riv
        if tr and (tr.totalMins or 0) >= 3 then
            anyData = true
            local rate = tr.curHourRate or tr.ratePerHr or 0
            if rate > maxRate then maxRate = rate end
            if rate >= 1 or riv > 0 then
                table.insert(hotZones, { zone = z.name, rate = rate, mins = tr.totalMins or 0, rivals = riv })
            end
        elseif riv > 0 then
            anyData = true
            table.insert(hotZones, { zone = z.name, rate = 0, mins = 0, rivals = riv })
        end
    end

    if not anyData then return nil end
    table.sort(hotZones, function(a, b)
        if a.rate ~= b.rate then return a.rate > b.rate end
        return a.rivals > b.rivals
    end)

    local level = (maxRate >= 4 or totalRivals >= 2) and "HOT"
        or ((maxRate >= 1 or totalRivals >= 1) and "ACTIVE" or "QUIET")
    local summaryParts = {}
    for i = 1, math.min(2, #hotZones) do
        local hz = hotZones[i]
        if hz.rate > 0 then
            table.insert(summaryParts, string.format("%s (%.1f/h)", hz.zone, hz.rate))
        else
            table.insert(summaryParts, string.format("%s (%d Rival)", hz.zone, hz.rivals))
        end
    end

    return {
        level = level,
        maxRate = maxRate,
        rivals = totalRivals,
        hotZones = hotZones,
        summary = (#summaryParts > 0) and table.concat(summaryParts, ", ") or "Quiet route",
    }
end

-- =========================================================================
-- 7C. WORLD MAP PIN (CTRL+CLICK) AUTO-ROUTING + WALK/MOUNT SPEED ENGINE
-- =========================================================================
-- Approximate Classic zone map dimensions in yards (width, height) for accurate coordinate->yard conversion
local ZONE_YARDS = {
    ["elwynn forest"]        = { 3470, 2314 },
    ["dun morogh"]           = { 4925, 3283 },
    ["westfall"]             = { 3500, 2333 },
    ["loch modan"]           = { 2758, 1839 },
    ["darkshore"]            = { 6550, 4366 },
    ["the barrens"]          = { 10133, 6756 },
    ["redridge mountains"]   = { 2170, 1447 },
    ["stonetalon mountains"] = { 4883, 3256 },
    ["ashenvale"]            = { 5766, 3844 },
    ["duskwood"]             = { 2700, 1800 },
    ["wetlands"]             = { 4135, 2756 },
    ["hillsbrad foothills"]  = { 3200, 2133 },
    ["thousand needles"]     = { 4400, 2933 },
    ["desolace"]             = { 4496, 2997 },
    ["arathi highlands"]     = { 3600, 2400 },
    ["stranglethorn vale"]   = { 6381, 4254 },
    ["dustwallow marsh"]     = { 5250, 3500 },
    ["alterac mountains"]    = { 2800, 1867 },
    ["badlands"]             = { 2487, 1658 },
    ["swamp of sorrows"]     = { 2293, 1529 },
    ["feralas"]              = { 6950, 4633 },
    ["the hinterlands"]      = { 3850, 2567 },
    ["tanaris"]              = { 6900, 4600 },
    ["searing gorge"]        = { 2231, 1487 },
    ["azshara"]              = { 5070, 3380 },
    ["blasted lands"]        = { 3350, 2233 },
    ["felwood"]              = { 5750, 3833 },
    ["un goro crater"]       = { 3700, 2467 },
    ["burning steppes"]      = { 2929, 1953 },
    ["western plaguelands"]  = { 4300, 2867 },
    ["eastern plaguelands"]  = { 3870, 2580 },
    ["winterspring"]         = { 7100, 4733 },
    ["silithus"]             = { 3483, 2322 },
    ["tirisfal glades"]      = { 4518, 3012 },
    ["silverpine forest"]    = { 4200, 2800 },
    ["durotar"]              = { 5287, 3525 },
    ["mulgore"]              = { 5137, 3425 },
    ["teldrassil"]           = { 5091, 3394 },
}

-- Normalized (x, y) flight master coordinates inside each hub's home zone (0..1)
local HUB_COORDS = {
    STORMWIND       = { 0.66, 0.62 },
    IRONFORGE       = { 0.55, 0.48 },
    THELSAMAR       = { 0.34, 0.51 },
    MENETHIL        = { 0.09, 0.59 },
    REFUGE_POINTE   = { 0.46, 0.46 },
    SOUTHSHORE      = { 0.49, 0.52 },
    AERIE_PEAK      = { 0.11, 0.46 },
    CHILLWIND       = { 0.43, 0.85 },
    LIGHTS_HOPE     = { 0.81, 0.59 },
    SENTINEL_HILL   = { 0.56, 0.52 },
    LAKESHIRE       = { 0.30, 0.59 },
    DARKSHIRE       = { 0.77, 0.44 },
    BOOTY_BAY       = { 0.27, 0.77 },
    NETHERGARDE     = { 0.65, 0.24 },
    THORIUM_POINT   = { 0.38, 0.30 },
    MORGANS_VIGIL   = { 0.84, 0.68 },
    UNDERCITY       = { 0.63, 0.48 },
    SEPULCHER       = { 0.45, 0.42 },
    TARREN_MILL     = { 0.60, 0.19 },
    HAMMERFALL      = { 0.73, 0.32 },
    REVANTUSK       = { 0.81, 0.81 },
    KARGATH         = { 0.04, 0.45 },
    FLAME_CREST     = { 0.65, 0.24 },
    STONARD         = { 0.46, 0.54 },
    GROMGOL         = { 0.32, 0.29 },
    RUTHERAN        = { 0.58, 0.94 },
    AUBERDINE       = { 0.36, 0.45 },
    ASTRANAAR       = { 0.34, 0.48 },
    TALONBRANCH     = { 0.62, 0.24 },
    EVERLOOK        = { 0.62, 0.36 },
    STONETALON_A    = { 0.36, 0.07 },
    NIJEL_POINT     = { 0.64, 0.10 },
    THERAMORE       = { 0.67, 0.51 },
    RATCHET         = { 0.63, 0.37 },
    FEATHERMOON     = { 0.30, 0.43 },
    THALANAAR       = { 0.89, 0.46 },
    GADGETZAN       = { 0.51, 0.29 },
    MARSHALS_REFUGE = { 0.45, 0.06 },
    CENARION_HOLD   = { 0.50, 0.34 },
    AZSHARA_A       = { 0.12, 0.77 },
    ORGRIMMAR       = { 0.45, 0.64 },
    CROSSROADS      = { 0.51, 0.30 },
    THUNDER_BLUFF   = { 0.47, 0.50 },
    CAMP_TAURAJO    = { 0.44, 0.59 },
    FREEWIND        = { 0.45, 0.49 },
    SPLINTERTREE    = { 0.73, 0.61 },
    SUN_ROCK        = { 0.45, 0.59 },
    SHADOWPREY      = { 0.21, 0.74 },
    BRACKENWALL     = { 0.35, 0.31 },
    CAMP_MOJACHE    = { 0.75, 0.44 },
    BLOODVENOM      = { 0.34, 0.54 },
    VALORMOK        = { 0.22, 0.49 },
}

local function estimateZoneRideSeconds(zoneName, x1, y1, x2, y2, speedYdPerSec)
    local dims = ZONE_YARDS[Core.NormKey(zoneName or "")] or { 3800, 2533 }
    local dx = (x2 - x1) * dims[1]
    local dy = (y2 - y1) * dims[2]
    local distYards = math.sqrt((dx * dx) + (dy * dy))
    -- 1.18x road/terrain curvature factor so ETAs match real Classic rides
    local effYards = distYards * 1.18
    local spd = math.max(5.0, tonumber(speedYdPerSec) or Travel.GetTravelSpeedYardsPerSec())
    return math.floor((effYards / spd) + 0.5), math.floor(distYards + 0.5)
end

function Travel.GetActiveMapPin()
    if not C_Map or not C_Map.HasUserWaypoint or not C_Map.GetUserWaypoint then return nil end
    local has = Core.SafeCall(C_Map.HasUserWaypoint)
    if not has then return nil end
    local ok, pt = pcall(C_Map.GetUserWaypoint)
    if not ok or type(pt) ~= "table" or not pt.uiMapID or type(pt.position) ~= "table" then return nil end
    local x, y = tonumber(pt.position.x), tonumber(pt.position.y)
    if not x or not y then return nil end
    local zoneName = "Pinned Location"
    if C_Map.GetMapInfo then
        local okI, info = pcall(C_Map.GetMapInfo, pt.uiMapID)
        if okI and type(info) == "table" and type(info.name) == "string" and info.name ~= "" then
            zoneName = info.name
        end
    end
    return {
        mapID = pt.uiMapID,
        x = x,
        y = y,
        zone = zoneName,
    }
end

function Travel.ComputeMapPinRoute()
    local pin = Travel.GetActiveMapPin()
    if not pin then return nil end
    return Travel.ComputeRouteToPoint(pin)
end

-- Core Direct vs. Hearth router to any map point { mapID, x, y, zone } (shared by Ctrl+Click pins & AzMet hotspots)
function Travel.ComputeRouteToPoint(pin)
    if type(pin) ~= "table" or not pin.mapID or not tonumber(pin.x) or not tonumber(pin.y) then return nil end
    pin.zone = (type(pin.zone) == "string" and pin.zone ~= "") and pin.zone or "Pinned Location"
    local faction = Core.GetPlayerFaction()
    local curZone = Core.GetCurrentZone()
    local curSub = Core.GetCurrentSubZone()
    local curHub = Travel.ResolveHub(curSub, faction) or Travel.ResolveHub(curZone, faction)
    local bindName = Core.GetBindLocationName()
    local hearthHub = Travel.ResolveHub(bindName, faction)
    local speed = Travel.GetTravelSpeedYardsPerSec()

    -- Find best target hub for the pinned zone
    local targetHub = Travel.ResolveHub(pin.zone, faction)
    local rideFromHubSec, rideFromHubYards = 45, 0
    if targetHub and HUB_COORDS[targetHub] and Travel.HUBS[targetHub]
        and Core.NormKey(Travel.HUBS[targetHub].zone) == Core.NormKey(pin.zone) then
        local hc = HUB_COORDS[targetHub]
        rideFromHubSec, rideFromHubYards = estimateZoneRideSeconds(pin.zone, hc[1], hc[2], pin.x, pin.y, speed)
    else
        -- Pin is in a zone without its own hub (e.g. Alterac / Badlands for Alliance): look up catalog ride baseline
        for _, z in ipairs(Travel.ZONES) do
            if Core.NormKey(z.name) == Core.NormKey(pin.zone) then
                targetHub = (faction == "Horde") and z.hubH or z.hubA
                local baseR = (faction == "Horde") and (z.rideH or 60) or (z.rideA or 60)
                rideFromHubSec = math.floor(baseR * Travel.GetRideMultiplier() + 0.5)
                break
            end
        end
    end

    local targetHubName = (targetHub and Travel.HUBS[targetHub] and Travel.HUBS[targetHub].name) or pin.zone
    local sameZone = (Core.NormKey(curZone) == Core.NormKey(pin.zone))
    local directRideSec, directRideYards = nil, nil
    if sameZone and C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition then
        local myMap = Core.SafeCall(C_Map.GetBestMapForUnit, "player")
        if myMap == pin.mapID then
            local okP, pos = pcall(C_Map.GetPlayerMapPosition, myMap, "player")
            if okP and type(pos) == "table" and tonumber(pos.x) and tonumber(pos.y) then
                directRideSec, directRideYards = estimateZoneRideSeconds(pin.zone, tonumber(pos.x), tonumber(pos.y), pin.x, pin.y, speed)
            end
        end
    end

    local directSec, directSteps, directMissing = nil, {}, {}
    if sameZone and directRideSec then
        directSec = directRideSec
        directSteps = {
            { fromName = "Here", toName = string.format("%s (%.0f, %.0f)", pin.zone, pin.x * 100, pin.y * 100),
              fromZone = pin.zone, toZone = pin.zone, sec = directRideSec, kind = "RIDE" },
        }
    elseif curHub and targetHub then
        local p = Travel.ComputeShortestPath(curHub, targetHub, faction)
        if p then
            directSec = p.totalSec + rideFromHubSec
            directMissing = p.missingFPs or {}
            for _, st in ipairs(p.steps) do table.insert(directSteps, st) end
            if rideFromHubSec > 0 then
                table.insert(directSteps, {
                    fromName = targetHubName,
                    toName = string.format("Pin (%.0f, %.0f)", pin.x * 100, pin.y * 100),
                    fromZone = pin.zone,
                    toZone = pin.zone,
                    sec = rideFromHubSec,
                    kind = "RIDE",
                })
            end
        end
    end

    local hearthCD, hearthReady = Core.GetHearthstoneCooldown()
    local hearthSec, hearthSteps, hearthMissing = nil, {}, {}
    if hearthHub and targetHub then
        local hp = Travel.ComputeShortestPath(hearthHub, targetHub, faction)
        if hp then
            hearthSec = 10 + hp.totalSec + rideFromHubSec
            hearthMissing = hp.missingFPs or {}
            table.insert(hearthSteps, { fromName = "Here", toName = bindName, sec = 10, kind = "HEARTH" })
            for _, st in ipairs(hp.steps) do table.insert(hearthSteps, st) end
            if rideFromHubSec > 0 then
                table.insert(hearthSteps, {
                    fromName = targetHubName,
                    toName = string.format("Pin (%.0f, %.0f)", pin.x * 100, pin.y * 100),
                    fromZone = pin.zone,
                    toZone = pin.zone,
                    sec = rideFromHubSec,
                    kind = "RIDE",
                })
            end
        end
    end

    local savesSec = (directSec and hearthSec) and (directSec - hearthSec) or 0
    local recommendHearth = (hearthReady and hearthSec ~= nil and directSec ~= nil and savesSec >= 25)
    local bestSteps = recommendHearth and hearthSteps or directSteps
    local danger = Travel.EvaluatePathDanger(bestSteps, pin.zone)

    return {
        pin = pin,
        sameZone = sameZone,
        speedYd = speed,
        targetHub = targetHub,
        targetHubName = targetHubName,
        rideFromHubSec = rideFromHubSec,
        rideFromHubYards = rideFromHubYards,
        directRideYards = directRideYards,
        directSec = directSec,
        directSteps = directSteps,
        directMissing = directMissing,
        hearthSec = hearthSec,
        hearthSteps = hearthSteps,
        hearthMissing = hearthMissing,
        hearthReady = hearthReady,
        hearthCD = hearthCD,
        bindName = bindName,
        savesSec = savesSec,
        recommendHearth = recommendHearth,
        danger = danger,
    }
end

function Travel.PrintMapPinRoute(routeOverride)
    local r = routeOverride or Travel.ComputeMapPinRoute()
    if not r then
        print("|cff34d399[Chronometry]|r No active World Map Pin. Open your map (M) and |cffffffffCtrl+Click|r anywhere to set a destination pin!")
        return
    end
    local pin = r.pin
    print(string.format("|cff34d399[Chronometry Pin -> %s (%.1f, %.1f)]|r  |cff94a3b8(Speed: %.1f yd/s)|r",
        pin.zone, pin.x * 100, pin.y * 100, r.speedYd))
    if r.directSec then
        local parts = {}
        for _, st in ipairs(r.directSteps) do
            table.insert(parts, string.format("%s->%s (%s %s)", st.fromName, st.toName, st.kind, Core.FormatDuration(st.sec, true)))
        end
        local ydTag = r.directRideYards and (" · " .. tostring(r.directRideYards) .. " yd") or ""
        print("  Direct: |cffffffff" .. Core.FormatDuration(r.directSec) .. "|r" .. ydTag .. "  |cff94a3b8[" .. table.concat(parts, " -> ") .. "]|r")
    end
    if r.hearthSec then
        local cdTag = r.hearthReady and "|cff34d399READY|r" or ("|cfff59e0bCD " .. Core.FormatDuration(r.hearthCD, true) .. "|r")
        local saveTag = (r.savesSec >= 25) and (" |cff34d399(SAVES " .. Core.FormatDuration(r.savesSec, true) .. "!)|r") or ""
        print("  Via Hearth (" .. r.bindName .. " · " .. cdTag .. "): |cffffffff" .. Core.FormatDuration(r.hearthSec) .. "|r" .. saveTag)
    end
    if r.danger then
        local dHex = (r.danger.level == "HOT") and "|cfff87171" or ((r.danger.level == "ACTIVE") and "|cfff59e0b" or "|cff34d399")
        local rivStr = (r.danger.rivals and r.danger.rivals > 0) and (" · |cffffd700" .. r.danger.rivals .. " Rival(s) on path|r") or ""
        print("  Path PvP Danger: " .. dHex .. r.danger.level .. "|r — " .. r.danger.summary .. rivStr)
    end
end

-- =========================================================================
-- 7D. AZMET FARM HOTSPOTS -> TRAVEL ETA (reuses the Ctrl+Click pin router above)
-- =========================================================================
local function getMapDisplayName(mapID)
    if not mapID or not C_Map or not C_Map.GetMapInfo then return nil end
    local okI, info = pcall(C_Map.GetMapInfo, mapID)
    if okI and type(info) == "table" and type(info.name) == "string" and info.name ~= "" then
        return info.name
    end
    return nil
end

local function summarizeRouteSteps(steps)
    if type(steps) ~= "table" or #steps == 0 then return "" end
    local parts = {}
    for i = 1, math.min(3, #steps) do
        local st = steps[i]
        if st.kind == "RIDE" then
            table.insert(parts, "Ride " .. Core.FormatDuration(st.sec, true))
        elseif st.kind == "HEARTH" then
            table.insert(parts, "Hearth " .. tostring(st.toName or ""))
        else
            table.insert(parts, tostring(st.kind) .. " " .. tostring(st.toName or ""))
        end
    end
    if #steps > 3 then table.insert(parts, "+" .. (#steps - 3)) end
    return table.concat(parts, " > ")
end

local function getCurrentFarmBaseline()
    local br = _G.AzerothMeteorologyBridge
    if not Core.IsBreakerOn("bridgeAzMet") or type(br) ~= "table" or type(br.GetZoneHeatMap) ~= "function" then
        return nil, "AM current-cell data unavailable"
    end
    if not C_Map or not C_Map.GetBestMapForUnit or not C_Map.GetPlayerMapPosition then
        return nil, "current position unavailable"
    end
    local mapID = Core.SafeCall(C_Map.GetBestMapForUnit, "player")
    if not mapID then return nil, "current map unavailable" end
    local pos = Core.SafeCall(C_Map.GetPlayerMapPosition, mapID, "player")
    local x, y = pos and tonumber(pos.x), pos and tonumber(pos.y)
    if not x or not y or x ~= x or y ~= y or x < 0 or x > 1 or y < 0 or y > 1 then
        return nil, "current position unavailable"
    end
    -- AM's farm heat bridge uses a 20x20 grid, indexed from zero.
    local gx, gy = math.min(19, math.floor(x * 20)), math.min(19, math.floor(y * 20))
    local ok, cells = pcall(br.GetZoneHeatMap, mapID)
    if not ok or type(cells) ~= "table" then return nil, "AM current-cell data unavailable" end
    for _, cell in ipairs(cells) do
        if type(cell) == "table" and tonumber(cell.gx) == gx and tonumber(cell.gy) == gy then
            local cx, cy = tonumber(cell.cx), tonumber(cell.cy)
            if not cx or not cy or math.abs(cx - (gx + 0.5) / 20) > 0.00001
                or math.abs(cy - (gy + 0.5) / 20) > 0.00001 then
                return nil, "AM grid layout unsupported"
            end
            local rate, kills, seconds = tonumber(cell.dampedCopperPerHr), tonumber(cell.kills), tonumber(cell.activeSec)
            if rate and rate > 0 and rate < math.huge and kills and kills >= 3 and seconds and seconds > 0 then
                return { rate = rate, kills = kills, activeSec = seconds, lastSeen = tonumber(cell.lastSeen) }
            end
            return nil, "current cell needs 3+ kills and a valued sample"
        end
    end
    return nil, "no AM sample in current cell"
end

-- Pairs each AzMet live hotspot (best cell per zone) with travel ETA, short route summary & Vigilance danger
function Travel.GetRoutableFarmHotspots(limit)
    local spots = Core.GetAMFarmHotspots(tonumber(limit) or 5)
    local baseline, baselineReason
    if #spots > 0 then baseline, baselineReason = getCurrentFarmBaseline() end
    local out = {}
    for _, h in ipairs(spots) do
        local zoneName = getMapDisplayName(h.mapID) or ((type(h.zone) == "string" and h.zone ~= "") and h.zone) or ("Map #" .. tostring(h.mapID))
        local okR, r = pcall(Travel.ComputeRouteToPoint, { mapID = h.mapID, x = h.cx, y = h.cy, zone = zoneName })
        if not okR then r = nil end

        local travelSec, viaHearth, steps = nil, false, nil
        if r then
            if r.recommendHearth and r.hearthSec then
                travelSec, viaHearth, steps = r.hearthSec, true, r.hearthSteps
            elseif r.directSec then
                travelSec, steps = r.directSec, r.directSteps
            elseif r.hearthSec and r.hearthReady then
                travelSec, viaHearth, steps = r.hearthSec, true, r.hearthSteps
            end
        end

        local rate = tonumber(h.dampedCopperPerHr)
        local breakEvenSec, breakEvenReason
        if not travelSec or travelSec < 0 or travelSec >= math.huge then
            breakEvenReason = "no available route"
        elseif not baseline then
            breakEvenReason = baselineReason
        elseif not rate or rate <= 0 or rate >= math.huge then
            breakEvenReason = "destination value unavailable"
        elseif rate <= baseline.rate then
            breakEvenReason = "destination not higher than here"
        else
            breakEvenSec = travelSec * (baseline.rate / (rate - baseline.rate))
            if breakEvenSec ~= breakEvenSec or breakEvenSec > 3153600000 then
                breakEvenSec, breakEvenReason = nil, "estimate exceeds 100 years"
            end
        end
        local danger = r and r.danger or nil
        if r and viaHearth and not r.recommendHearth then
            danger = Travel.EvaluatePathDanger(steps, zoneName)
        end
        table.insert(out, {
            mapID = h.mapID,
            cx = h.cx,
            cy = h.cy,
            gx = h.gx,
            gy = h.gy,
            zone = zoneName,
            dampedCopperPerHr = tonumber(h.dampedCopperPerHr) or 0,
            rawCopperPerHr = tonumber(h.rawCopperPerHr) or 0,
            killsPerHr = tonumber(h.killsPerHr) or 0,
            kills = tonumber(h.kills) or 0,
            activeSec = tonumber(h.activeSec) or 0,
            confidence = tonumber(h.confidence) or 0,
            lastSeen = tonumber(h.lastSeen),
            topMobs = (type(h.topMobs) == "table") and h.topMobs or {},
            travelSec = travelSec,
            farmBaseline = baseline,
            farmBreakEvenSec = breakEvenSec,
            farmBreakEvenReason = breakEvenReason,
            viaHearth = viaHearth,
            sameZone = r and r.sameZone or false,
            routeSummary = summarizeRouteSteps(steps),
            missingFPs = (r and (viaHearth and r.hearthMissing or r.directMissing)) or {},
            danger = danger,
        })
    end
    return out
end

-- Sets a real World Map user waypoint on the hotspot (so the Ctrl+Click pin banner & /chron pin pick it up),
-- then prints the planner's Direct vs. Hearth route. Falls back to a pin-less computed route if waypoints are blocked.
function Travel.RouteToFarmHotspot(spot)
    if type(spot) ~= "table" or not spot.mapID or not tonumber(spot.cx) or not tonumber(spot.cy) then return false end
    local pinned = false
    if C_Map and C_Map.SetUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates then
        local canSet = true
        if C_Map.CanSetUserWaypointOnMap then
            local okC, c = pcall(C_Map.CanSetUserWaypointOnMap, spot.mapID)
            canSet = (okC and c) and true or false
        end
        if canSet then
            local okP, pt = pcall(UiMapPoint.CreateFromCoordinates, spot.mapID, spot.cx, spot.cy)
            if okP and pt then
                pinned = pcall(C_Map.SetUserWaypoint, pt) and true or false
            end
        end
    end
    if pinned and C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
        pcall(C_SuperTrack.SetSuperTrackedUserWaypoint, true)
    end

    local r = nil
    if pinned then
        r = Travel.ComputeMapPinRoute()
    end
    if not r then
        local okR, rr = pcall(Travel.ComputeRouteToPoint, { mapID = spot.mapID, x = spot.cx, y = spot.cy, zone = spot.zone })
        r = okR and rr or nil
    end
    if r then
        Travel.PrintMapPinRoute(r)
    else
        print("|cff34d399[Chronometry]|r Could not compute a route to " .. tostring(spot.zone or "that hotspot") .. ".")
    end
    return pinned
end

function Travel.PrintFarmHotspots(limit)
    if not Core.IsBreakerOn("bridgeAzMet") then
        print("|cff34d399[Chronometry]|r AM Economy & Hotspots is |cff94a3b8OFF|r. Turn it on in /chron breakers to read AzMet hotspots.")
        return
    end
    if not Core.HasAMFarmBridge() then
        print("|cff34d399[Chronometry]|r Farm hotspots need |cff38bdf8Azeroth Meteorology|r enabled (it maps live silver/hr as you farm).")
        return
    end
    local list = Travel.GetRoutableFarmHotspots(limit or 5)
    if #list == 0 then
        print("|cff34d399[Chronometry]|r No AzMet farm hotspots yet — kill & loot 3+ mobs in one open-world spot and they'll appear here.")
        return
    end
    print("|cff34d399[Chronometry Farm Hotspots — travel from " .. Core.GetCurrentZone() .. "]|r  |cff94a3b8(estimated farm value/hr)|r")
    for i, e in ipairs(list) do
        local eta
        if e.travelSec then
            eta = "|cffffffff" .. Core.FormatDuration(e.travelSec, true) .. "|r" .. (e.viaHearth and " |cff34d399via Hearth|r" or "")
        else
            eta = "|cff64748b--|r"
        end
        local dTag = ""
        if e.danger and e.danger.level ~= "QUIET" then
            local dHex = (e.danger.level == "HOT") and "|cfff87171" or "|cfff59e0b"
            dTag = " · " .. dHex .. "PvP " .. e.danger.level .. "|r"
        end
        print(string.format("  %d. |cffffffff%s|r (%.0f, %.0f) · |cffffd700%s/hr|r · %d kills (%d%%) · ETA %s%s",
            i, e.zone, e.cx * 100, e.cy * 100, Core.FormatGold(e.dampedCopperPerHr, true),
            e.kills, math.floor(e.confidence * 100 + 0.5), eta, dTag))
        if e.routeSummary ~= "" then
            print("     |cff94a3b8" .. e.routeSummary .. "|r")
        end
        if e.farmBreakEvenSec then
            print("     Est. break-even vs current AM cell: ~" .. Core.FormatDuration(e.farmBreakEvenSec, true) .. " farming (one-way; return and fees excluded).")
        else
            print("     Break-even unavailable: " .. (e.farmBreakEvenReason or "insufficient data") .. ".")
        end
    end
end

-- =========================================================================
-- 8. LEVEL BAND COLORING (Grey / Green / Yellow / Orange / Red)
-- =========================================================================
function Travel.EvaluateLevelTier(minLvl, maxLvl, playerLvl)
    playerLvl = playerLvl or Core.GetPlayerLevel()
    local mid = (minLvl + maxLvl) * 0.5
    if playerLvl >= (maxLvl + 5) then
        return "GREY", 5, { 0.54, 0.59, 0.66 }
    elseif playerLvl > maxLvl or mid <= (playerLvl - 4) then
        return "GREEN", 3, { 0.20, 0.85, 0.52 }
    elseif minLvl >= (playerLvl + 3) then
        return "RED", 4, { 0.98, 0.34, 0.34 }
    elseif mid >= (playerLvl + 1.5) then
        return "ORANGE", 2, { 0.98, 0.62, 0.12 }
    else
        return "YELLOW", 1, { 0.98, 0.86, 0.22 }
    end
end

-- =========================================================================
-- 9. DUAL TRAVEL COMPARISON: DIRECT (FROM HERE) vs. VIA HEARTH
-- =========================================================================
function Travel.CompareDirectVsHearth(entry, curZoneOverride, hearthBindOverride, factionOverride)
    if type(entry) ~= "table" then return nil end
    local faction = factionOverride or Core.GetPlayerFaction()
    local curZone = curZoneOverride or Core.GetCurrentZone()
    local curSub = Core.GetCurrentSubZone()
    local curHub = Travel.ResolveHub(curSub, faction) or Travel.ResolveHub(curZone, faction)
    local bindName = hearthBindOverride or Core.GetBindLocationName()
    local hearthHub = Travel.ResolveHub(bindName, faction)

    local targetHub = (faction == "Horde") and entry.hubH or entry.hubA
    local baseRide = (faction == "Horde") and (entry.rideH or 45) or (entry.rideA or 45)
    local rideSec = math.floor(baseRide * Travel.GetRideMultiplier() + 0.5)

    local inTargetZone = (Core.NormKey(curZone) == Core.NormKey(entry.zone or entry.name))

    local directPath = nil
    local directSec = nil
    if inTargetZone and not entry.isDungeon then
        directSec = 0
        directPath = { totalSec = 0, steps = {}, inZone = true }
    elseif curHub and targetHub then
        directPath = Travel.ComputeShortestPath(curHub, targetHub, faction)
        if directPath then
            directSec = directPath.totalSec + rideSec
            if rideSec > 0 then
                table.insert(directPath.steps, {
                    fromName = Travel.HUBS[targetHub] and Travel.HUBS[targetHub].name or targetHub,
                    toName = entry.name,
                    sec = rideSec,
                    kind = "RIDE",
                })
                directPath.totalSec = directSec
            end
        end
    end

    local hearthCD, hearthReady = Core.GetHearthstoneCooldown()
    local hearthPath = nil
    local hearthSec = nil
    if hearthHub and targetHub then
        hearthPath = Travel.ComputeShortestPath(hearthHub, targetHub, faction)
        if hearthPath then
            hearthSec = 10 + hearthPath.totalSec + rideSec -- 10s Hearthstone cast
            local steps = {
                { fromName = "Here", toName = bindName, sec = 10, kind = "HEARTH" },
            }
            for _, st in ipairs(hearthPath.steps) do table.insert(steps, st) end
            if rideSec > 0 then
                table.insert(steps, {
                    fromName = Travel.HUBS[targetHub] and Travel.HUBS[targetHub].name or targetHub,
                    toName = entry.name,
                    sec = rideSec,
                    kind = "RIDE",
                })
            end
            hearthPath.steps = steps
            hearthPath.totalSec = hearthSec
        end
    end

    local savesSec = (directSec and hearthSec) and (directSec - hearthSec) or 0
    local recommendHearth = (hearthReady and hearthSec ~= nil and directSec ~= nil and savesSec >= 25)
    local bestSec = directSec or hearthSec or 0
    if recommendHearth and hearthSec < bestSec then
        bestSec = hearthSec
    end

    local destZoneName = entry.zone or entry.name
    local bestPath = recommendHearth and hearthPath or directPath
    local missingFPs = (bestPath and bestPath.missingFPs) or {}
    local targetUnlocked = Travel.HasDiscoveredFP(targetHub)
    local pathDanger = Travel.EvaluatePathDanger(bestPath and bestPath.steps or nil, destZoneName)

    return {
        curZone = curZone,
        curHub = curHub,
        targetHub = targetHub,
        targetUnlocked = targetUnlocked,
        missingFPs = missingFPs,
        pathDanger = pathDanger,
        bindName = bindName,
        hearthHub = hearthHub,
        hearthReady = hearthReady,
        hearthCD = hearthCD,
        inTargetZone = inTargetZone,
        directSec = directSec,
        directPath = directPath,
        hearthSec = hearthSec,
        hearthPath = hearthPath,
        savesSec = savesSec,
        recommendHearth = recommendHearth,
        bestSec = bestSec,
    }
end

-- Commute payback: minutes of grinding in targetZone required to pay back travelSec vs current zone XP/hr
function Travel.CalcCommutePayback(travelSec, curXPHr, targetXPHr)
    if not travelSec or travelSec <= 0 then return nil end
    if not curXPHr or curXPHr <= 0 or not targetXPHr or targetXPHr <= curXPHr then return nil end
    local gainRate = targetXPHr - curXPHr
    if gainRate <= 0 then return nil end
    return math.floor(((travelSec / 60) * (curXPHr / gainRate)) + 0.5)
end

-- Build full sorted list for the Zone / Dungeon Compass UI
function Travel.GetCompassList(mode, onlyInRange)
    local catalog = (mode == "DUNGEONS") and Travel.DUNGEONS or Travel.ZONES
    local playerLvl = Core.GetPlayerLevel()
    local curZone = Core.GetCurrentZone()
    local ztDB = (CD.db and CD.db.zoneTime) or {}
    local curZRec = ztDB[curZone]
    local curZoneXPHr = (curZRec and (curZRec.active or 0) >= 120 and (curZRec.xp or 0) > 0)
        and math.floor((curZRec.xp / (curZRec.active / 3600)) + 0.5) or nil

    local out = {}
    for _, entry in ipairs(catalog) do
        local tier, tierOrder, col = Travel.EvaluateLevelTier(entry.minLvl, entry.maxLvl, playerLvl)
        local include = (not onlyInRange) or (tier == "GREEN" or tier == "YELLOW" or tier == "ORANGE")
        if include then
            local route = Travel.CompareDirectVsHearth(entry)
            local zKey = entry.zone or entry.name
            local zRec = ztDB[zKey]
            local zTime = (zRec and zRec.total) or 0
            local zXPHr = (zRec and (zRec.active or 0) >= 120 and (zRec.xp or 0) > 0)
                and math.floor((zRec.xp / (zRec.active / 3600)) + 0.5) or nil
            local azIntel = Core.GetAzMetZoneIntel(zKey)
            -- Also blend Chronometry's own saved session G/hr if AzMet has no farm session for this zone yet
            local cadGPH, cadSessN = nil, 0
            if CD.db and type(CD.db.sessions) == "table" then
                local zNorm = Core.NormKey(zKey)
                local sumG, nS = 0, 0
                for _, s in ipairs(CD.db.sessions) do
                    if type(s) == "table" and Core.NormKey(s.zone or "") == zNorm and (s.gph or 0) > 0 then
                        sumG = sumG + s.gph
                        nS = nS + 1
                    end
                end
                if nS > 0 then
                    cadGPH = math.floor((sumG / nS) + 0.5)
                    cadSessN = nS
                end
            end
            if cadGPH and (not azIntel or not azIntel.avgGPH) then
                azIntel = azIntel or { sessions = 0, topMobEV = 0 }
                azIntel.avgGPH = cadGPH
                azIntel.sessions = cadSessN
                azIntel.fromChronometry = true
            end
            local vigTraffic = Core.GetVigilanceZoneTraffic(zKey)
            local paybackMin = Travel.CalcCommutePayback(route and route.bestSec or 0, curZoneXPHr, zXPHr)

            table.insert(out, {
                entry = entry,
                name = entry.name,
                zone = zKey,
                minLvl = entry.minLvl,
                maxLvl = entry.maxLvl,
                cont = entry.cont,
                isDungeon = entry.isDungeon and true or false,
                tier = tier,
                tierOrder = tierOrder,
                color = col,
                route = route,
                zoneTime = zTime,
                zoneXPHr = zXPHr,
                azIntel = azIntel,
                vigTraffic = vigTraffic,
                paybackMin = paybackMin,
            })
        end
    end

    table.sort(out, function(a, b)
        if a.tierOrder ~= b.tierOrder then return a.tierOrder < b.tierOrder end
        local aSec = (a.route and a.route.bestSec) or 99999
        local bSec = (b.route and b.route.bestSec) or 99999
        if aSec ~= bSec then return aSec < bSec end
        return a.name < b.name
    end)

    return out
end

function Travel.PrintRouteTo(query)
    local qNorm = Core.NormKey(query)
    local found = nil
    for _, list in ipairs({ Travel.ZONES, Travel.DUNGEONS }) do
        for _, entry in ipairs(list) do
            if Core.NormKey(entry.name):find(qNorm, 1, true) then
                found = entry
                break
            end
        end
        if found then break end
    end
    if not found then
        print("|cff34d399[Chronometry]|r No zone or dungeon matched '" .. tostring(query) .. "'.")
        return
    end
    local r = Travel.CompareDirectVsHearth(found)
    if not r then return end
    print(string.format("|cff34d399[Chronometry Route -> %s (%d-%d)]|r", found.name, found.minLvl, found.maxLvl))
    if r.directSec then
        local parts = {}
        for _, st in ipairs(r.directPath.steps) do
            table.insert(parts, string.format("%s->%s (%s %s)", st.fromName, st.toName, st.kind, Core.FormatDuration(st.sec, true)))
        end
        print("  Direct from " .. r.curZone .. ": |cffffffff" .. Core.FormatDuration(r.directSec) .. "|r"
            .. (#parts > 0 and ("  |cff94a3b8[" .. table.concat(parts, " -> ") .. "]|r") or " (already here!)"))
    end
    if r.hearthSec then
        local cdTag = r.hearthReady and "|cff34d399READY|r" or ("|cfff59e0bCD " .. Core.FormatDuration(r.hearthCD, true) .. "|r")
        local saveTag = (r.savesSec >= 25) and (" |cff34d399(SAVES " .. Core.FormatDuration(r.savesSec, true) .. "!)|r") or ""
        print("  Via Hearth (" .. r.bindName .. " · " .. cdTag .. "): |cffffffff" .. Core.FormatDuration(r.hearthSec) .. "|r" .. saveTag)
    end
    if r.missingFPs and #r.missingFPs > 0 then
        print("  |cfff59e0bNeeds Flight Master(s):|r " .. table.concat(r.missingFPs, ", "))
    end
    if r.pathDanger then
        local dHex = (r.pathDanger.level == "HOT") and "|cfff87171" or ((r.pathDanger.level == "ACTIVE") and "|cfff59e0b" or "|cff34d399")
        local rivStr = (r.pathDanger.rivals and r.pathDanger.rivals > 0) and (" · |cffffd700" .. r.pathDanger.rivals .. " Rival(s)|r") or ""
        print("  Path PvP Danger: " .. dHex .. r.pathDanger.level .. "|r — " .. r.pathDanger.summary .. rivStr)
    end
end
