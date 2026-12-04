module RealNRAGE.Core

// Names for nemeses, per faction. Written for this mod.
//
// A name is a combination: given name (by body type), nickname and family name, in one of a few styles, e.g.
//   Kenji "Razorwire" Mori  |  "Razorwire" Mori  |  Kenji "Razorwire"
// Each faction has 25 + 25 given names, about 25 family names and 50 or more nicknames: thousands of combinations.
//
// SAVES STORE INDICES INTO THESE LISTS. Only ever append to a list. Reordering, removing or editing an entry renames
// every nemesis already saved with it. The first 32 Tyger Claws nicknames and 24 family names are the original
// Phase 1 lists (legacy records, nameVersion 0, index straight into them).
public abstract class RNNames {
  public static func Factions() -> array<CName> {
    return [n"TygerClaws", n"Maelstrom", n"Valentinos", n"SixthStreet", n"Animals", n"VoodooBoys", n"Scavengers", n"TheMox", n"Wraiths", n"Barghest", n"Arasaka", n"Militech", n"NCPD"];
  }

  // Factions without their own lists borrow the Tyger Claws'.
  public static func Key(gang: CName) -> CName {
    for f in RNNames.Factions() {
      if Equals(f, gang) {
        return gang;
      }
    }
    return n"TygerClaws";
  }

  public static func Male(gang: CName) -> array<String> {
    let k = RNNames.Key(gang);
    if Equals(k, n"TygerClaws") {
      return [
        "Kenji", "Hiroshi", "Daisuke", "Ren", "Sora", "Takeshi", "Haruto", "Kaito", "Ryo", "Akira", "Shun", "Yuto",
        "Daiki", "Kazuki", "Sho", "Tatsuya", "Makoto", "Isamu", "Jun", "Kenta", "Naoki", "Satoshi", "Tomo", "Yusuke",
        "Masaru"
      ];
    }
    if Equals(k, n"Maelstrom") {
      return [
        "Dmitri", "Viggo", "Rusty", "Garrett", "Ivo", "Brann", "Silas", "Kurtz", "Teodor", "Wade", "Nils", "Ozzy",
        "Reinhold", "Damon", "Lukas", "Grigor", "Cal", "Boris", "Emmett", "Stellan", "Ward", "Jarek", "Thane",
        "Milo", "Gus"
      ];
    }
    if Equals(k, n"Valentinos") {
      return [
        "Mateo", "Diego", "Alejandro", "Rafael", "Javier", "Emilio", "Santiago", "Luis", "Andres", "Tomas", "Hector",
        "Ricardo", "Joaquin", "Esteban", "Ramon", "Marco", "Gabriel", "Felix", "Raul", "Cristian", "Arturo",
        "Ignacio", "Benito", "Octavio", "Julian"
      ];
    }
    if Equals(k, n"SixthStreet") {
      return [
        "Travis", "Cody", "Dale", "Brent", "Hank", "Wyatt", "Jesse", "Clint", "Mason", "Rhett", "Duane", "Kyle",
        "Grady", "Boone", "Colt", "Earl", "Randy", "Troy", "Buck", "Lyle", "Ty", "Dwight", "Garth", "Hollis",
        "Shane"
      ];
    }
    if Equals(k, n"Animals") {
      return [
        "Brock", "Tank", "Duke", "Moose", "Bruno", "Dax", "Rocco", "Hugo", "Bram", "Kane", "Titus", "Jax", "Remy",
        "Otis", "Gunther", "Thor", "Ivan", "Zeke", "Bo", "Rex", "Magnus", "Dutch", "Leon", "Ajax", "Sten"
      ];
    }
    if Equals(k, n"VoodooBoys") {
      return [
        "Jean-Baptiste", "Wilfrid", "Emmanuel", "Jacques", "Lucien", "Toussaint", "Pierre", "Fritz", "Marcel",
        "Rodney", "Dieuseul", "Frantz", "Ludovic", "Henri", "Wesner", "Claude", "Anselme", "Josué", "Michelet",
        "Rony", "Fabrice", "Stanley", "Gérard", "Yves", "Kervens"
      ];
    }
    if Equals(k, n"Scavengers") {
      return [
        "Oleg", "Anatoly", "Pyotr", "Sergei", "Vadim", "Yuri", "Maksim", "Kostya", "Gennady", "Arkady", "Ruslan",
        "Stepan", "Lev", "Timur", "Fyodor", "Valery", "Igor", "Egor", "Zakhar", "Matvei", "Dima", "Bogdan", "Kirill",
        "Semyon", "Roman"
      ];
    }
    if Equals(k, n"TheMox") {
      return [
        "Felix", "Rio", "Jules", "Ash", "Indigo", "Dorian", "Kit", "Ezra", "Lark", "Rowan", "Sasha-Ray", "Theo",
        "Quinn", "Basil", "Remy", "Corin", "Ellis", "Phoenix", "Zane", "Sunny", "Milo", "Oren", "Robin", "Cass",
        "Emery"
      ];
    }
    if Equals(k, n"Wraiths") {
      return [
        "Cade", "Rourke", "Dusty", "Hollis", "Jedediah", "Crane", "Lyle", "Rafe", "Trace", "Wes", "Booker", "Jethro",
        "Cyrus", "Ike", "Abel", "Roan", "Silas", "Gideon", "Zeb", "Tobias", "Luther", "Amos", "Hayes", "Ridge",
        "Vic"
      ];
    }
    if Equals(k, n"Barghest") {
      return [
        "Anders", "Callum", "Rashid", "Mikkel", "Darius", "Oskar", "Kian", "Tariq", "Stefan", "Ronan", "Emre",
        "Henrik", "Kofi", "Bastian", "Yusuf", "Ivo", "Declan", "Mehmet", "Sven", "Arash", "Jonas", "Kamil", "Piet",
        "Ewan", "Dragan"
      ];
    }
    if Equals(k, n"Arasaka") {
      return [
        "Hideo", "Tetsuya", "Masato", "Ryota", "Kazuhiro", "Shinji", "Yoshiro", "Takumi", "Nobuo", "Atsushi",
        "Hayato", "Kenichi", "Sotaro", "Michio", "Teruo", "Koji", "Fumio", "Ryosuke", "Haruki", "Yoshiaki", "Genji",
        "Kunio", "Shigeru", "Itsuki", "Minoru"
      ];
    }
    if Equals(k, n"Militech") {
      return [
        "Bradley", "Connor", "Grant", "Pierce", "Reid", "Spencer", "Trent", "Wade", "Bryce", "Colton", "Dalton",
        "Hunter", "Logan", "Nolan", "Preston", "Russell", "Tanner", "Blake", "Carter", "Derek", "Garrison", "Jared",
        "Keith", "Lance", "Mitchell"
      ];
    }
    if Equals(k, n"NCPD") {
      return [
        "Frank", "Tom", "Mike", "Rick", "Joe", "Danny", "Ed", "Kevin", "Pete", "Sam", "Bill", "Ray", "Steve",
        "Marcus", "Tony", "Vince", "Phil", "Greg", "Andre", "Carl", "Lou", "Nate", "Dennis", "Owen", "Hal"
      ];
    }
    return [];
  }

  public static func Female(gang: CName) -> array<String> {
    let k = RNNames.Key(gang);
    if Equals(k, n"TygerClaws") {
      return [
        "Yuki", "Mei", "Aiko", "Nao", "Emi", "Saki", "Rina", "Haruka", "Yui", "Kana", "Misaki", "Ayaka", "Miyu",
        "Hina", "Asuka", "Natsumi", "Reiko", "Sayuri", "Momo", "Chiharu", "Kaede", "Rei", "Noriko", "Tomoko",
        "Erika"
      ];
    }
    if Equals(k, n"Maelstrom") {
      return [
        "Nadia", "Katya", "Lex", "Rhea", "Tamsin", "Vera", "Ilse", "Dagny", "Roxanne", "Mara", "Sasha", "Petra",
        "Wren", "Odile", "Greta", "Juno", "Zora", "Hex", "Ines", "Lyra", "Brigid", "Elke", "Nova", "Tess", "Yelena"
      ];
    }
    if Equals(k, n"Valentinos") {
      return [
        "Lucia", "Valeria", "Camila", "Sofia", "Ximena", "Paloma", "Rosa", "Marisol", "Inés", "Daniela", "Gabriela",
        "Elena", "Alma", "Pilar", "Catalina", "Yolanda", "Renata", "Beatriz", "Lupe", "Adriana", "Carmen", "Mariana",
        "Isabel", "Graciela", "Luz"
      ];
    }
    if Equals(k, n"SixthStreet") {
      return [
        "Tammy", "Shelby", "Darla", "Kayleigh", "Jolene", "Crystal", "Brandi", "Dakota", "Reba", "Kristen",
        "Savannah", "Lacey", "Tara", "Courtney", "Misty-Lynn", "Bobbie", "Dixie", "Laurel", "Josie", "Harper",
        "Mandy", "Raylene", "Wanda", "Kelsey", "Paige"
      ];
    }
    if Equals(k, n"Animals") {
      return [
        "Bianca", "Raven", "Steel", "Kira", "Freya", "Jett", "Valka", "Roxie", "Tamara", "Sloane", "Blaze", "Hilde",
        "Inga", "Dominika", "Ronja", "Thea", "Skye", "Ursa", "Brenna", "Cass", "Leni", "Mila", "Jade", "Tova",
        "Runa"
      ];
    }
    if Equals(k, n"VoodooBoys") {
      return [
        "Marie-Claire", "Nadège", "Fabiola", "Guerline", "Rose-Marie", "Mirlande", "Esther", "Sabine", "Mireille",
        "Josiane", "Lourdes", "Fifi", "Claudette", "Évelyne", "Ketty", "Nathalie", "Roseline", "Bénédicte",
        "Adeline", "Guerda", "Dieula", "Martine", "Yveline", "Solange", "Anaïse"
      ];
    }
    if Equals(k, n"Scavengers") {
      return [
        "Olga", "Irina", "Svetlana", "Lyudmila", "Daria", "Polina", "Galina", "Oksana", "Alina", "Tatiana", "Larisa",
        "Zhanna", "Vika", "Masha", "Inna", "Alla", "Lera", "Nina", "Raisa", "Ksenia", "Anfisa", "Sonya", "Yulia",
        "Zoya", "Varvara"
      ];
    }
    if Equals(k, n"TheMox") {
      return [
        "Roxy", "Lola", "Tinsel", "Candy", "Venus", "Kiki", "Zelda", "Opal", "Ruby", "Glitter", "Pixie", "Starla",
        "Bambi", "Daisy", "Jinx", "Fifi-Rae", "Coco", "Lulu", "Trixie", "Marigold", "Bunny", "Dolly", "Electra",
        "Sapphire", "Velour"
      ];
    }
    if Equals(k, n"Wraiths") {
      return [
        "Rae", "Dusty-Ann", "Hattie", "Sage", "Della", "Jessa", "Lark", "Tilly", "Nell", "Mercy", "Wynn", "Cora",
        "Prudence", "Ivy", "Echo", "Faye", "Hester", "Willa", "Sunday", "Josephine", "Clem", "Augusta", "Birdie",
        "Opal", "Shiloh"
      ];
    }
    if Equals(k, n"Barghest") {
      return [
        "Leila", "Signe", "Ayesha", "Malin", "Zainab", "Freja", "Noor", "Katrin", "Amira", "Ingrid", "Dalia",
        "Siobhan", "Yasmin", "Astrid", "Mina", "Fatima", "Karin", "Rasa", "Sana", "Hedda", "Laleh", "Agnes", "Tuva",
        "Elif", "Mirela"
      ];
    }
    if Equals(k, n"Arasaka") {
      return [
        "Ayame", "Chie", "Fumiko", "Harumi", "Izumi", "Junko", "Kyoko", "Mariko", "Megumi", "Nanami", "Rumi",
        "Sachiko", "Shiori", "Tamaki", "Yoko", "Akane", "Eri", "Hitomi", "Kumiko", "Midori", "Nozomi", "Sumire",
        "Wakana", "Yoshie", "Ran"
      ];
    }
    if Equals(k, n"Militech") {
      return [
        "Alexis", "Brooke", "Danielle", "Erin", "Jordan", "Kendra", "Lauren", "Megan", "Morgan", "Natalie", "Rachel",
        "Shannon", "Taylor", "Whitney", "Allison", "Brianna", "Casey", "Devon", "Jillian", "Kristin", "Leslie",
        "Monica", "Robin", "Stacy", "Vanessa"
      ];
    }
    if Equals(k, n"NCPD") {
      return [
        "Linda", "Kate", "Maria", "Angela", "Denise", "Sharon", "Teresa", "Michelle", "Lisa", "Sandra", "Donna",
        "Becky", "Rita", "Gina", "Carla", "Diane", "Holly", "Keisha", "Laura", "Monique", "Nicole", "Paula", "Renee",
        "Tina", "Yvonne"
      ];
    }
    return [];
  }

  public static func Family(gang: CName) -> array<String> {
    let k = RNNames.Key(gang);
    if Equals(k, n"TygerClaws") {
      return [
        "Mori", "Tanaka", "Sato", "Kobayashi", "Watanabe", "Ito", "Yamada", "Nakamura", "Hayashi", "Shimizu", "Kato",
        "Ishikawa", "Ogawa", "Fujita", "Matsuda", "Endo", "Aoki", "Sakai", "Kondo", "Murata", "Kimura", "Inoue",
        "Hasegawa", "Okada", "Nishimura", "Kikuchi", "Miyazaki", "Hirano", "Sugimoto", "Kubo", "Arai", "Ueda",
        "Takeda", "Nomura"
      ];
    }
    if Equals(k, n"Maelstrom") {
      return [
        "Kowalski", "Varga", "Sokol", "Brandt", "Novak", "Hale", "Mercer", "Dvorak", "Rask", "Kessler", "Horvat",
        "Stahl", "Grimes", "Volkov", "Draper", "Lindqvist", "Zeller", "Marek", "Crane", "Okonkwo", "Becker", "Grant",
        "Vance", "Holt", "Ruhl"
      ];
    }
    if Equals(k, n"Valentinos") {
      return [
        "Herrera", "Castillo", "Ramirez", "Morales", "Vega", "Ortega", "Delgado", "Navarro", "Salazar", "Fuentes",
        "Guerrero", "Rojas", "Cortez", "Mendoza", "Rios", "Paredes", "Ibarra", "Aguilar", "Solis", "Cardenas",
        "Villanueva", "Espinoza", "Montoya", "Zamora", "Luna"
      ];
    }
    if Equals(k, n"SixthStreet") {
      return [
        "Walker", "Barnes", "McCoy", "Tucker", "Hatfield", "Pruitt", "Dawson", "Garrett", "Colby", "Boyd",
        "Hollister", "Rawlins", "Coleman", "Briggs", "Mabry", "Cutler", "Haskins", "Pickett", "Dunham", "Slade",
        "Kincaid", "Royal", "Whitlock", "Starnes", "Fenton"
      ];
    }
    if Equals(k, n"Animals") {
      return [
        "Strand", "Krueger", "Bauer", "Haugen", "Rourke", "Mason", "Drago", "Kovacs", "Steele", "Hartmann", "Rudd",
        "Brennan", "Moller", "Gage", "Larkin", "Volk", "Brandvold", "Hess", "Kruger", "Rydell", "Nash", "Torvik",
        "Mancini", "Barlow", "Grove"
      ];
    }
    if Equals(k, n"VoodooBoys") {
      return [
        "Joseph", "Baptiste", "Pierre-Louis", "Jean-Charles", "Dorvil", "Saint-Fleur", "Augustin", "Delva",
        "Celestin", "Lafortune", "Desir", "Belizaire", "Toussaint", "Bastien", "Moise", "Noel", "Charlemagne",
        "Polynice", "Leblanc", "Fils-Aimé", "Dorsainvil", "Estimé", "Jeune", "Valcourt", "Mathurin"
      ];
    }
    if Equals(k, n"Scavengers") {
      return [
        "Petrov", "Sidorov", "Morozov", "Lebedev", "Kozlov", "Orlov", "Zaitsev", "Belov", "Gusev", "Titov", "Frolov",
        "Komarov", "Krylov", "Baranov", "Tarasov", "Zhukov", "Rybakov", "Sorokin", "Medvedev", "Gromov", "Antonov",
        "Bykov", "Shubin", "Lazarev", "Naumov"
      ];
    }
    if Equals(k, n"TheMox") {
      return [
        "Lane", "Monroe", "Delacroix", "Vale", "Sterling", "Rivers", "Blaise", "Fontaine", "Kingsley", "Marlowe",
        "Devereaux", "Wilde", "Hart", "Rossi", "Calloway", "Snow", "Lavigne", "Chase", "Belmont", "Ashby", "Starr",
        "Cruz", "Faye", "Navarre", "Bellamy"
      ];
    }
    if Equals(k, n"Wraiths") {
      return [
        "Dunmore", "Calder", "Rook", "Hatch", "Varner", "Bishop", "Crow", "Saddler", "Ketchum", "Graves", "Dillard",
        "Mott", "Pike", "Rennick", "Ashby", "Burkett", "Coyle", "Slocum", "Thorne", "Vickers", "Wilder", "Yarrow",
        "Harlan", "Bray", "Lusk"
      ];
    }
    if Equals(k, n"Barghest") {
      return [
        "Holm", "Rahimi", "Brennan", "Lindgren", "Kaya", "Okafor", "Dahl", "Haddad", "Novak", "Sorensen", "Yilmaz",
        "McAllister", "Ivanovic", "Bergstrom", "Farouk", "Kerr", "Demir", "Aalto", "Mansour", "Pavlovic", "Quinlan",
        "Nyberg", "Abara", "Hakimi", "Rask"
      ];
    }
    if Equals(k, n"Arasaka") {
      return [
        "Shirogane", "Kurosawa", "Ishida", "Kanemoto", "Hoshino", "Minami", "Sakamoto", "Tachibana", "Ichikawa",
        "Sugiyama", "Onishi", "Kawaguchi", "Morita", "Yoshida", "Kuroda", "Hamada", "Shibata", "Matsumoto", "Kanda",
        "Ota", "Iwasaki", "Nagai", "Takagi", "Mochizuki", "Uchida"
      ];
    }
    if Equals(k, n"Militech") {
      return [
        "Harding", "Caldwell", "Whitaker", "Brooks", "Langley", "Mercer", "Sutton", "Calloway", "Prescott",
        "Holloway", "Ashford", "Benning", "Lockhart", "Stratton", "Wexler", "Dunbar", "Kensington", "Radford",
        "Talbot", "Fairchild", "Garland", "Hawthorne", "Maddox", "Pendleton", "Vaughn"
      ];
    }
    if Equals(k, n"NCPD") {
      return [
        "O'Malley", "Kowalczyk", "Sullivan", "Ramos", "Washington", "Murphy", "Russo", "Jackson", "Fitzgerald",
        "Delgado", "Brennan", "Moretti", "Patterson", "Gallagher", "Dominguez", "Reilly", "Thompson", "Bianchi",
        "Henderson", "Kelly", "Ortiz", "Novak", "Doyle", "Carter", "Flanagan"
      ];
    }
    return [];
  }

  public static func Nicks(gang: CName) -> array<String> {
    let k = RNNames.Key(gang);
    if Equals(k, n"TygerClaws") {
      return [
        "Razorwire", "Paper Tiger", "Katana Ken", "Neon Fang", "Static", "Glitch", "Overclock", "Lantern",
        "Two-Stroke", "Chopstick", "Ghost Ink", "Redline", "Koi", "Hollowpoint", "Sake Bomb", "Silk", "Monowire",
        "Pachinko", "Tin Can", "Hairline", "Firecracker", "Busted Halo", "Lucky Seven", "Smoke", "Throttle",
        "Ink Blot", "Whisper", "Chrome Lily", "Bonsai", "Kickstand", "Afterburn", "Copperhead", "Origami", "Red Oni",
        "Paper Lantern", "Wasabi", "Shuriken", "Snapdragon", "Karaoke", "Neon Koi", "Bad Omen", "Shiv", "Tatami",
        "Jade Tooth", "Blackout", "Cherry Bomb", "Gearhead", "Sideswipe", "Torque", "Two Tails", "Kitsune",
        "Nightcap", "Slipstream", "Hotwire", "Daruma", "Rice Burner", "Tiger Balm", "Velvet", "Fuse", "Long Shadow"
      ];
    }
    if Equals(k, n"Maelstrom") {
      return [
        "Scrapjaw", "Optic", "Ten-Eyes", "Hacksaw", "Diode", "Gearbox", "Shrapnel", "Coldsore", "Bytebite",
        "Lockjaw", "Rivet", "Sprocket", "Static Choir", "Burnout", "Wirehead", "Ferrous", "Grinder", "Red Lens",
        "Junkyard", "Solder", "Overvolt", "Crankcase", "Stripmine", "Gash", "Piston", "Mangler", "Socket",
        "Rustbelt", "Feedback", "Chrome Dome", "Splice", "Slagheap", "Torchlight", "Ironmonger", "Coil",
        "Bolt Cutter", "Throttlebone", "Nullbyte", "Spark Plug", "Shredder", "Carburetor", "Crowbar", "Pigiron",
        "Antenna", "Krank", "Hiss", "Wreckage", "Blowtorch", "Meltdown", "Glass Eye"
      ];
    }
    if Equals(k, n"Valentinos") {
      return [
        "Santo", "Cuervo", "Chispa", "Lobo", "Gato", "Relámpago", "Dulce", "Calavera", "Rey", "Flaco", "Gordo",
        "Chuy", "Tigre", "Primo", "Mariposa", "Oro", "Bala", "Diablito", "Cielo", "Corazón", "Huesos", "Nene",
        "Chato", "Fuego", "Sombra", "Plata", "Rosario", "Toro", "Guapo", "Brujo", "Vela", "Cuchillo", "Pirata",
        "Milagro", "Chulo", "Ángel", "Charro", "Mosca", "Tormenta", "Loco", "Canela", "Cruz", "Paloma Negra",
        "Serpiente", "Jefe", "Chacal", "Chiquita", "Lucero", "Sangre", "Dientes"
      ];
    }
    if Equals(k, n"SixthStreet") {
      return [
        "Sarge", "Patriot", "Dog Tag", "Tripwire", "Bulldog", "Stars", "Stripes", "Gunny", "Deadeye", "Bootcamp",
        "Iron Eagle", "Flatbed", "Hardtack", "Buckshot", "Frontier", "Rebel", "Lone Star", "Shotgun", "Muster",
        "Ranger", "Ammo Can", "Picket", "Sentry", "Doughboy", "Marshal", "Bunker", "Liberty", "Minuteman",
        "Old Glory", "Ricochet", "Claymore", "Trench", "Grunt", "Cadence", "Dixie Cup", "Hellfire", "Point Man",
        "Tracer", "Recon", "Bayonet", "Halfback", "Overwatch", "Charlie", "Highway", "Pickup", "Ironside",
        "Redneck Rose", "Flagpole", "Hometown", "Fireteam"
      ];
    }
    if Equals(k, n"Animals") {
      return [
        "Rhino", "Silverback", "Bison", "Grizzly", "Mastiff", "Jaws", "Bonecrusher", "Tusk", "Gorilla", "Brick Wall",
        "Hammerhand", "Knuckles", "Ox", "Wolverine", "Hyena", "Boar", "Rottweiler", "Juggernaut", "Steamroller",
        "Big Cat", "Musclehead", "Crusher", "Mammoth", "Hippo", "Komodo", "Bear Trap", "Pitbull", "Rampage",
        "Hulking", "Neckbreaker", "Bloodhound", "Bighorn", "Warthog", "Kodiak", "Mongoose", "Snapjaw", "Wild Dog",
        "Stampede", "Thunderfist", "Gut Punch", "Iron Lung", "Brawler", "Feral", "Howler", "Sledge", "Lumberjack",
        "Clubber", "Diesel", "Jackal", "Cerberus"
      ];
    }
    if Equals(k, n"VoodooBoys") {
      return [
        "Loa", "Gede", "Crossroads", "Mambo", "Bones", "Static Spirit", "Ghost Signal", "Midnight", "Cemetery",
        "Sabbath", "Zombi", "Candle", "Rum", "Machete", "Drum", "Veve", "Rooster", "Rainmaker", "Bokor", "Hex Key",
        "Silent Code", "Moonless", "Ashes", "Root", "Gris-Gris", "Blackwater", "Charm", "Shade", "Pitch", "Hollow",
        "Smoke Prayer", "Coffin", "Lwa", "Dark Net", "Daemon", "Whisperer", "Feedback Spirit", "Lantern Eye",
        "Swamp", "Echo", "Requiem", "Marrow", "Calabash", "Barrel", "Snake Eye", "Grave Dirt", "Daybreak", "Kite",
        "Crow", "Raindrum"
      ];
    }
    if Equals(k, n"Scavengers") {
      return [
        "Butcher", "Scalpel", "Ripper", "Tagger", "Chop Shop", "Ice Bath", "Coldbox", "Harvest", "Bonesaw", "Gutter",
        "Leech", "Vulture", "Kidney", "Cleaver", "Jackknife", "Meat Hook", "Organ", "Rag", "Stitch", "Bleach",
        "Sawbones", "Rat King", "Grub", "Crowbar Kolya", "Scrap", "Bucket", "Tarp", "Mortician", "Sickle",
        "Hacksaw Olga", "Fishhook", "Bagman", "Graverobber", "Plunder", "Carrion", "Gravel", "Tick", "Cutter",
        "Freezer", "Bodybag", "Lockpick", "Nightshift", "Morgue", "Ghoul", "Shovel", "Weasel", "Chisel",
        "Marrowbone", "Scalper", "Hagfish"
      ];
    }
    if Equals(k, n"TheMox") {
      return [
        "Lipstick", "Spike Heel", "Brass Knuckle", "Velvet Fist", "Riot Grrl", "Mascara", "Hairpin", "Neon Kiss",
        "Switchblade", "Pink Slip", "Sugar", "Bubblegum", "Garter", "Rhinestone", "Fishnet", "Glitterbomb",
        "Cat Scratch", "Bad Kitty", "Mirrorball", "Feather Boa", "Safety Pin", "Sequin", "Hot Rod", "Cupcake",
        "Disco", "Lace", "Cherry", "Stiletto", "Mouthguard", "Punchline", "Rouge", "Snapback", "Blacklight",
        "Lollipop", "Sweetheart", "Heartbreaker", "Showstopper", "Thunderthighs", "Doll Face", "Firecracker Fay",
        "Rose Thorn", "Brawlbunny", "Lucky Strike", "Tease", "Mischief", "Bandit", "Shimmer", "Kitty Claw",
        "Velvet Rope", "Encore"
      ];
    }
    if Equals(k, n"Wraiths") {
      return [
        "Dust Devil", "Sandstorm", "Mirage", "Bleached", "Hollow", "Gravedigger", "Buzzard", "Rattlesnake",
        "Scorpion", "Dry Gulch", "Tumbleweed", "Sun Dog", "Ghost Rider", "Skull Rack", "Spurs", "Heat Haze",
        "Bonedry", "Coyote", "Rustwater", "Badlands", "Hitch", "Sidewinder Jack", "Saltflat", "Blister",
        "Wraithfire", "Dead Mile", "Exhaust", "Desert Rose", "Grit", "Mesa", "Arroyo", "Dustbowl", "Thirst",
        "Carrion Crow", "Black Sun", "Chainlink", "Tire Iron", "Dune", "Highwayman", "Roadkill", "Ghost Town",
        "Sunstroke", "Barbed Wire", "Dry Bones", "Smokestack", "Wasteland", "Jackrabbit", "Stray", "Sandpaper",
        "Vulture Queen"
      ];
    }
    if Equals(k, n"Barghest") {
      return [
        "Warden", "Bulwark", "Checkpoint", "Iron Sights", "Sergeant Major", "Flak", "Mortar", "Paladin", "Halberd",
        "Garrison", "Sapper", "Breacher", "Overlord", "Watchdog", "Siege", "Bastion", "Rampart", "Rook", "Spearhead",
        "Vanguard", "Sniper Six", "Hammer Two", "Cordon", "Lockdown", "Grenadier", "Shellshock", "Firebase",
        "Flashbang", "Ironclad", "Tripod", "Outrider", "Badger", "Hound", "Trigger", "Phalanx", "Centurion",
        "Gatekeeper", "Sentinel", "Field Marshal", "Drill", "Frag", "Muzzle", "Sling", "Slate", "Black Dog",
        "Watchman", "Iron Wolf", "Redcap", "Bayonet Six", "Cinder"
      ];
    }
    if Equals(k, n"Arasaka") {
      return [
        "Ronin", "Shadow Unit", "Kage", "Silent Blade", "Iron Lotus", "Black Crane", "Cold Steel", "Executive",
        "Gatekeeper", "Ghost Protocol", "Blue Ice", "Clean Slate", "Last Light", "Obsidian", "Mirror", "Quiet Storm",
        "Snowfall", "Tsunami", "Zero Day", "Paper Crane", "White Noise", "Honor Guard", "Firewall", "Black Glass",
        "Red Seal", "Steel Petal", "Silver Fox", "Overseer", "Nightingale", "Watcher", "Sharp Edge", "Proxy",
        "Cipher", "Asset", "Sanction", "Fixer Killer", "Tidewater", "Tenebrous", "Ink Brush", "Long Knife",
        "Moonblade", "Stone Garden", "Jade Mask", "Glass Wall", "Hollow Sword", "Pale Hand", "Cleaner", "Signal",
        "Quiet Hour", "Final Notice"
      ];
    }
    if Equals(k, n"Militech") {
      return [
        "Overkill", "Ironclad", "Spec Op", "Hardpoint", "Payload", "Airstrike", "Killswitch", "Night Hawk",
        "Tomahawk", "Warhead", "Contract", "Liability", "Collateral", "Endgame", "Hellcat", "Viper", "Warthog",
        "Apex", "Kingpin", "Blackjack", "Longbow", "Thunderbolt", "Patriot Arms", "Sabre", "Raptor", "Falcon",
        "Hammerhead", "Ironhide", "Specter", "Valkyrie", "Mustang", "Zulu", "Bravo Six", "Gunship", "Recall",
        "Ground Zero", "Brass", "Dog Soldier", "Steel Rain", "Crossfire", "Wolfpack", "Ironfist", "Guardian",
        "Saber Six", "Kill Order", "Spartan", "Lancer", "Reaper", "Outrunner", "Paygrade"
      ];
    }
    if Equals(k, n"NCPD") {
      return [
        "Badge", "Cuffs", "Pepperspray", "Donut", "Patrol", "Siren", "Blue Line", "Dispatch", "Night Shift",
        "Precinct", "Hard Case", "Beat Cop", "Paddy Wagon", "Riot Shield", "Tazer", "Billy Club", "Stakeout",
        "Interrogator", "Detective", "Rookie", "Desk Sergeant", "Bulletproof", "Code Three", "Pursuit", "Roadblock",
        "Squad Car", "Overtime", "By-the-Book", "Bent Copper", "Ticket", "Warrant", "Lockup", "Bail", "Chief",
        "Mugshot", "Fingerprint", "Ballistics", "Cold Case", "Desk Jockey", "Flatfoot", "Gumshoe", "Bluecoat",
        "Riot Squad", "K-9", "Nightstick", "Holdout", "Precinct Nine", "Blacklist", "Undercover", "Ten-Four"
      ];
    }
    return [];
  }

  public static func Pick(list: array<String>, i: Int32) -> String {
    if i < 0 || i >= ArraySize(list) {
      return "";
    }
    return list[i];
  }

  public static func Given(gang: CName, female: Bool, i: Int32) -> String {
    return RNNames.Pick(female ? RNNames.Female(gang) : RNNames.Male(gang), i);
  }

  // Styles: 0 = Given "Nick" Family, 1 = "Nick" Family, 2 = Given "Nick".
  public static func Format(gang: CName, female: Bool, style: Int32, given: Int32, nick: Int32, family: Int32) -> String {
    let g = RNNames.Given(gang, female, given);
    let n = "\"" + RNNames.Pick(RNNames.Nicks(gang), nick) + "\"";
    let f = RNNames.Pick(RNNames.Family(gang), family);
    switch style {
      case 1: return n + " " + f;
      case 2: return g + " " + n;
    }
    return g + " " + n + " " + f;
  }

  // Phase 1 slice 1 records (nameVersion 0): Tyger Claws lists, "Nick" Family.
  public static func LegacyNick(i: Int32) -> String {
    let s = RNNames.Pick(RNNames.Nicks(n"TygerClaws"), i);
    return StrLen(s) > 0 ? s : "Nameless";
  }

  public static func LegacyFull(nick: Int32, family: Int32) -> String {
    return "\"" + RNNames.LegacyNick(nick) + "\" " + RNNames.Pick(RNNames.Family(n"TygerClaws"), family);
  }
}
