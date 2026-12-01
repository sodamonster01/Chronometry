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

-- =========================================================================
-- 7. DIJKSTRA SHORTEST-PATH ROUTER (Self-Calibrating with Learned Flight Times)
-- =========================================================================
function Travel.ComputeShortestPath(startHub, endHub, faction)
    if not startHub or not endHub then return nil end
    if startHub == endHub then
        return { totalSec = 0, steps = {}, calibrated = true }
    end
    faction = faction or Core.GetPlayerFaction()
    local facCode = (faction == "Horde") and "H" or "A"
    local rideMult = Travel.GetRideMultiplier()

    -- Build adjacency list filtered by player faction
    local adj = {}
    local function addEdge(u, v, baseSec, kind)
        local sec = baseSec
        local cal = false
        if kind == "FLIGHT" then
            local learned, isCal = Travel.GetLearnedFlightSeconds(u, v)
            if learned then
                sec = learned
                cal = isCal
            end
        elseif kind == "RIDE" then
            sec = math.floor(baseSec * rideMult + 0.5)
        end
        if not adj[u] then adj[u] = {} end
        table.insert(adj[u], { to = v, sec = sec, kind = kind, cal = cal })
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
                        prev[v] = { from = bestU, sec = edge.sec, kind = edge.kind, cal = edge.cal }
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
            sec = p.sec,
            kind = p.kind,
            cal = p.cal,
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

    return {
        curZone = curZone,
        curHub = curHub,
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
end
